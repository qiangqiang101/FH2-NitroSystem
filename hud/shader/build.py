# Builds the combined shader: FH2's RadialBar pixel shader, unchanged for every element, plus F&F's radial and
# digital nitrous bars for elements whose AngleAmount is 0.123 (radial) or 0.456 (digital), and F&F's analog gauge
# for 0.654: values no other element uses.
import ctypes, sys
from asm2hlsl import translate
src = open
def body(name): return '\n'.join('    ' + l for l in translate(open(name).read().splitlines()))
hlsl = r'''
// The same constants, by name, as FH2's RadialBar.
cbuffer PSConstants : register(b0) {
    float4 DiffuseColor; float4 BackgroundColor;
    float Ratio; float TargetRatio; float TipGlowFade; float ShadowIntensity;
    float AngleAmount; float BarWidth;
};
float4 Cv(int n) {
    return n == 0 ? DiffuseColor : n == 1 ? BackgroundColor : n == 2 ? float4(Ratio, TargetRatio, TipGlowFade, ShadowIntensity)
                                                                     : float4(AngleAmount, BarWidth, 0.0, 0.0);
}
Texture2D t0 : register(t0);
SamplerState s0 : register(s0);
struct PSIn { float4 pos : SV_POSITION; float3 uv : TEXCOORD1; float4 t2 : TEXCOORD2; };
// F&F's PSConstants for the nitrous bars: DiffuseColor; Ratio, Time, Active. Here: FZMaterial's colour; the
// RadialBar's Ratio and TipGlowFade (Time: 0; F&F's bars don't use it).
float SAT(float x) { return saturate(x); }
// Comparisons give 1 or 0 rather than all-bits masks (a NaN, which a translation layer may change), and every 'and'
// in these shaders is mask & value, so it's a select.
float LT(float a, float b) { return a < b ? 1.0 : 0.0; }
float GE(float a, float b) { return a >= b ? 1.0 : 0.0; }
float AND(float m, float b) { return m != 0.0 ? b : 0.0; }
float MOVC(float c, float a, float b) { return c != 0.0 ? a : b; }
float FLOOR(float x) { return floor(x); }
#define HEX(h) asfloat(h##u)
float4 NOS(int i) { return i == 0 ? DiffuseColor : float4(Ratio, 0.0, TipGlowFade, 0.0); }
float4 main(PSIn i) : SV_TARGET {
    float4 r0 = 0, r1 = 0, r2 = 0, r3 = 0, r4 = 0, r5 = 0, r6 = 0, o0 = 0;
    float4 v1 = float4(i.uv, 0);
    float mode = AngleAmount;
    [branch] if (abs(mode - 0.123) < 0.002) {
#define CB(n) NOS(n)
%RADIAL%
#undef CB
        return o0 * v1.z;
    }
    // Fast & Furious's analog gauge (its pink redline): fill, redline, large and small dashes in Ratio, TargetRatio,
    // TipGlowFade and ShadowIntensity
    [branch] if (abs(mode - 0.654) < 0.002) {
#define CB(n) float4(Ratio, TargetRatio, TipGlowFade, ShadowIntensity)
%GDIG%
#undef CB
        return o0;
    }
    [branch] if (abs(mode - 0.456) < 0.002) {
#define CB(n) NOS(n)
%DIGITAL%
#undef CB
        return o0 * v1.z;
    }
#define CB(n) Cv(n)
%ORIG%
#undef CB
    return o0;
}
'''.replace('%RADIAL%', body('nos_radial.asm')).replace('%DIGITAL%', body('nos_digital.asm')).replace('%ORIG%', body('radialbar.asm')).replace('%GDIG%', body('ff_gauge_analog.asm'))

HELPERS = hlsl[hlsl.index('float SAT'):hlsl.index('float4 NOS')]
def compile_hlsl(text, name):
    d3d = ctypes.WinDLL('d3dcompiler_47.dll')
    d3d.D3DCompile.argtypes = [ctypes.c_char_p, ctypes.c_size_t, ctypes.c_char_p, ctypes.c_void_p, ctypes.c_void_p,
                               ctypes.c_char_p, ctypes.c_char_p, ctypes.c_uint, ctypes.c_uint, ctypes.POINTER(ctypes.c_void_p), ctypes.POINTER(ctypes.c_void_p)]
    code = ctypes.c_void_p(); err = ctypes.c_void_p()
    b = text.encode()
    hr = d3d.D3DCompile(b, len(b), name.encode(), None, None, b'main', b'ps_5_0', (1 << 11) | (1 << 14), 0, ctypes.byref(code), ctypes.byref(err))
    def blob(p):
        vt = ctypes.cast(ctypes.cast(p, ctypes.POINTER(ctypes.c_void_p))[0], ctypes.POINTER(ctypes.c_void_p))
        getp = ctypes.WINFUNCTYPE(ctypes.c_void_p, ctypes.c_void_p)(vt[3]); gets = ctypes.WINFUNCTYPE(ctypes.c_size_t, ctypes.c_void_p)(vt[4])
        return ctypes.string_at(getp(p), gets(p))
    if err.value: print(blob(err).decode(errors='replace'))
    if hr != 0: sys.exit('%s: compile failed %x' % (name, hr & 0xffffffff))
    return blob(code)
open('combined.hlsl', 'w').write(hlsl)
out = compile_hlsl(hlsl, 'combined.hlsl')
open('combined.dxbc', 'wb').write(out)
print('combined', len(out))
# Fast & Furious's speedometer gauges (its pink redline), for the Fast & Furious theme.
GAUGE = r'''
cbuffer PSConstants : register(b0) { float fillAmount; float redLineAmount; float largeDash; float smallDash; };
struct PSIn { float4 pos : SV_POSITION; float3 uv : TEXCOORD1; float4 t2 : TEXCOORD2; };
%HELPERS%
#define CB(n) float4(fillAmount, redLineAmount, largeDash, smallDash)
float4 main(PSIn i) : SV_TARGET {
    float4 r0 = 0, r1 = 0, r2 = 0, r3 = 0, r4 = 0, r5 = 0, r6 = 0, o0 = 0;
    float4 v1 = float4(i.uv, 0);
%BODY%
    return o0;
}
'''

# The digital gauge (the game's slot 197): FH2's, or F&F's (pink redline) when LargeDash is -7 (the digital gauge
# doesn't use LargeDash; the game's element binds it, ours sets -7).
GAUGE197 = r'''
cbuffer PSConstants : register(b0) { float fillAmount; float redLineAmount; float largeDash; float smallDash; };
struct PSIn { float4 pos : SV_POSITION; float3 uv : TEXCOORD1; float4 t2 : TEXCOORD2; };
%HELPERS%
#define CB(n) float4(fillAmount, redLineAmount, largeDash, smallDash)
float4 main(PSIn i) : SV_TARGET {
    float4 r0 = 0, r1 = 0, r2 = 0, r3 = 0, r4 = 0, r5 = 0, r6 = 0, o0 = 0;
    float4 v1 = float4(i.uv, 0);
    [branch] if (largeDash < -6.5 && largeDash > -7.5) {
%FF%
        return o0;
    }
%FH2%
    return o0;
}
'''
t = GAUGE197.replace('%HELPERS%', HELPERS).replace('%FF%', body('ff_gauge_digital.asm')).replace('%FH2%', body('fh2_gauge_digital.asm'))
open('gauge_digital.hlsl', 'w').write(t)
g = compile_hlsl(t, 'gauge_digital.hlsl')
open('gauge_digital.dxbc', 'wb').write(g)
print('digital combined', len(g))
