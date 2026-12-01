/* NitroSystem II upgrade: the "NOS Kit" part in the garage, bought per owned car, four stages (a stage sets the tank).
   The method is the one of the Universal Wheel Spacers mod, nothing of the game is changed on disk:
     - the type and its 4 option rows go into the game database through the platform (add_sql; the platform
       writes a changed copy to mediaoverride, the original stays as it is),
     - a few SQL statements the game runs are edited in memory (the database query function is hooked):
       our parts join the car's upgrade list, the installed one is marked, the game's "install" write is
       swallowed (the choice is kept per owned car in FnFNitroGarage.json),
     - the game's string lookup is answered for our names (they are string references no table has),
     - the game's own getter of the current car's garage id is observed.
   nu_level() is what the rest of the mod reads: 0 = no nitrous on the car being driven, 1..4 = the stage.

   Included by nitro_mod.cpp after windows.h and fh2mod.h; the caller supplies nu_say(). Common C / C++ subset. */
#ifndef NU_UPGRADE_H
#define NU_UPGRADE_H
#include <stdint.h>
#include "nu_sql.h"

#define NU_RVA_DB_GLOBAL       0x034B3640u   /* the game's database object (virtual slot 8 = query) */
#define NU_DB_SLOT             8
#define NU_RVA_LOC_LOOKUP      0x0123D780u   /* string lookup (table, key) -> UTF-16 text */
#define NU_RVA_PROFILE_ROOT    0x034B3E18u   /* global: object whose virtual +0x48 then +0xD8 gives the save-data holder */
#define NU_RVA_CURRENT_GARAGE  0x002DCAB0u   /* (holder) -> garage id of the current car (save value Main/CareerCar) */

static const FH2ModApi *nu_api;
static FH2Mod *nu_mod;
static unsigned char *nu_game;
static wchar_t nu_ini[MAX_PATH + 16];
static NuCfg nu_cfg;
static char nu_db_sql[8000];

static volatile LONG nu_cur_level;       /* stage of the car being driven (0 = none) */
static volatile LONG nu_hooked;          /* 1 once the database query hook is in: the upgrade works */
static volatile unsigned nu_active_garage;
static volatile LONG nu_garage_dirty = 1;
static volatile LONG nu_cur_ord;         /* car ordinal of the last UpgradeParts view */
static volatile LONG nu_log_left = 400;
static volatile LONG nu_kind_seen[4];
static uint64_t nu_last_garage_ms;

static void nu_say(const char *t);       /* provided by the including file */

static void nu_say_num(const char *label, long v) {
    char line[96]; size_t o = 0;
    while (label[o] && o < 70) { line[o] = label[o]; o++; }
    char d[16]; int nd = 0;
    if (v < 0) { line[o++] = '-'; v = -v; }
    if (!v) d[nd++] = '0';
    while (v) { d[nd++] = (char)('0' + v % 10); v /= 10; }
    while (nd) line[o++] = d[--nd];
    line[o] = 0;
    nu_say(line);
}

static void nu_say_sql(const char *label, const char *s, size_t n) {
    if (InterlockedExchangeAdd(&nu_log_left, -1) <= 0) return;
    char line[760]; size_t o = 0;
    while (label[o] && o < 40) { line[o] = label[o]; o++; }
    line[o++] = ':'; line[o++] = ' ';
    size_t shown = n < 640 ? n : 640;
    for (size_t i = 0; i < shown; i++) { char c = s[i]; line[o++] = (c == '\r' || c == '\n' || c == '\t') ? ' ' : c; }
    if (n > shown) { line[o++] = '.'; line[o++] = '.'; line[o++] = '.'; }
    line[o] = 0;
    nu_say(line);
}

static int nu_first_few(int kind, int few) { return InterlockedIncrement(&nu_kind_seen[kind]) <= few; }

static int nu_mapped(const void *p, size_t n) {
    MEMORY_BASIC_INFORMATION m;
    if (!p || !n || !VirtualQuery(p, &m, sizeof m)) return 0;
    if (m.State != MEM_COMMIT || (m.Protect & (PAGE_GUARD | PAGE_NOACCESS))) return 0;
    uintptr_t a = (uintptr_t)p, e = (uintptr_t)m.BaseAddress + m.RegionSize;
    return a <= UINTPTR_MAX - n && a + n <= e;
}

static size_t nu_cstr_len(const char *s, size_t max) {
    size_t n = 0;
    if (!s) return 0;
    while (n < max) {
        if (n == 0 || (((uintptr_t)(s + n)) & 0xFFF) == 0) { if (!nu_mapped(s + n, 1)) return 0; }
        if (!s[n]) return n;
        n++;
    }
    return 0;
}

/* The game code we expect at `rva`. Another mod may have hooked the same place first (the platform shares a hook
   between mods): then the function starts with MinHook's jump (E9 rel32 / FF 25), or a hooked call is still an
   E8 / E9. That counts as a match; the platform checks every hook against the exe on disk itself. */
static int nu_code_matches(uintptr_t rva, const unsigned char *expected, size_t n) {
    if (!nu_game || !nu_mapped(nu_game + rva, n)) return 0;
    size_t i = 0;
    while (i < n && nu_game[rva + i] == expected[i]) i++;
    if (i == n) return 1;
    const unsigned char *p = nu_game + rva;
    if (p[0] == 0xE9 || (n > 1 && p[0] == 0xFF && p[1] == 0x25)) return 1;
    return expected[0] == 0xE8 && p[0] == 0xE8;
}

/* ---- the ini: [Upgrade] settings, [GarageNitro] "<garage id>=<stage 0..3>", [GarageCar] "<garage id>=<car ordinal>" ---- */
static void nu_wide_num(wchar_t *o, long v) {
    char t[16]; NuBuf b; nu_begin(&b, t, 15); nu_addn(&b, v); t[b.at] = 0;
    for (size_t i = 0; i <= b.at; i++) o[i] = (wchar_t)(unsigned char)t[i];
}

/* "0.25" -> 25 (hundredths), 0 to 5.00; `def` if it isn't a number */
static int nu_parse_hundredths(const wchar_t *s, int def) {
    long whole = 0; int i = 0, any = 0, frac = 0, digits = 0;
    while (s[i] == L' ') i++;
    while (s[i] >= L'0' && s[i] <= L'9' && whole < 100) { whole = whole * 10 + (s[i] - L'0'); i++; any = 1; }
    if (s[i] == L'.' || s[i] == L',') {
        i++;
        while (s[i] >= L'0' && s[i] <= L'9' && digits < 2) { frac = frac * 10 + (s[i] - L'0'); i++; digits++; any = 1; }
        if (digits == 1) frac *= 10;
    }
    if (!any) return def;
    long h = whole * 100 + frac;
    return (int)(h > 500 ? 500 : h);
}

/* Loads [Upgrade]: Area, and Price1..4 (CR), Tank1..4 (seconds of NOS) and Recharge1..4 (seconds of NOS restored
   per second) of the four stages. Missing or bad
   values get the defaults, which are written into the file so they can be edited. The push is the same for every
   stage (the mod's NOS Boost Multiplier), so the Boost1..3 an older version wrote are removed. */
static void nu_load_config(const wchar_t *ini) {
    static const long def_price[NU_LEVELS] = { 0, 3000, 6000, 12000, 24000 };
    static const int def_tank[NU_LEVELS] = { 0, 5, 10, 20, 30 };
    static const int def_recharge[NU_LEVELS] = { 0, 20, 25, 30, 40 };   /* hundredths */
    nu_ini[0] = 0;
    for (int i = 0; ini && ini[i] && i < MAX_PATH; i++) { nu_ini[i] = ini[i]; nu_ini[i + 1] = 0; }
    nu_cfg.area = 1;
    for (int l = 0; l < NU_LEVELS; l++) { nu_cfg.price[l] = def_price[l]; nu_cfg.tank[l] = def_tank[l]; nu_cfg.recharge[l] = def_recharge[l]; }
    if (!nu_ini[0]) return;
    long area = (long)GetPrivateProfileIntW(L"Upgrade", L"Area", 1, nu_ini);
    nu_cfg.area = (area >= 1 && area <= 5) || area == 8 ? (int)area : 1;
    for (int l = 1; l < NU_LEVELS; l++) {
        wchar_t kp[12] = L"Price0", kt[12] = L"Tank0", kr[12] = L"Recharge0", kb[12] = L"Boost0", val[16], buf[32];
        kp[5] = kb[5] = (wchar_t)(L'0' + l);
        kt[4] = (wchar_t)(L'0' + l);
        kr[8] = (wchar_t)(L'0' + l);
        long p = (long)GetPrivateProfileIntW(L"Upgrade", kp, -1, nu_ini);
        if (p < 0 || p > 100000000L) { p = def_price[l]; nu_wide_num(val, p); WritePrivateProfileStringW(L"Upgrade", kp, val, nu_ini); }
        nu_cfg.price[l] = p;
        long t = (long)GetPrivateProfileIntW(L"Upgrade", kt, -1, nu_ini);
        if (t < 1 || t > 600) { t = def_tank[l]; nu_wide_num(val, t); WritePrivateProfileStringW(L"Upgrade", kt, val, nu_ini); }
        nu_cfg.tank[l] = (int)t;
        buf[0] = 0;
        GetPrivateProfileStringW(L"Upgrade", kr, L"", buf, 32, nu_ini);
        int r = buf[0] ? nu_parse_hundredths(buf, -1) : -1;
        if (r < 0) {
            r = def_recharge[l];
            wchar_t d[8] = { (wchar_t)(L'0' + r / 100), L'.', (wchar_t)(L'0' + (r % 100) / 10), (wchar_t)(L'0' + r % 10), 0 };
            WritePrivateProfileStringW(L"Upgrade", kr, d, nu_ini);
        }
        nu_cfg.recharge[l] = r;
        WritePrivateProfileStringW(L"Upgrade", kb, NULL, nu_ini);
    }
    wchar_t a[4]; nu_wide_num(a, nu_cfg.area);
    WritePrivateProfileStringW(L"Upgrade", L"Area", a, nu_ini);
}

/* ---- the saved stage per owned car, in FnFNitroGarage.json (where: nu_set_garage_file; the mod puts it beside the
   game's saves, in data\titles\1A96545B\FnFNitro\<player>\, outside the folder Azimuth hash-checks):
     { "version": 1, "cars": [ { "garageId": 32, "carOrdinal": 2183, "stage": 3 }, ... ] }
   garageId is the game's id of one owned car (two copies of the same model have different ones), carOrdinal the
   model it is (0 = not known yet), stage 0..3. The whole file is read at startup into a table that only grows
   (entries never move, so a pointer to one stays good) and written again, whole, after every change.
   An older version kept this in the ini ([GarageNitro] / [GarageCar]); those are moved into the file once. ---- */
typedef struct NuEntry { volatile LONG garage; volatile LONG ord; volatile LONG level; } NuEntry;
#define NU_MAX_CARS 1024
static NuEntry nu_cars[NU_MAX_CARS];
static volatile LONG nu_car_count;
static SRWLOCK nu_cars_lock = SRWLOCK_INIT;
static wchar_t nu_json[MAX_PATH + 32];

static NuEntry *nu_cache_find(long garage) {
    LONG n = nu_car_count;
    for (LONG i = 0; i < n; i++) if (nu_cars[i].garage == garage) return &nu_cars[i];
    return NULL;
}

/* writes the table to nu_json (through a temporary file, so a crash can't leave half a file). Lock held by the caller. */
static int nu_save_json_locked(void) {
    if (!nu_json[0]) return 0;
    wchar_t tmp[MAX_PATH + 40];
    int i = 0;
    while (nu_json[i] && i < MAX_PATH + 30) { tmp[i] = nu_json[i]; i++; }
    tmp[i++] = L'.'; tmp[i++] = L't'; tmp[i++] = L'm'; tmp[i++] = L'p'; tmp[i] = 0;
    HANDLE f = CreateFileW(tmp, GENERIC_WRITE, 0, NULL, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, NULL);
    if (f == INVALID_HANDLE_VALUE) { nu_say("could not write FnFNitroGarage.json"); return 0; }
    char line[160];
    NuBuf b;
    DWORD w;
    static const char head[] = "{\n  \"version\": 1,\n  \"cars\": [";
    BOOL ok = WriteFile(f, head, sizeof head - 1, &w, NULL);
    LONG n = nu_car_count, written = 0;
    for (LONG k = 0; k < n && ok; k++) {
        if (nu_cars[k].garage <= 0) continue;
        nu_begin(&b, line, sizeof line - 1);
        nu_adds(&b, written ? ",\n    { \"garageId\": " : "\n    { \"garageId\": ");
        nu_addn(&b, nu_cars[k].garage);
        nu_adds(&b, ", \"carOrdinal\": "); nu_addn(&b, nu_cars[k].ord);
        nu_adds(&b, ", \"stage\": "); nu_addn(&b, nu_cars[k].level);
        nu_adds(&b, " }");
        ok = WriteFile(f, line, (DWORD)b.at, &w, NULL);
        written++;
    }
    static const char tail[] = "\n  ]\n}\n";
    if (ok) ok = WriteFile(f, tail, sizeof tail - 1, &w, NULL);
    CloseHandle(f);
    if (!ok || !MoveFileExW(tmp, nu_json, MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH)) {
        DeleteFileW(tmp);
        nu_say("could not write FnFNitroGarage.json");
        return 0;
    }
    return 1;
}

/* a new entry (lock held by the caller), or NULL when the table is full */
static NuEntry *nu_add_locked(long garage, long ord, long level) {
    if (nu_car_count >= NU_MAX_CARS) return NULL;
    NuEntry *c = &nu_cars[nu_car_count];
    c->ord = (LONG)ord;
    c->level = (LONG)(level < 0 ? 0 : (level >= NU_LEVELS ? NU_LEVELS - 1 : level));
    c->garage = (LONG)garage;
    InterlockedIncrement(&nu_car_count);
    return c;
}

/* the number after "key": inside [p, end), or `def` */
static long nu_json_num(const char *p, const char *end, const char *key, long def) {
    size_t kl = nu_len(key);
    for (const char *q = p; q + kl < end; q++) {
        if (*q != '"' || q[kl + 1] != '"') continue;
        size_t j = 0;
        while (j < kl && q[1 + j] == key[j]) j++;
        if (j != kl) continue;
        const char *v = q + kl + 2;
        while (v < end && (*v == ' ' || *v == '\t' || *v == ':' || *v == '\r' || *v == '\n')) v++;
        int neg = v < end && *v == '-';
        if (neg) v++;
        long x;
        if (!nu_num(v, end, &x)) return def;
        return neg ? -x : x;
    }
    return def;
}

/* Where the file goes: set by the caller before nu_init (a full path); unset = next to the ini. */
static void nu_set_garage_file(const wchar_t *path) {
    int i = 0;
    for (; path && path[i] && i < MAX_PATH + 30; i++) nu_json[i] = path[i];
    nu_json[i] = 0;
}

/* makes every folder on the way to the file `path` */
static void nu_make_dirs(const wchar_t *path) {
    wchar_t d[MAX_PATH + 32];
    int i = 0;
    for (; path[i] && i < MAX_PATH + 30; i++) {
        d[i] = path[i];
        if ((path[i] == L'\\' || path[i] == L'/') && i > 2) { d[i] = 0; CreateDirectoryW(d, NULL); d[i] = path[i]; }
    }
}

/* adds the cars of one FnFNitroGarage.json (those not in the table yet). 1 if the file was there. Lock held. */
static int nu_read_json_locked(const wchar_t *path) {
    HANDLE f = CreateFileW(path, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
    if (f == INVALID_HANDLE_VALUE) return 0;
    LARGE_INTEGER sz;
    if (GetFileSizeEx(f, &sz) && sz.QuadPart > 0 && sz.QuadPart < (16 << 20)) {
        char *txt = (char *)HeapAlloc(GetProcessHeap(), 0, (SIZE_T)sz.QuadPart + 1);
        DWORD got = 0;
        if (txt && ReadFile(f, txt, (DWORD)sz.QuadPart, &got, NULL)) {
            const char *end = txt + got;
            const char *p = nu_find(txt, got, "\"cars\"");
            while (p && p < end) {                       /* every { ... } after "cars" is one car */
                while (p < end && *p != '{' && *p != ']') p++;
                if (p >= end || *p == ']') break;
                const char *e = p;
                while (e < end && *e != '}') e++;
                long g = nu_json_num(p, e, "garageId", 0);
                if (g > 0 && g < 2000000000L && !nu_cache_find(g))
                    nu_add_locked(g, nu_json_num(p, e, "carOrdinal", 0), nu_json_num(p, e, "stage", 0));
                p = e;
            }
        }
        if (txt) HeapFree(GetProcessHeap(), 0, txt);
    }
    CloseHandle(f);
    return 1;
}

/* Reads FnFNitroGarage.json, then moves in what older versions kept elsewhere: a FnFNitroGarage.json next to the
   ini, and the ini's [GarageNitro] / [GarageCar]. Called once from nu_init. */
static void nu_load_cars(void) {
    if (!nu_ini[0]) return;
    wchar_t old_json[MAX_PATH + 32];
    old_json[0] = 0;
    int slash = -1, i = 0;
    for (; nu_ini[i]; i++) if (nu_ini[i] == L'\\' || nu_ini[i] == L'/') slash = i;
    static const wchar_t name[] = L"FnFNitroGarage.json";
    if (slash + 1 + (int)(sizeof name / sizeof name[0]) < MAX_PATH + 32) {
        for (i = 0; i <= slash; i++) old_json[i] = nu_ini[i];
        for (int k = 0; name[k]; k++) old_json[i++] = name[k];
        old_json[i] = 0;
    }
    if (!nu_json[0]) nu_set_garage_file(old_json);
    if (!nu_json[0]) return;
    nu_make_dirs(nu_json);

    AcquireSRWLockExclusive(&nu_cars_lock);
    nu_read_json_locked(nu_json);
    int moved = 0, old_there = 0;
    if (old_json[0] && lstrcmpiW(old_json, nu_json) != 0) {
        LONG before = nu_car_count;
        old_there = nu_read_json_locked(old_json);
        moved += (int)(nu_car_count - before);
    }

    /* the ini of an older version: [GarageNitro] <garage id>=<stage>, [GarageCar] <garage id>=<car ordinal> */
    wchar_t keys[8192];
    DWORD kn = GetPrivateProfileStringW(L"GarageNitro", NULL, L"", keys, 8192, nu_ini);
    for (wchar_t *k = keys; kn && *k; k += lstrlenW(k) + 1) {
        long g = 0;
        for (wchar_t *d = k; *d >= L'0' && *d <= L'9' && g < 200000000L; d++) g = g * 10 + (*d - L'0');
        if (g <= 0 || nu_cache_find(g)) continue;
        long lv = (long)GetPrivateProfileIntW(L"GarageNitro", k, 0, nu_ini);
        long ord = (long)GetPrivateProfileIntW(L"GarageCar", k, 0, nu_ini);
        if (nu_add_locked(g, ord, lv)) moved++;
    }
    if (moved || kn || old_there) {
        if (nu_save_json_locked()) {       /* only once the new file is written are the old places emptied */
            if (kn) {
                WritePrivateProfileStringW(L"GarageNitro", NULL, NULL, nu_ini);
                WritePrivateProfileStringW(L"GarageCar", NULL, NULL, nu_ini);
            }
            if (old_there) DeleteFileW(old_json);
            nu_say_num("cars moved into the new FnFNitroGarage.json: ", moved);
        }
    }
    ReleaseSRWLockExclusive(&nu_cars_lock);
    nu_say_num("cars in FnFNitroGarage.json: ", nu_car_count);
}

/* the entry of an owned car, added (stage 0) if it has none yet */
static NuEntry *nu_cache_get(long garage) {
    if (garage <= 0 || garage >= 2000000000L) return NULL;
    NuEntry *c = nu_cache_find(garage);
    if (c) return c;
    AcquireSRWLockExclusive(&nu_cars_lock);
    c = nu_cache_find(garage);
    if (!c) c = nu_add_locked(garage, 0, 0);   /* not written until something is stored for it */
    ReleaseSRWLockExclusive(&nu_cars_lock);
    return c;
}

static void nu_store(NuEntry *c, long ord, int lvl) {
    AcquireSRWLockExclusive(&nu_cars_lock);
    const int changed = c->level != lvl || (ord > 0 && c->ord != ord);
    c->level = lvl;
    if (ord > 0) c->ord = (LONG)ord;
    if ((long)c->garage == (long)nu_active_garage) nu_cur_level = lvl;
    if (changed) nu_save_json_locked();
    ReleaseSRWLockExclusive(&nu_cars_lock);
}

/* saved stage of one owned car; `ord` = the model it is (0 = not known, no check). Another model under the same
   garage id (the id of a sold car being reused) means the saved stage is not this car's: forget it. */
static int nu_get_level(long garage, long ord) {
    NuEntry *c = nu_cache_get(garage);
    if (!c) return 0;
    if (ord > 0 && c->ord > 0 && c->ord != ord) { nu_store(c, ord, 0); return 0; }
    return (int)c->level;
}
static void nu_set_level(long garage, long ord, int lvl) {
    NuEntry *c = nu_cache_get(garage);
    if (!c) return;
    nu_store(c, ord, lvl);
}

/* ---- which owned car is being driven ---- */
static void nu_activate(unsigned g) {
    nu_active_garage = g;
    NuEntry *c = nu_cache_get((long)g);
    nu_cur_level = c ? c->level : 0;
    nu_say_num("garage id of the driven car ", (long)g);
    nu_say_num("nitrous stage on it ", (long)nu_cur_level);
}

typedef void *(*NuVirtualGetter)(void *);
typedef unsigned (*NuGarageGetter)(void *);
static NuGarageGetter nu_real_garage_getter;

static unsigned nu_read_current_garage(void) {
    static const unsigned char head[] = { 0x40, 0x53, 0x48, 0x83, 0xEC, 0x40, 0x48, 0xC7, 0x44, 0x24, 0x20, 0xFE, 0xFF, 0xFF, 0xFF, 0x4C, 0x8D, 0x05 };
    if (!nu_code_matches(NU_RVA_CURRENT_GARAGE, head, sizeof head)) return 0;
    void *const *rp = (void *const *)(nu_game + NU_RVA_PROFILE_ROOT);
    if (!nu_mapped(rp, 8) || !*rp) return 0;
    void *root = *rp;
    void **vt = nu_mapped(root, 8) ? *(void ***)root : NULL;
    if (!vt || !nu_mapped(vt + 9, 8) || !vt[9]) return 0;                    /* slot 0x48 */
    void *mid = ((NuVirtualGetter)vt[9])(root);
    if (!mid || !nu_mapped(mid, 8)) return 0;
    void **vt2 = *(void ***)mid;
    if (!vt2 || !nu_mapped(vt2 + 27, 8) || !vt2[27]) return 0;               /* slot 0xD8 */
    void *holder = ((NuVirtualGetter)vt2[27])(mid);
    if (!holder || !nu_mapped(holder, 16) || !*(void **)((unsigned char *)holder + 8)) return 0;
    unsigned g = ((NuGarageGetter)(nu_game + NU_RVA_CURRENT_GARAGE))(holder);
    return (g > 0 && g < 2000000000u) ? g : 0;
}

/* The garage id is read only where the game itself reads its save data (the thread that runs the database
   queries), never from a physics or HUD thread, and rarely: every call of the game's own getter is recorded (hooked),
   and the chain is called by us only when the car is unknown or the physics saw another car object (nu_mark_dirty),
   at most once in 2 seconds. (1.5.0 also read it every 3 seconds; the pause menu then froze, so that is gone.) */
static unsigned nu_getter_hook(void *holder) {
    unsigned g = nu_real_garage_getter ? nu_real_garage_getter(holder) : 0;
    if (g > 0 && g < 2000000000u && g != nu_active_garage) nu_activate(g);
    return g;
}
static void nu_mark_dirty(void) { nu_garage_dirty = 1; }
static volatile LONG nu_refresh_logs = 12;
static void nu_refresh_garage(void) {
    if (!nu_garage_dirty && nu_active_garage) return;
    uint64_t now = GetTickCount64();
    if (now - nu_last_garage_ms < 2000u) return;
    nu_last_garage_ms = now;
    nu_garage_dirty = 0;
    if (InterlockedExchangeAdd(&nu_refresh_logs, -1) > 0) nu_say("reading the garage id of the driven car");
    unsigned g = nu_read_current_garage();       /* goes through nu_getter_hook, which records it */
    if (g && g != nu_active_garage) nu_activate(g);
}

/* ---- buffers for rewritten statements: a ring, so the game can still read the one it was given after the call returned ---- */
static char *volatile nu_ring[16];
static volatile LONG nu_ring_i;
static char *nu_alloc(size_t cap) { return (char *)HeapAlloc(GetProcessHeap(), 0, cap); }
static void nu_drop(char *p) { if (p) HeapFree(GetProcessHeap(), 0, p); }
static const char *nu_publish(char *buf) {
    LONG i = (LONG)((unsigned long)InterlockedIncrement(&nu_ring_i) & 15u);
    char *old = nu_ring[i];
    nu_ring[i] = buf;
    nu_drop(old);
    return buf;
}

enum { NU_K_VIEW, NU_K_UPDATE, NU_K_LIST, NU_K_OTHER };

/* Cars the kit isn't offered to, by car ordinal (the game's car id): set by the includer (its DisabledCars), may be
   NULL. Their upgrade list is left as the game made it, so the NOS Kit isn't in it. */
static int (*nu_car_excluded)(long ordinal);
static volatile LONG nu_excluded_logged;

/* ---- a locked tune (one downloaded from Community Garage): Custom upgrade shows only mods' parts ----
   With a locked setup, the game's Custom upgrade button asks "remove the setup?" (0xED07B0, which tests the setup's
   locked bit with 0x2E7780) and won't open the shop without removing it. For that button only, the test is answered
   "not locked", and while that car is in the shop the upgrade types the shop lists (its menu queries that read
   View_UpgradeTypes by area, see nu_ui_query_hook) are cut to the parts mods add (part enums 47 and up: this mod's NOS Kit is 47,
   Underglow's kit 48), so the game's own parts, which a tune depends on, stay locked. The game builds its upgrade
   views when the car is loaded, long before the shop opens, so the shop's queries are filtered, not the views.
   It ends when another car is chosen, when another garage button tests the lock (Tuning, Auto upgrade) and when the
   free-roam HUD is back. Tuning and Auto upgrade keep the game's prompt, and the shop's own Tune car shortcut shows
   it too (nu_shop_tune_hook). */
#define NU_RVA_CUSTOM_GATE_CALL 0x00EC0883u   /* Custom upgrade button: its call of the prompt 0xED07B0 */
#define NU_RVA_LOCK_TEST_CALL   0x00ED07EDu   /* in the prompt: its call of the setup's locked-bit test 0x2E7780 */
#define NU_MOD_PART_ENUM_MIN    47
typedef unsigned char (*NuGateFn)(void *page, void *car, void *r8, void *on_remove, void *on_go);
typedef unsigned (*NuLockTestFn)(void *setup);
static NuGateFn nu_real_gate;
static NuLockTestFn nu_real_lock_test;
static __declspec(thread) int nu_in_custom_gate;
static volatile LONG nu_locked_garage;        /* garage id of the car whose locked tune got in; -1 = id unknown; 0 = none */
static volatile LONG nu_lock_logs = 8;

static __declspec(thread) int nu_in_shop_prompt;

static unsigned char nu_gate_hook(void *page, void *car, void *r8, void *on_remove, void *on_go) {
    nu_locked_garage = 0;                      /* set again by nu_lock_test_hook if this car's tune is locked */
    nu_in_custom_gate = 1;
    unsigned char r = nu_real_gate ? nu_real_gate(page, car, r8, on_remove, on_go) : 0;
    nu_in_custom_gate = 0;
    return r;
}

static unsigned nu_lock_test_hook(void *setup) {
    unsigned locked = nu_real_lock_test ? nu_real_lock_test(setup) : 0;
    if (nu_in_shop_prompt) return locked;      /* our own prompt from the shop's Tune car: the game's answer, and the filter stays */
    if (!nu_in_custom_gate) {                  /* Tuning, Auto upgrade...: the game's own prompt, and the filter ends */
        nu_locked_garage = 0;
        return locked;
    }
    if (locked) {
        nu_locked_garage = nu_active_garage ? (LONG)nu_active_garage : -1;
        if (InterlockedDecrement(&nu_lock_logs) >= 0) nu_say("locked tune: Custom upgrade opens with only the parts mods add");
        return 0;
    }
    return 0;
}

/* The current car (0xCED510 then 0x2DCA30, as the Custom upgrade button gets it at 0xEC0855): a reference the caller
   owns (the prompt 0xED07B0 releases the one it's given). */
#define NU_RVA_CAR_MGR     0x00CED510u
#define NU_RVA_CAR_REF     0x002DCA30u
#define NU_RVA_LOCK_TEST   0x002E7780u   /* the setup's locked bit (bit 4 of +0x2E0) */
typedef void *(*NuCarMgrFn)(void);
typedef void *(*NuCarRefFn)(void *mgr, void **out);
static void *nu_current_car_ref(void *slot[1]) {
    *slot = NULL;
    return ((NuCarRefFn)(nu_game + NU_RVA_CAR_REF))(((NuCarMgrFn)(nu_game + NU_RVA_CAR_MGR))(), slot);
}
/* Is the current car's tune still locked? (It isn't after the prompt's Yes removed it.) */
static int nu_tune_still_locked(void) {
    void *slot[1];
    void **ref = (void **)nu_current_car_ref(slot);
    void *car = ref ? *ref : NULL;
    if (!car) return 0;
    unsigned locked = ((NuLockTestFn)(nu_game + NU_RVA_LOCK_TEST))(car);
    void **vt = *(void ***)car;
    ((void (*)(void *))vt[3])(car);            /* release our reference (vtable +0x18, as the prompt does) */
    return locked != 0;
}

static int nu_lock_filter_now(void) {
    LONG g = nu_locked_garage;
    if (!g) return 0;
    if (g != -1 && (unsigned)g != nu_active_garage) { nu_locked_garage = 0; return 0; }   /* another car since */
    if (nu_api && nu_api->api_version >= 10 && nu_api->ui_status && (nu_api->ui_status(nu_mod) & FH2_UI_ON_SCREEN)) {
        nu_locked_garage = 0;                  /* back on the road */
        return 0;
    }
    if (!nu_tune_still_locked()) {             /* the tune was removed (the prompt's Yes): the shop is the game's again */
        nu_locked_garage = 0;
        if (InterlockedDecrement(&nu_lock_logs) >= 0) nu_say("locked tune: removed; the upgrade shop lists every part again");
        return 0;
    }
    return 1;
}

/* A query that lists upgrade types by area ("... View_UpgradeTypes AS UpgradeTypes WHERE UpgradeTypes.AreaId = ...",
   for the area tiles and for the types in an area): only the types of mods' parts. Returns 1 with the new text in b. */
static int nu_types_filter(const char *in, size_t n, NuBuf *b) {
    static const char key[] = "UpgradeTypes WHERE UpgradeTypes.AreaId = ";
    const char *p = in, *end = in + n;
    int hits = 0;
    for (;;) {
        const char *k = nu_find(p, (size_t)(end - p), key);
        if (!k) break;
        const char *w = k + 13;                /* just after "UpgradeTypes " : "WHERE " */
        nu_add(b, p, (size_t)(w - p) + 6);
        nu_adds(b, "UpgradeTypes.PartEnum >= ");
        nu_addn(b, NU_MOD_PART_ENUM_MIN);
        nu_adds(b, " AND ");
        p = w + 6;
        hits++;
    }
    if (!hits) return 0;
    nu_add(b, p, (size_t)(end - p));
    return !b->bad;
}

/* The menus' own queries don't go through the database hook: a page hands its SQL to a data source (0x140C3F0,
   which prepares it itself). The upgrade shop's type lists are among them, so the filter is applied there. */
#define NU_RVA_UI_QUERY 0x0140C3F0u
typedef void *(*NuUiQueryFn)(void *source, const char *sql, void *db);
static NuUiQueryFn nu_real_ui_query;
static void *nu_ui_query_hook(void *source, const char *sql, void *db) {
    if (nu_locked_garage && sql && nu_lock_filter_now()) {
        size_t len = nu_cstr_len(sql, 0x40000);
        if (len && nu_has(sql, len, "View_UpgradeTypes")) {
            char *buf = nu_alloc(len + 512);
            if (buf) {
                NuBuf b;
                nu_begin(&b, buf, len + 511);
                if (nu_types_filter(sql, len, &b)) {
                    buf[b.at] = 0;
                    if (InterlockedDecrement(&nu_lock_logs) >= 0) nu_say("locked tune: the upgrade shop lists only mods' parts");
                    void *r = nu_real_ui_query ? nu_real_ui_query(source, buf, db) : NULL;   /* it copies the text */
                    nu_drop(buf);
                    return r;
                }
                nu_drop(buf);
            }
        }
    }
    return nu_real_ui_query ? nu_real_ui_query(source, sql, db) : NULL;
}

/* The shop's X "Tune car" (0xEBECF0, which fires the game's tune_menu event) opens Tune Setup without asking about the
   lock: the game never lets a locked tune into the shop. While the locked car is in the shop it shows the game's own
   "SETUP FILE LOCKED, remove the setup?" prompt instead: the prompt function (0xED07B0, called directly, not through
   the hooked call, so no mod answers "not locked"), over the shop page (the page on screen: over the Upgrades page
   behind it the game crashed), with the current car (0xCED510 then 0x2DCA30, as the Custom upgrade button gets it at
   0xEC0855) and nothing to do after it (empty callbacks). No keeps the shop as it is; Yes removes the tune the
   game's way (its removal only uses the car, not the page), and the filter then ends by itself (nu_lock_filter_now
   checks the lock each time), so the shop lists every part and X opens Tune Setup as usual. Returns 1: handled. */
#define NU_RVA_SHOP_TUNE   0x00EBECF0u
#define NU_RVA_LOCK_PROMPT 0x00ED07B0u
typedef unsigned char (*NuShopTuneFn)(void *page, void *arg);
static NuShopTuneFn nu_real_shop_tune;
static unsigned char nu_shop_tune_hook(void *page, void *arg) {
    if (page && nu_locked_garage && nu_lock_filter_now()) {
        void *car_slot[1];
        void *car = nu_current_car_ref(car_slot);
        __declspec(align(16)) unsigned char on_remove[64] = {0}, on_go[64] = {0};   /* empty callbacks */
        nu_in_shop_prompt = 1;
        unsigned char shown = ((NuGateFn)(nu_game + NU_RVA_LOCK_PROMPT))(page, car, NULL, on_remove, on_go);
        nu_in_shop_prompt = 0;
        if (shown) {
            if (InterlockedDecrement(&nu_lock_logs) >= 0) nu_say("locked tune: Tune car in the shop shows the game's locked setup prompt");
            return 1;
        }
        nu_locked_garage = 0;                  /* the tune isn't locked any more (removed): the shop is the game's again */
    }
    return nu_real_shop_tune ? nu_real_shop_tune(page, arg) : 0;
}

/* Returns the statement to run: `sql` itself, or a rewritten copy. */
static const char *nu_rewrite(const char *sql, size_t len) {
    if (len < 24) return sql;
    NuBuf b; char *buf; long ord, garage; int lvl;
    if (sql[0] == 'C' && nu_starts(sql, len, "CREATE VIEW")) {
        buf = nu_alloc(len + 2048);
        if (!buf) return sql;
        nu_begin(&b, buf, len + 2047);
        if (nu_view(sql, len, &b, &ord, &nu_cfg)) {
            buf[b.at] = 0;
            if (nu_cur_ord != (LONG)ord) nu_garage_dirty = 1;   /* another car: read the driven car's garage id again soon */
            nu_cur_ord = (LONG)ord;
            if (nu_car_excluded && nu_car_excluded(ord)) {       /* no NOS in this car (DisabledCars): no kit for sale */
                if (InterlockedExchange(&nu_excluded_logged, (LONG)ord) != (LONG)ord)
                    nu_say_num("no NOS Kit in the garage for car ordinal (DisabledCars) ", ord);
                nu_drop(buf);
                return sql;
            }
            if (nu_first_few(NU_K_VIEW, 3)) nu_say_num("upgrade list built for car ordinal ", ord);
            return nu_publish(buf);
        }
        nu_drop(buf);
        return sql;
    }
    if (sql[0] == 'U') {
        buf = nu_alloc(len + 256);
        if (!buf) return sql;
        nu_begin(&b, buf, len + 255);
        if (nu_update(sql, len, &b, &lvl, &garage)) {
            buf[b.at] = 0;
            nu_set_level(garage, nu_cur_ord, lvl);
            if (nu_first_few(NU_K_UPDATE, 12)) {
                nu_say_sql("install nitrous kit", sql, len);
                nu_say_num("  stage ", lvl);
                nu_say_num("  garage id ", garage);
                nu_say_num("  car ordinal ", nu_cur_ord);
            }
            return nu_publish(buf);
        }
        nu_drop(buf);
        return sql;
    }
    if (sql[0] == 'S') {
        if (nu_starts(sql, len, "SELECT 1 From Profile0_Career_PurchasedParts") && nu_stock_check(sql, len)) {
            /* "is this part bought?" for our STOCK entry: always yes (the game has no part object for our type) */
            if (nu_first_few(NU_K_OTHER, 6)) nu_say_sql("stock entry counts as bought", sql, len);
            return "SELECT 1";
        }
        if (nu_starts(sql, len, "SELECT PartTable.PartId AS id") && nu_partlist_enum(sql, len, &garage)) {
            lvl = nu_get_level(garage, nu_cur_ord);
            buf = nu_alloc(len + 64);
            if (!buf) return sql;
            nu_begin(&b, buf, len + 63);
            if (nu_partlist(sql, len, &b, lvl)) {
                buf[b.at] = 0;
                if (nu_first_few(NU_K_LIST, 4)) { nu_say_sql("part list", sql, len); nu_say_num("  installed stage ", lvl); nu_say_num("  garage id ", garage); }
                return nu_publish(buf);
            }
            nu_drop(buf);
            if (nu_first_few(NU_K_OTHER, 6)) nu_say_sql("part list NOT recognised", sql, len);
            return sql;
        }
    }
    /* Any other statement about our parts runs as it is. Buying a stage is the game's own:
       INSERT INTO Profile0_Career_PurchasedParts (GarageId, PartEnum, PartId, ManufacturerId, PricePaid)
       VALUES (<garage>, 47, 90047<stage>, -1, <price>), so the save keeps which stages were bought and the game
       lets a car switch back to one it owns for free (it asks "SELECT 1 From Profile0_Career_PurchasedParts ..."). */
    return sql;
}

typedef void *(*NuQueryFn)(void *, void **, const char *);
static NuQueryFn nu_real_query;
static void *nu_query_hook(void *self, void **out, const char *sql) {
    nu_refresh_garage();
    size_t len = nu_cstr_len(sql, 0x40000);
    const char *use = sql;
    if (len) use = nu_rewrite(sql, len);
    return nu_real_query ? nu_real_query(self, out, use) : NULL;
}

/* ---- our texts: the game's string lookup (table, key) -> UTF-16 text; for our keys, which no table has,
   it returns our text instead of "" ---- */
typedef const uint16_t *(*NuLocLookup)(void *, unsigned, unsigned);
static NuLocLookup nu_real_lookup;
#define NU_TEXT_WCHARS 256
/* Two banks: a new language's texts are written into the bank the game isn't reading, then that one is switched
   to, so a lookup never sees half a text. (A text the game still holds from two languages ago may change under it;
   it copies what it shows, and the language rarely changes.) */
static uint16_t nu_texts[2][NU_KEY_LAST - NU_KEY_FIRST + 1][NU_TEXT_WCHARS];
static volatile LONG nu_text_bank;
static SRWLOCK nu_texts_lock = SRWLOCK_INIT;
static void nu_build_texts(void) {
    char tmp[NU_TEXT_MAX];
    AcquireSRWLockExclusive(&nu_texts_lock);
    const LONG bank = nu_text_bank ^ 1;
    for (unsigned k = NU_KEY_FIRST; k <= NU_KEY_LAST; k++) {
        const char *t = nu_key_text(k, tmp, &nu_cfg);
        uint16_t *o = nu_texts[bank][k - NU_KEY_FIRST];
        int n = t && t[0] ? MultiByteToWideChar(CP_UTF8, 0, t, -1, (wchar_t *)o, NU_TEXT_WCHARS) : 0;   /* UTF-8 -> UTF-16 */
        if (n <= 0) n = 1;
        o[n - 1] = 0;
    }
    InterlockedExchange(&nu_text_bank, bank);
    ReleaseSRWLockExclusive(&nu_texts_lock);
}
/* The texts again, in the language now (the game picks its language after the mod starts, and can change it). */
static void nu_rebuild_texts(void) { if (nu_mod) nu_build_texts(); }
static const uint16_t *nu_lookup_hook(void *mgr, unsigned table, unsigned key) {
    const uint16_t *r = nu_real_lookup ? nu_real_lookup(mgr, table, key) : NULL;
    unsigned k = key & 0xFFFFu;
    if (k >= NU_KEY_FIRST && k <= NU_KEY_LAST) {
        const uint16_t *ours = nu_texts[nu_text_bank & 1][k - NU_KEY_FIRST];
        if (ours[0] && (!r || !r[0])) return ours;
    }
    return r;
}

static DWORD WINAPI nu_install_worker(LPVOID unused) {
    (void)unused;
    nu_game = (unsigned char *)nu_api->wait_for_code(0xFFFFFFFFu);
    if (!nu_game) { nu_say("the game's code was not ready; the nitrous upgrade is not active"); return 0; }
    static const unsigned char lookup_head[] = { 0x48, 0x83, 0xEC, 0x38, 0xB8, 0xFF, 0xFF, 0x00, 0x00, 0x45, 0x8B, 0xC8, 0x66, 0x3B, 0xD0 };
    static const unsigned char garage_head[] = { 0x40, 0x53, 0x48, 0x83, 0xEC, 0x40, 0x48, 0xC7, 0x44, 0x24, 0x20, 0xFE, 0xFF, 0xFF, 0xFF, 0x4C, 0x8D, 0x05 };
    nu_build_texts();
    FH2Hook *hl = NULL, *hg = NULL;
    if (nu_code_matches(NU_RVA_LOC_LOOKUP, lookup_head, sizeof lookup_head))
        hl = nu_api->hook_function(nu_mod, "string lookup (nitrous kit names)", nu_game + NU_RVA_LOC_LOOKUP, (void *)nu_lookup_hook, (void **)&nu_real_lookup);
    if (hl && nu_api->enable_hooks(nu_mod, hl)) nu_say("names: NOS Kit, Stock, Stage 1..4 NOS");
    else nu_say("the game's string lookup is not the expected code: the nitrous upgrade names stay empty");
    if (nu_code_matches(NU_RVA_CURRENT_GARAGE, garage_head, sizeof garage_head))
        hg = nu_api->hook_function(nu_mod, "current garage id (game getter)", nu_game + NU_RVA_CURRENT_GARAGE, (void *)nu_getter_hook, (void **)&nu_real_garage_getter);
    if (hg) nu_api->enable_hooks(nu_mod, hg);
    void **slot_vt = NULL;
    for (int tries = 0; tries < 1200 && !slot_vt; tries++) {          /* the database object exists a moment after start */
        void *const *gp = (void *const *)(nu_game + NU_RVA_DB_GLOBAL);
        if (nu_mapped(gp, 8) && *gp && nu_mapped(*gp, 8)) {
            void **vt = *(void ***)*gp;
            if (nu_mapped(vt, (NU_DB_SLOT + 1) * sizeof(void *)) && vt[NU_DB_SLOT] && nu_mapped(vt[NU_DB_SLOT], 16)) slot_vt = vt;
        }
        if (!slot_vt) Sleep(500);
    }
    if (!slot_vt) { nu_say("the game's database object was not found; the nitrous upgrade is not active"); return 0; }
    FH2Hook *h = nu_api->hook_function(nu_mod, "database query (nitrous kit)", slot_vt[NU_DB_SLOT], (void *)nu_query_hook, (void **)&nu_real_query);
    if (!h || !nu_api->enable_hooks(nu_mod, h)) { nu_say("could not hook the database query function; the nitrous upgrade is not active"); return 0; }
    nu_hooked = 1;
    nu_say("nitrous upgrade active: Garage > Upgrades > Custom upgrade > Engine > Nitrous Kit");

    /* A locked tune: Custom upgrade with only mods' parts (see nu_gate_hook) */
    static const unsigned char gate_call[] = { 0xE8, 0x28, 0xFF, 0x00, 0x00 };   /* call 0xED07B0 */
    static const unsigned char test_call[] = { 0xE8, 0x8E, 0x6F, 0x41, 0xFF };   /* call 0x2E7780 */
    if (nu_api->hook_call && nu_code_matches(NU_RVA_CUSTOM_GATE_CALL, gate_call, sizeof gate_call) &&
        nu_code_matches(NU_RVA_LOCK_TEST_CALL, test_call, sizeof test_call)) {
        FH2Hook *hc = nu_api->hook_call(nu_mod, "Custom upgrade button (locked tune prompt)", nu_game + NU_RVA_CUSTOM_GATE_CALL, (void *)nu_gate_hook, (void **)&nu_real_gate);
        FH2Hook *ht = nu_api->hook_call(nu_mod, "setup locked test (locked tune prompt)", nu_game + NU_RVA_LOCK_TEST_CALL, (void *)nu_lock_test_hook, (void **)&nu_real_lock_test);
        static const unsigned char ui_query_head[] = { 0x40, 0x57, 0x48, 0x83, 0xEC, 0x60, 0x48, 0xC7, 0x44, 0x24, 0x20, 0xFE, 0xFF, 0xFF, 0xFF };
        FH2Hook *hq = nu_code_matches(NU_RVA_UI_QUERY, ui_query_head, sizeof ui_query_head)
            ? nu_api->hook_function(nu_mod, "menu data source query (locked tune: mods' parts only)", nu_game + NU_RVA_UI_QUERY, (void *)nu_ui_query_hook, (void **)&nu_real_ui_query)
            : NULL;
        static const unsigned char shop_tune_head[] = { 0x48, 0x89, 0x5C, 0x24, 0x08, 0x57, 0x48, 0x83, 0xEC, 0x40, 0x48, 0x8B, 0xD9 };
        FH2Hook *hx = nu_code_matches(NU_RVA_SHOP_TUNE, shop_tune_head, sizeof shop_tune_head)
            ? nu_api->hook_function(nu_mod, "upgrade shop Tune car (locked tune: blocked)", nu_game + NU_RVA_SHOP_TUNE, (void *)nu_shop_tune_hook, (void **)&nu_real_shop_tune)
            : NULL;
        /* the filter and the Tune car block first: without them the bypass would open every part and the tune */
        if (hq && hx && hc && ht && nu_api->enable_hooks(nu_mod, hq) && nu_api->enable_hooks(nu_mod, hx) &&
            nu_api->enable_hooks(nu_mod, hc) && nu_api->enable_hooks(nu_mod, ht))
            nu_say("locked tunes: Custom upgrade offers the parts mods add (NOS Kit, Underglow); the game's own parts stay locked");
        else
            nu_say("could not hook the locked tune prompt; a locked tune still has to be removed to fit the NOS Kit");
    } else {
        nu_say("the locked tune prompt is not the expected code; a locked tune still has to be removed to fit the NOS Kit");
    }
    return 0;
}

/* Called from fh2mod_init (after load_config). Needs the platform API with add_sql and hooks (api_version >= 3). */
/* The mod's own upgrade icons (the PNGs in icons/, packed into icon_data.h) are handed to the game as files under
   media\ui\textures\data_bound\Upgrade_Parts.zip\Custom\ through the platform (set_file): nothing of the game
   is changed on disk, the files are mediaoverride copies that the platform removes again with the mod. */
static void nu_install_icons(const FH2ModApi *api, FH2Mod *mod) {
    static const char base[] = "ui/textures/data_bound/Upgrade_Parts/";
    if (ICON_COUNT == 0 || api->api_version < 2 || !api->set_file) return;
    int ok = 0, total = 0;
    for (const IconEntry *e = k_icons; e->slot; e++) {
        char path[200]; int n = 0;
        for (int i = 0; base[i]; i++) path[n++] = base[i];
        icon_name(e, path + n, '/');
        unsigned size = icon_unpack(e, g_icon_buf);
        total++;
        if (api->set_file(mod, path, g_icon_buf, size)) ok++;
    }
    char msg[96] = "upgrade icons handed to the game: ";
    int m = 0; while (msg[m]) m++;
    msg[m++] = (char)('0' + (ok / 10) % 10); msg[m++] = (char)('0' + ok % 10);
    msg[m++] = '/'; msg[m++] = (char)('0' + (total / 10) % 10); msg[m++] = (char)('0' + total % 10); msg[m] = 0;
    nu_say(msg);
}

static int nu_init(const FH2ModApi *api, FH2Mod *mod, const wchar_t *ini) {
    nu_api = api; nu_mod = mod;
    if (!api || api->api_version < 3 || api->size < offsetof(FH2ModApi, add_sql) + sizeof(api->add_sql) || !api->hook_function || !api->enable_hooks || !api->wait_for_code || !api->add_sql) return 0;
    nu_load_config(ini);
    nu_load_cars();
    nu_install_icons(api, mod);
    NuBuf b; nu_begin(&b, nu_db_sql, sizeof nu_db_sql - 1);
    if (!nu_database_sql(&b, &nu_cfg)) { nu_say("internal error: the database statements do not fit"); return 0; }
    nu_db_sql[b.at] = 0;
    api->add_sql(mod, nu_db_sql);
    HANDLE t = CreateThread(NULL, 0, nu_install_worker, NULL, 0, NULL);
    if (!t) { nu_say("could not start the installer thread"); return 0; }
    CloseHandle(t);
    return 1;
}

/* what the rest of the mod reads */
static int nu_ready(void) { return nu_hooked != 0; }
static int nu_level(void) { LONG v = nu_cur_level; return v < 0 ? 0 : (v >= NU_LEVELS ? NU_LEVELS - 1 : (int)v); }
/* seconds of NOS in a full tank of the stage (0 = no NOS) */
static float nu_tank(int level) { return level <= 0 ? 0.0f : (float)nu_cfg.tank[level >= NU_LEVELS ? NU_LEVELS - 1 : level]; }
/* seconds of NOS the stage restores per second while not boosting */
static float nu_recharge(int level) { return level <= 0 ? 0.0f : (float)nu_cfg.recharge[level >= NU_LEVELS ? NU_LEVELS - 1 : level] / 100.0f; }
#endif
