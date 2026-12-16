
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
    { float tx_ = v1.x * 2.0 + -1.0; float ty_ = v1.y * 2.0 + -1.0;
      r0.x = tx_; r0.y = ty_; }
    r0.z = max(abs(r0.y), abs(r0.x));
    r0.z = 1.0 / r0.z;
    r0.w = min(abs(r0.y), abs(r0.x));
    r0.z = r0.z * r0.w;
    r0.w = r0.z * r0.z;
    r1.x = r0.w * 0.020835 + -0.085133;
    r1.x = r0.w * r1.x + 0.180141;
    r1.x = r0.w * r1.x + -0.330299;
    r0.w = r0.w * r1.x + 0.999866;
    r1.x = r0.w * r0.z;
    r1.x = r1.x * -2.0 + 1.570796;
    r1.y = LT(abs(r0.y), abs(r0.x));
    r1.x = AND(r1.y, r1.x);
    r0.z = r0.z * r0.w + r1.x;
    r0.w = LT((-r0.y), r0.y);
    r0.w = AND(r0.w, HEX(0xc0490fdb));
    r0.z = r0.w + r0.z;
    r0.w = min((-r0.y), r0.x);
    r0.w = LT(r0.w, (-r0.w));
    r1.x = max((-r0.y), r0.x);
    r0.x = r0.x * r0.x + r0.y * r0.y;
    r0.x = sqrt(r0.x);
    r0.y = GE(r1.x, (-r1.x));
    r0.y = AND(r0.y, r0.w);
    r0.y = MOVC(r0.y, (-r0.z), r0.z);
    r0.y = r0.y * 0.159155 + 0.347;
    r0.z = r0.y * 4.22833 + 0.001;
    r0.w = (-r0.y) * 4.22833 + 1.001;
    { float tz_ = SAT(r0.z * 333.333344); float tw_ = SAT(r0.w * 333.333344);
      r0.z = tz_; r0.w = tw_; }
    r0.z = r0.w * r0.z;
    { float tx_ = r0.y * 4.22833; float ty_ = r0.y * 1409.443481;
      r1.x = tx_; r1.y = ty_; }
    r0.y = r0.y * 4.22833 + (-CB(1).x);
    { float ty_ = SAT(r1.x); float tz_ = SAT(r1.y);
      r1.y = ty_; r1.z = tz_; }
    r0.w = r1.y * 4.0 + -0.5;
    r1.y = FLOOR(r0.w);
    r0.w = r0.w + (-r1.y);
    r1.y = r0.w + -0.468;
    r0.w = (-r0.w) + 0.532;
    { float ty_ = SAT(r0.y * 333.333344); float tw_ = SAT(r0.w * 83.333336);
      r0.y = ty_; r0.w = tw_; }
    r1.y = SAT(r1.y * 83.333336);
    r0.w = r0.w * r1.y;
    { float tx_ = (-r0.x) + 0.8; float ty_ = (-r0.x) + 0.71; float tz_ = (-r0.x) + 0.732;
      r2.x = tx_; r2.y = ty_; r2.z = tz_; }
    { float ty_ = r0.x + -0.732; float tw_ = r0.x + -0.702;
      r1.y = ty_; r1.w = tw_; }
    { float ty_ = SAT(r1.y * 100.0); float tw_ = SAT(r1.w * 7.812502);
      r1.y = ty_; r1.w = tw_; }
    { float tx_ = SAT(r2.x * 100.0); float ty_ = SAT(r2.y * 100.0); float tz_ = SAT(r2.z * 50.0);
      r2.x = tx_; r2.y = ty_; r2.z = tz_; }
    r0.x = (-r2.x) + r2.y;
    r0.x = r0.w * r0.x + r2.x;
    r0.x = r1.y * r0.x;
    r0.w = r1.w * 3.14159;
    { float t_ = r0.w;
      r0.w = sin(t_);
    }
    r0.x = r0.z * r0.x;
    { float tx_ = (-CB(0).x) + 1.0; float ty_ = (-CB(0).y) + 1.0; float tz_ = (-CB(0).z) + 1.0; float tw_ = (-CB(0).w) + 0.3;
      r3.x = tx_; r3.y = ty_; r3.z = tz_; r3.w = tw_; }
    { float tx_ = r0.y * r3.x + CB(0).x; float ty_ = r0.y * r3.y + CB(0).y; float tz_ = r0.y * r3.z + CB(0).z; float tw_ = r0.y * r3.w + CB(0).w;
      r3.x = tx_; r3.y = ty_; r3.z = tz_; r3.w = tw_; }
    { float tx_ = r0.y * 0.0 + 1.0; float ty_ = r0.y * 0.0 + 1.0; float tz_ = r0.y * 0.0 + 1.0; float tw_ = r0.y * -0.65 + 0.95;
      r4.x = tx_; r4.y = ty_; r4.z = tz_; r4.w = tw_; }
    { float tx_ = r3.x + (-r4.z); float ty_ = r3.y + (-r4.z); float tz_ = r3.z + (-r4.z); float tw_ = r3.w + (-r4.w);
      r3.x = tx_; r3.y = ty_; r3.z = tz_; r3.w = tw_; }
    { float tx_ = r1.z * r3.x + r4.x; float ty_ = r1.z * r3.y + r4.y; float tz_ = r1.z * r3.z + r4.z; float tw_ = r1.z * r3.w + r4.w;
      r3.x = tx_; r3.y = ty_; r3.z = tz_; r3.w = tw_; }
    r0.x = r0.x * r3.w;
    { float ty_ = r2.z + r3.x; float tz_ = r2.z + r3.y; float tw_ = r2.z + r3.z;
      r1.y = ty_; r1.z = tz_; r1.w = tw_; }
    { float ty_ = r0.x * r1.y; float tz_ = r0.x * r1.z; float tw_ = r0.x * r1.w;
      r1.y = ty_; r1.z = tz_; r1.w = tw_; }
    r0.y = LT(r1.x, CB(1).x);
    r0.z = r1.x / CB(1).x;
    r0.z = r0.z + -1.0;
    r1.x = AND(r0.y, HEX(0x3f800000));
    r1.x = r0.x * r1.x;
    o0.w = r0.x;
    r0.x = CB(1).x * 20.0;
    r0.x = r0.x * (-r0.z) + 1.0;
    r0.z = r0.z * 2.0 + 1.0;
    r0.x = SAT(MOVC(r0.y, r0.z, r0.x));
    r0.y = r0.x * r0.w;
    r0.y = r0.y * CB(1).z;
    r0.y = r0.y * 0.2;
    r0.y = abs(r0.y) * r0.x;
    r0.z = CB(1).z + CB(1).z;
    r0.y = r0.z * r0.y;
    r0.y = r0.y * 1.0;
    r0.x = r0.x * r0.z + (-r0.y);
    r0.x = r1.x * r0.x + r0.y;
    { float tx_ = r0.x * 0.6 + r1.y; float ty_ = r0.x * 0.6 + r1.z; float tz_ = r0.x * 1.0 + r1.w;
      r0.x = tx_; r0.y = ty_; r0.z = tz_; }
    r0.w = LT(0.0, CB(1).x);
    { float tx_ = MOVC(r0.w, r0.x, r1.y); float ty_ = MOVC(r0.w, r0.y, r1.z); float tz_ = MOVC(r0.w, r0.z, r1.w);
      o0.x = tx_; o0.y = ty_; o0.z = tz_; }
#undef CB
        return o0 * v1.z;
    }
    // Fast & Furious's analog gauge (its pink redline): fill, redline, large and small dashes in Ratio, TargetRatio,
    // TipGlowFade and ShadowIntensity
    [branch] if (abs(mode - 0.654) < 0.002) {
#define CB(n) float4(Ratio, TargetRatio, TipGlowFade, ShadowIntensity)
    { float tx_ = v1.x * 2.0 + -1.0; float ty_ = v1.y * 2.0 + -1.0; float tz_ = v1.x * 2.0 + -1.01; float tw_ = v1.y * 2.0 + -1.01;
      r0.x = tx_; r0.y = ty_; r0.z = tz_; r0.w = tw_; }
    r1.x = max(abs(r0.y), abs(r0.x));
    r1.x = 1.0 / r1.x;
    r1.y = min(abs(r0.y), abs(r0.x));
    r1.x = r1.x * r1.y;
    r1.y = r1.x * r1.x;
    r1.z = r1.y * 0.020835 + -0.085133;
    r1.z = r1.y * r1.z + 0.180141;
    r1.z = r1.y * r1.z + -0.330299;
    r1.y = r1.y * r1.z + 0.999866;
    r1.z = r1.y * r1.x;
    r1.z = r1.z * -2.0 + 1.570796;
    r1.w = LT(abs(r0.y), abs(r0.x));
    r1.z = AND(r1.w, r1.z);
    r1.x = r1.x * r1.y + r1.z;
    r1.y = LT((-r0.y), r0.y);
    r1.y = AND(r1.y, HEX(0xc0490fdb));
    r1.x = r1.y + r1.x;
    r1.y = min((-r0.y), r0.x);
    r1.y = LT(r1.y, (-r1.y));
    r1.z = max((-r0.y), r0.x);
    r1.z = GE(r1.z, (-r1.z));
    r1.y = AND(r1.z, r1.y);
    r1.x = MOVC(r1.y, (-r1.x), r1.x);
    r1.x = r1.x * 0.159155 + 0.335;
    r1.y = r1.x * 1.492537;
    r1.z = CB(0).w * -0.5;
    r1.z = max(r1.z, r1.y);
    r1.w = CB(0).w * 0.5 + 1.0;
    r1.z = min(r1.w, r1.z);
    { float tz_ = r1.z / CB(0).z; float tw_ = r1.z / CB(0).w;
      r1.z = tz_; r1.w = tw_; }
    { float tz_ = r1.z + -0.5; float tw_ = r1.w + -0.5;
      r1.z = tz_; r1.w = tw_; }
    { float tx_ = FLOOR(r1.z); float ty_ = FLOOR(r1.w);
      r2.x = tx_; r2.y = ty_; }
    { float tz_ = r1.z + (-r2.x); float tw_ = r1.w + (-r2.y);
      r1.z = tz_; r1.w = tw_; }
    { float tx_ = 0.005 / CB(0).z; float ty_ = 0.002 / CB(0).w; float tz_ = 0.003 / CB(0).z; float tw_ = 0.003 / CB(0).w;
      r2.x = tx_; r2.y = ty_; r2.z = tz_; r2.w = tw_; }
    { float tx_ = r1.z + r2.x; float ty_ = r1.w + r2.y;
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = r3.x + -0.5; float ty_ = r3.y + -0.5;
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = SAT(r3.x / r2.z); float ty_ = SAT(r3.y / r2.w);
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = r2.x + 0.5; float ty_ = r2.y + 0.5;
      r2.x = tx_; r2.y = ty_; }
    { float tz_ = (-r1.z) + r2.x; float tw_ = (-r1.w) + r2.y;
      r1.z = tz_; r1.w = tw_; }
    { float tz_ = SAT(r1.z / r2.z); float tw_ = SAT(r1.w / r2.w);
      r1.z = tz_; r1.w = tw_; }
    { float tz_ = r1.z * r3.x; float tw_ = r1.w * r3.y;
      r1.z = tz_; r1.w = tw_; }
    r2.x = r0.x * r0.x + r0.y * r0.y;
    r2.x = sqrt(r2.x);
    { float ty_ = (-r2.x) + 0.865; float tz_ = (-r2.x) + 0.775; float tw_ = (-r2.x) + 0.76;
      r2.y = ty_; r2.z = tz_; r2.w = tw_; }
    r2.x = r2.x + -0.74;
    { float tx_ = SAT(r2.x * 100.0); float ty_ = SAT(r2.y * 100.0); float tz_ = SAT(r2.z * 100.0); float tw_ = SAT(r2.w * 50.0);
      r2.x = tx_; r2.y = ty_; r2.z = tz_; r2.w = tw_; }
    r3.x = (-r2.y) + r2.z;
    r1.z = r1.z * r3.x + r2.y;
    r2.y = (-r1.z) + r2.z;
    r1.z = r1.w * r2.y + r1.z;
    r1.z = r2.x * r1.z;
    r1.w = r1.x * 1.492537 + 0.03;
    r1.w = SAT(r1.w * 333.333344);
    r2.x = (-r1.x) * 1.492537 + 1.03;
    { float ty_ = r1.x * 1.492537 + (-CB(0).x); float tz_ = r1.x * 1.492537 + (-CB(0).y);
      r2.y = ty_; r2.z = tz_; }
    { float ty_ = SAT(r2.y * 333.333344); float tz_ = SAT(r2.z * 333.333344);
      r2.y = ty_; r2.z = tz_; }
    r1.x = SAT(r2.x * 333.333344);
    r1.x = r1.x * r1.w;
    r1.z = r1.x * r1.z;
    { float tx_ = r2.y * 0.0 + 1.0; float ty_ = r2.y * 0.0 + 0.082353; float tz_ = r2.y * 0.0 + 0.298039; float tw_ = r2.y * -0.05 + 1.0;
      r3.x = tx_; r3.y = ty_; r3.z = tz_; r3.w = tw_; }
    { float tx_ = r2.y * 0.0 + 1.0; float ty_ = r2.y * 0.0 + 1.0; float tz_ = r2.y * 0.0 + 1.0; float tw_ = r2.y * -0.65 + 0.95;
      r4.x = tx_; r4.y = ty_; r4.z = tz_; r4.w = tw_; }
    { float tx_ = r3.x + (-r4.z); float ty_ = r3.y + (-r4.z); float tz_ = r3.z + (-r4.z); float tw_ = r3.w + (-r4.w);
      r3.x = tx_; r3.y = ty_; r3.z = tz_; r3.w = tw_; }
    { float tx_ = r2.z * r3.x + r4.x; float ty_ = r2.z * r3.y + r4.y; float tz_ = r2.z * r3.z + r4.z; float tw_ = r2.z * r3.w + r4.w;
      r3.x = tx_; r3.y = ty_; r3.z = tz_; r3.w = tw_; }
    r1.z = r1.z * r3.w;
    { float tx_ = r2.w * 0.2 + r3.x; float ty_ = r2.w * 0.2 + r3.y; float tz_ = r2.w * 0.2 + r3.z;
      r2.x = tx_; r2.y = ty_; r2.z = tz_; }
    r0.z = r0.z * r0.z + r0.w * r0.w;
    r0.z = sqrt(r0.z);
    r0.w = r0.z + -0.73;
    r0.z = (-r0.z) + 0.875;
    { float tz_ = SAT(r0.z * 25.0); float tw_ = SAT(r0.w * 25.0);
      r0.z = tz_; r0.w = tw_; }
    r0.z = r0.z * r0.w;
    r0.z = r1.x * r0.z;
    r0.z = r0.z * 0.2;
    r3.w = max(r0.z, r1.z);
    r0.z = r3.w * 0.5 + 0.5;
    { float tx_ = CB(0).y + 0.015; float tw_ = CB(0).x + -0.015;
      r1.x = tx_; r1.w = tw_; }
    r0.w = max(r1.x, r1.y);
    r0.w = min(r1.w, r0.w);
    r0.w = r0.w * 0.67 + -0.335;
    r0.w = r0.w * 6.2832;
    { float t_ = r0.w;
      r1.x = sin(t_);
      r4.x = cos(t_);
    }
    r1.y = r4.x;
    { float tx_ = (-r1.x) * 0.8025 + r0.x; float ty_ = (-r1.y) * -0.8025 + r0.y;
      r0.x = tx_; r0.y = ty_; }
    r0.x = r0.x * r0.x + r0.y * r0.y;
    r0.x = sqrt(r0.x);
    r0.x = r0.x * 7.0;
    r0.x = min(r0.x, 1.0);
    r0.y = r0.x * r0.x;
    r0.x = r0.x * 2.0 + -3.0;
    r0.x = r0.y * r0.x + 1.0;
    r0.x = r0.z * r0.x;
    r0.y = (-CB(0).y) + CB(0).x;
    r0.y = SAT(r0.y * 16.666668);
    r0.x = r0.y * r0.x;
    { float tx_ = r0.x * 1.0; float ty_ = r0.x * 0.082353; float tz_ = r0.x * 0.298039;
      r0.x = tx_; r0.y = ty_; r0.z = tz_; }
    { float tx_ = r2.x * r1.z + r0.x; float ty_ = r2.y * r1.z + r0.y; float tz_ = r2.z * r1.z + r0.z;
      r3.x = tx_; r3.y = ty_; r3.z = tz_; }
    { float tx_ = r3.x * v1.z; float ty_ = r3.y * v1.z; float tz_ = r3.z * v1.z; float tw_ = r3.w * v1.z;
      o0.x = tx_; o0.y = ty_; o0.z = tz_; o0.w = tw_; }
#undef CB
        return o0;
    }
    [branch] if (abs(mode - 0.456) < 0.002) {
#define CB(n) NOS(n)
    { float tx_ = v1.x + -0.085; float ty_ = v1.y + -0.4; float tz_ = v1.x + -0.085; float tw_ = v1.y + -0.3;
      r0.x = tx_; r0.y = ty_; r0.z = tz_; r0.w = tw_; }
    r1.x = r0.x * 1.204819 + 0.001;
    r1.y = (-r0.x) * 1.204819 + 1.001;
    { float tx_ = SAT(r1.x * 333.333344); float ty_ = SAT(r1.y * 333.333344);
      r1.x = tx_; r1.y = ty_; }
    r1.x = r1.y * r1.x;
    { float tx_ = r0.x * 1.204819; float ty_ = r0.y * 100.0; float tz_ = r0.z * 401.606415; float tw_ = r0.w * 2.222222;
      r2.x = tx_; r2.y = ty_; r2.z = tz_; r2.w = tw_; }
    r0.x = r0.x * 1.204819 + (-CB(1).x);
    { float tx_ = SAT(r2.x); float ty_ = SAT(r2.y); float tz_ = SAT(r2.z); float tw_ = SAT(r2.w);
      r3.x = tx_; r3.y = ty_; r3.z = tz_; r3.w = tw_; }
    r0.y = r3.x * 4.0 + -0.5;
    r0.z = FLOOR(r0.y);
    r0.y = (-r0.z) + r0.y;
    r0.z = r0.y + -0.468;
    r0.y = (-r0.y) + 0.532;
    { float tx_ = SAT(r0.x * 333.333344); float ty_ = SAT(r0.y * 83.333336); float tz_ = SAT(r0.z * 83.333336);
      r0.x = tx_; r0.y = ty_; r0.z = tz_; }
    r0.y = r0.y * r0.z;
    { float ty_ = (-v1.y) + 0.65; float tz_ = (-v1.y) + 0.25; float tw_ = (-v1.y) + 0.4;
      r1.y = ty_; r1.z = tz_; r1.w = tw_; }
    { float ty_ = SAT(r1.y * 100.0); float tz_ = SAT(r1.z * 100.0); float tw_ = SAT(r1.w * 50.0);
      r1.y = ty_; r1.z = tz_; r1.w = tw_; }
    r0.z = (-r1.y) + r1.z;
    r0.y = r0.y * r0.z + r1.y;
    r0.y = r3.y * r0.y;
    r0.y = r1.x * r0.y;
    { float tx_ = (-CB(0).x) + 1.0; float ty_ = (-CB(0).y) + 1.0; float tz_ = (-CB(0).z) + 1.0; float tw_ = (-CB(0).w) + 0.3;
      r4.x = tx_; r4.y = ty_; r4.z = tz_; r4.w = tw_; }
    { float tx_ = r0.x * r4.x + CB(0).x; float ty_ = r0.x * r4.y + CB(0).y; float tz_ = r0.x * r4.z + CB(0).z; float tw_ = r0.x * r4.w + CB(0).w;
      r4.x = tx_; r4.y = ty_; r4.z = tz_; r4.w = tw_; }
    { float tx_ = r0.x * 0.0 + 1.0; float ty_ = r0.x * 0.0 + 1.0; float tz_ = r0.x * 0.0 + 1.0; float tw_ = r0.x * -0.65 + 0.95;
      r5.x = tx_; r5.y = ty_; r5.z = tz_; r5.w = tw_; }
    { float tx_ = r4.x + (-r5.z); float ty_ = r4.y + (-r5.z); float tz_ = r4.z + (-r5.z); float tw_ = r4.w + (-r5.w);
      r4.x = tx_; r4.y = ty_; r4.z = tz_; r4.w = tw_; }
    { float tx_ = r3.z * r4.x + r5.x; float ty_ = r3.z * r4.y + r5.y; float tz_ = r3.z * r4.z + r5.z; float tw_ = r3.z * r4.w + r5.w;
      r4.x = tx_; r4.y = ty_; r4.z = tz_; r4.w = tw_; }
    r0.x = r3.w * 3.14159;
    { float t_ = r0.x;
      r0.x = sin(t_);
    }
    r0.y = r0.y * r4.w;
    { float tx_ = r1.w + r4.x; float ty_ = r1.w + r4.y; float tz_ = r1.w + r4.z;
      r1.x = tx_; r1.y = ty_; r1.z = tz_; }
    { float tx_ = r0.y * r1.x; float ty_ = r0.y * r1.y; float tz_ = r0.y * r1.z;
      r1.x = tx_; r1.y = ty_; r1.z = tz_; }
    r0.z = LT(r2.x, CB(1).x);
    r0.w = r2.x / CB(1).x;
    r0.w = r0.w + -1.0;
    r1.w = AND(r0.z, HEX(0x3f800000));
    r1.w = r0.y * r1.w;
    o0.w = r0.y;
    r0.y = CB(1).x * 20.0;
    r0.y = r0.y * (-r0.w) + 1.0;
    r0.w = r0.w * 2.0 + 1.0;
    r0.y = SAT(MOVC(r0.z, r0.w, r0.y));
    r0.x = r0.y * r0.x;
    r0.x = r0.x * CB(1).z;
    r0.x = r0.x * 0.2;
    r0.x = abs(r0.x) * r0.y;
    r0.z = CB(1).z + CB(1).z;
    r0.x = r0.z * r0.x;
    r0.y = r0.y * r0.z + (-r0.x);
    r0.x = r1.w * r0.y + r0.x;
    { float tx_ = r0.x * 0.6 + r1.x; float ty_ = r0.x * 0.6 + r1.y; float tz_ = r0.x * 1.0 + r1.z;
      r0.x = tx_; r0.y = ty_; r0.z = tz_; }
    r0.w = LT(0.0, CB(1).x);
    { float tx_ = MOVC(r0.w, r0.x, r1.x); float ty_ = MOVC(r0.w, r0.y, r1.y); float tz_ = MOVC(r0.w, r0.z, r1.z);
      o0.x = tx_; o0.y = ty_; o0.z = tz_; }
#undef CB
        return o0 * v1.z;
    }
#define CB(n) Cv(n)
    { float tx_ = v1.x * 2.0 + -1.0; float ty_ = v1.y * 2.0 + -1.0;
      r0.x = tx_; r0.y = ty_; }
    r0.z = max(abs(r0.y), abs(r0.x));
    r0.z = 1.0 / r0.z;
    r0.w = min(abs(r0.y), abs(r0.x));
    r0.z = r0.z * r0.w;
    r0.w = r0.z * r0.z;
    r1.x = r0.w * 0.020835 + -0.085133;
    r1.x = r0.w * r1.x + 0.180141;
    r1.x = r0.w * r1.x + -0.330299;
    r0.w = r0.w * r1.x + 0.999866;
    r1.x = r0.w * r0.z;
    r1.x = r1.x * -2.0 + 1.570796;
    r1.y = LT(abs(r0.y), abs(r0.x));
    r1.x = AND(r1.y, r1.x);
    r0.z = r0.z * r0.w + r1.x;
    r0.w = LT(r0.y, (-r0.y));
    r0.w = AND(r0.w, HEX(0xc0490fdb));
    r0.z = r0.w + r0.z;
    r0.w = min(r0.y, (-r0.x));
    r0.w = LT(r0.w, (-r0.w));
    r1.x = max(r0.y, (-r0.x));
    r0.x = r0.x * r0.x + r0.y * r0.y;
    r0.x = sqrt(r0.x);
    r0.y = GE(r1.x, (-r1.x));
    r0.y = AND(r0.y, r0.w);
    r0.y = MOVC(r0.y, (-r0.z), r0.z);
    r0.z = (-CB(3).x) * 1.0125 + 1.0;
    r0.z = r0.z * 3.141593 + 0.0125;
    r0.w = r0.z + r0.y;
    r0.z = (-r0.y) + r0.z;
    { float tx_ = r0.w + 0.2; float tz_ = r0.x + -0.56; float tw_ = r0.x + -0.435;
      r1.x = tx_; r1.z = tz_; r1.w = tw_; }
    r0.w = SAT(r0.w * 80.0);
    r1.y = CB(3).y + 0.56;
    r1.y = (-r0.x) + r1.y;
    r0.x = r1.y + 0.125;
    { float tx_ = SAT(r1.x * 5.0); float ty_ = SAT(r1.y * 128.0); float tz_ = SAT(r1.z * 128.0); float tw_ = SAT(r1.w * 8.0);
      r1.x = tx_; r1.y = ty_; r1.z = tz_; r1.w = tw_; }
    r1.y = r1.y * r1.z;
    r1.y = r0.w * r1.y;
    r0.x = SAT(r0.x * 8.0);
    r0.x = r0.x * r1.w;
    r0.x = r1.x * r0.x;
    r1.x = r0.z + 0.2;
    r0.z = SAT(r0.z * 80.0);
    r0.z = r0.z * r1.y;
    r1.x = SAT(r1.x * 5.0);
    r0.x = r0.x * r1.x;
    r0.x = r0.x * CB(2).w;
    r1.x = CB(2).x * 2.0 + -1.0;
    r1.y = (-CB(3).x) + 1.0;
    r1.x = r1.y * r1.x;
    r0.y = r1.x * 3.141593 + (-r0.y);
    r1.x = r1.x * 3.141593 + 0.04;
    { float t_ = r1.x;
      r1.x = sin(t_);
      r2.x = cos(t_);
    }
    r0.y = SAT(r0.y * 80.0);
    r1.y = CB(2).x + -0.005;
    r1.y = SAT(r1.y * 1000.0);
    r0.y = min(r0.y, r1.y);
    { float tx_ = CB(0).x + (-CB(1).x); float ty_ = CB(0).y + (-CB(1).y); float tz_ = CB(0).z + (-CB(1).z); float tw_ = CB(0).w + (-CB(1).w);
      r3.x = tx_; r3.y = ty_; r3.z = tz_; r3.w = tw_; }
    { float tx_ = r0.y * r3.x + CB(1).x; float ty_ = r0.y * r3.y + CB(1).y; float tz_ = r0.y * r3.z + CB(1).z; float tw_ = r0.y * r3.w + CB(1).w;
      r3.x = tx_; r3.y = ty_; r3.z = tz_; r3.w = tw_; }
    r0.y = r0.z * r3.w;
    { float ty_ = r0.y * r3.x; float tz_ = r0.y * r3.y; float tw_ = r0.y * r3.z;
      r1.y = ty_; r1.z = tz_; r1.w = tw_; }
    r0.x = max(r0.x, r0.y);
    { float ty_ = v1.y + -0.5; float tz_ = v1.x + -0.5;
      r0.y = ty_; r0.z = tz_; }
    { float ty_ = r0.y * r1.x; float tz_ = r0.z * r1.x;
      r2.y = ty_; r2.z = tz_; }
    r0.y = r2.x * r0.y + (-r2.z);
    r0.z = r2.x * r0.z + r2.y;
    r0.y = r0.y * 125.0 + -24.0;
    { float tx_ = r0.z * 3.472222; float ty_ = r0.y * 0.027778;
      r2.x = tx_; r2.y = ty_; }
    { float ty_ = (-r2.x) + 1.0; float tz_ = (-r2.y) + 1.0;
      r0.y = ty_; r0.z = tz_; }
    { float4 s_ = t0.Sample(s0, float2(r0.y, r0.z));
      r2.x = s_.x;
      r2.y = s_.y;
      r2.z = s_.z;
      r2.w = s_.w;
    }
    { float tx_ = r0.w * r2.x; float ty_ = r0.w * r2.y; float tz_ = r0.w * r2.z; float tw_ = r0.w * r2.w;
      r2.x = tx_; r2.y = ty_; r2.z = tz_; r2.w = tw_; }
    { float tx_ = r2.x * CB(2).z; float ty_ = r2.y * CB(2).z; float tz_ = r2.z * CB(2).z; float tw_ = r2.w * CB(2).z;
      r3.x = tx_; r3.y = ty_; r3.z = tz_; r3.w = tw_; }
    r0.y = (-r2.w) * CB(2).z + 1.0;
    { float tx_ = r1.y * r0.y + r3.x; float ty_ = r1.z * r0.y + r3.y; float tz_ = r1.w * r0.y + r3.z;
      r1.x = tx_; r1.y = ty_; r1.z = tz_; }
    r1.w = max(r0.x, r3.w);
    { float tx_ = r1.x * v1.z; float ty_ = r1.y * v1.z; float tz_ = r1.z * v1.z; float tw_ = r1.w * v1.z;
      o0.x = tx_; o0.y = ty_; o0.z = tz_; o0.w = tw_; }
#undef CB
    return o0;
}
