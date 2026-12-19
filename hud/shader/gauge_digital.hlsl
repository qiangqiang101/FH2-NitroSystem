
cbuffer PSConstants : register(b0) { float fillAmount; float redLineAmount; float largeDash; float smallDash; };
struct PSIn { float4 pos : SV_POSITION; float3 uv : TEXCOORD1; float4 t2 : TEXCOORD2; };
float SAT(float x) { return saturate(x); }
// Comparisons give 1 or 0 rather than all-bits masks (a NaN, which a translation layer may change), and every 'and'
// in these shaders is mask & value, so it's a select.
float LT(float a, float b) { return a < b ? 1.0 : 0.0; }
float GE(float a, float b) { return a >= b ? 1.0 : 0.0; }
float AND(float m, float b) { return m != 0.0 ? b : 0.0; }
float MOVC(float c, float a, float b) { return c != 0.0 ? a : b; }
float FLOOR(float x) { return floor(x); }
#define HEX(h) asfloat(h##u)

#define CB(n) float4(fillAmount, redLineAmount, largeDash, smallDash)
float4 main(PSIn i) : SV_TARGET {
    float4 r0 = 0, r1 = 0, r2 = 0, r3 = 0, r4 = 0, r5 = 0, r6 = 0, o0 = 0;
    float4 v1 = float4(i.uv, 0);
    [branch] if (largeDash < -6.5 && largeDash > -7.5) {
    { float tx_ = v1.x * 300.0 + -22.200001; float tz_ = v1.y * 60.0 + -28.700001;
      r0.x = tx_; r0.z = tz_; }
    r0.w = r0.x * 0.192157;
    r0.w = FLOOR(r0.w);
    r0.w = max(r0.w, 0.0);
    r0.w = min(r0.w, 48.0);
    r0.w = r0.x * 0.192157 + (-r0.w);
    r0.w = r0.w + -0.5;
    r1.x = r0.w * 5.204082;
    { float tx_ = CB(0).x * 49.0 + 0.5; float ty_ = CB(0).y * 49.0 + 0.5;
      r2.x = tx_; r2.y = ty_; }
    { float tx_ = FLOOR(r2.x); float ty_ = FLOOR(r2.y);
      r2.x = tx_; r2.y = ty_; }
    r1.w = max(r2.x, 1.0);
    r2.x = r1.w * 5.204082;
    r2.z = r2.y * 5.204082;
    r2.w = LT(r2.z, r0.x);
    if (r2.w != 0.0) {
    r1.y = v1.y * 60.0 + -28.700001;
    { float tx_ = LT(0.0, r1.x); float ty_ = LT(0.0, r1.y);
      r3.x = tx_; r3.y = ty_; }
    { float tz_ = LT(r1.x, 0.0); float tw_ = LT(r1.y, 0.0);
      r3.z = tz_; r3.w = tw_; }
    { float tx_ = (-((-r3.x) + r3.z)); float ty_ = (-((-r3.y) + r3.w));
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = r3.x; float ty_ = r3.y;
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = r1.x * r3.x + -0.55; float ty_ = r1.y * r3.y + -7.2;
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = max(r3.x, 0.0); float ty_ = max(r3.y, 0.0);
      r3.x = tx_; r3.y = ty_; }
    r1.y = r3.x * r3.x + r3.y * r3.y;
    r1.y = sqrt(r1.y);
    r1.y = r1.y + -0.8;
    r1.y = SAT(r1.y * 0.666667);
    r3.x = r0.w * 5.204082 + -1.0;
    r3.y = v1.y * 60.0 + -30.200001;
    { float tz_ = LT(0.0, r3.x); float tw_ = LT(0.0, r3.y);
      r3.z = tz_; r3.w = tw_; }
    { float tx_ = LT(r3.x, 0.0); float ty_ = LT(r3.y, 0.0);
      r4.x = tx_; r4.y = ty_; }
    { float tz_ = (-((-r3.z) + r4.x)); float tw_ = (-((-r3.w) + r4.y));
      r3.z = tz_; r3.w = tw_; }
    { float tz_ = r3.z; float tw_ = r3.w;
      r3.z = tz_; r3.w = tw_; }
    { float tx_ = r3.x * r3.z + -0.05; float ty_ = r3.y * r3.w + -6.7;
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = max(r3.x, 0.0); float ty_ = max(r3.y, 0.0);
      r3.x = tx_; r3.y = ty_; }
    r2.w = r3.x * r3.x + r3.y * r3.y;
    r2.w = sqrt(r2.w);
    r2.w = r2.w + -0.8;
    r2.w = SAT(r2.w * 0.5);
    r3.x = LT(r0.x, r2.x);
    r1.y = (-r1.y) + 1.0;
    r3.y = r1.y * 0.6;
    r3.x = MOVC(r3.x, r1.y, r3.y);
    { float tx_ = 1.0; float ty_ = 0.082353; float tz_ = 0.298039;
      r4.x = tx_; r4.y = ty_; r4.z = tz_; }
    } else {
    r5.x = (-r2.y) * 2.602041 + r0.x;
    r6.x = r2.y * 2.602041 + -2.0;
    { float ty_ = v1.y * 60.0 + -22.0; float tw_ = v1.y * 60.0 + -33.0;
      r5.y = ty_; r5.w = tw_; }
    { float tz_ = LT(0.0, r5.x); float tw_ = LT(0.0, r5.y);
      r3.z = tz_; r3.w = tw_; }
    { float tz_ = LT(r5.x, 0.0); float tw_ = LT(r5.y, 0.0);
      r6.z = tz_; r6.w = tw_; }
    { float tz_ = (-((-r3.z) + r6.z)); float tw_ = (-((-r3.w) + r6.w));
      r3.z = tz_; r3.w = tw_; }
    { float tz_ = r3.z; float tw_ = r3.w;
      r3.z = tz_; r3.w = tw_; }
    r6.y = 0.55;
    { float tz_ = r5.x * r3.z + (-r6.x); float tw_ = r5.y * r3.w + (-r6.y);
      r3.z = tz_; r3.w = tw_; }
    { float tz_ = max(r3.z, 0.0); float tw_ = max(r3.w, 0.0);
      r3.z = tz_; r3.w = tw_; }
    r1.y = r3.z * r3.z + r3.w * r3.w;
    r1.y = sqrt(r1.y);
    r1.y = SAT(r1.y + -1.0);
    r1.y = (-r1.y) + 1.0;
    { float tz_ = r1.y * 1.0; float tw_ = r1.y * 0.3;
      r3.z = tz_; r3.w = tw_; }
    r1.z = v1.y * 60.0 + -31.5;
    { float tx_ = LT(0.0, r1.x); float ty_ = LT(0.0, r1.z);
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = LT(r1.x, 0.0); float ty_ = LT(r1.z, 0.0);
      r6.x = tx_; r6.y = ty_; }
    { float tx_ = (-((-r5.x) + r6.x)); float ty_ = (-((-r5.y) + r6.y));
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = r5.x; float ty_ = r5.y;
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = r1.x * r5.x + -0.55; float tz_ = r1.z * r5.y + -4.5;
      r1.x = tx_; r1.z = tz_; }
    { float tx_ = max(r1.x, 0.0); float tz_ = max(r1.z, 0.0);
      r1.x = tx_; r1.z = tz_; }
    r1.x = r1.x * r1.x + r1.z * r1.z;
    r1.x = sqrt(r1.x);
    r1.x = r1.x + -0.8;
    r1.x = SAT(r1.x * 0.666667);
    r5.z = r0.w * 5.204082 + -1.0;
    { float tx_ = LT(0.0, r5.z); float ty_ = LT(0.0, r5.w);
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = LT(r5.z, 0.0); float ty_ = LT(r5.w, 0.0);
      r6.x = tx_; r6.y = ty_; }
    { float tx_ = (-((-r5.x) + r6.x)); float ty_ = (-((-r5.y) + r6.y));
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = r5.x; float ty_ = r5.y;
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = r5.z * r5.x + -0.05; float ty_ = r5.w * r5.y + -3.5;
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = max(r5.x, 0.0); float ty_ = max(r5.y, 0.0);
      r5.x = tx_; r5.y = ty_; }
    r0.w = r5.x * r5.x + r5.y * r5.y;
    r0.w = sqrt(r0.w);
    r0.w = r0.w + -0.8;
    r2.w = SAT(r0.w * 0.5);
    r0.w = (-r1.w) * 5.204082 + r0.x;
    r5.x = r0.w + 2.6;
    r5.y = v1.y * 60.0 + -22.0;
    { float tz_ = LT(0.0, r5.x); float tw_ = LT(0.0, r5.y);
      r5.z = tz_; r5.w = tw_; }
    { float tx_ = LT(r5.x, 0.0); float ty_ = LT(r5.y, 0.0);
      r6.x = tx_; r6.y = ty_; }
    { float tz_ = (-((-r5.z) + r6.x)); float tw_ = (-((-r5.w) + r6.y));
      r5.z = tz_; r5.w = tw_; }
    { float tz_ = r5.z; float tw_ = r5.w;
      r5.z = tz_; r5.w = tw_; }
    { float tx_ = r5.x * r5.z + -0.55; float ty_ = r5.y * r5.w + -0.55;
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = max(r5.x, 0.0); float ty_ = max(r5.y, 0.0);
      r5.x = tx_; r5.y = ty_; }
    r1.z = r5.x * r5.x + r5.y * r5.y;
    r1.z = sqrt(r1.z);
    r1.z = SAT(r1.z + -1.0);
    r1.x = (-r1.x) * r1.z + 1.0;
    r1.z = LT(r0.x, r2.x);
    r0.w = SAT(r0.w * 0.041667 + 1.0);
    { float tx_ = r0.w * 0.0 + 1.0; float ty_ = r0.w * 0.15 + 0.8;
      r2.x = tx_; r2.y = ty_; }
    { float tx_ = (-r1.y) * 1.0 + r2.x; float ty_ = (-r1.y) * 0.3 + r2.y;
      r2.x = tx_; r2.y = ty_; }
    { float tx_ = r1.x * r2.x + r3.z; float ty_ = r1.x * r2.y + r3.w;
      r2.x = tx_; r2.y = ty_; }
    { float tx_ = (-r1.y) * 1.0 + 1.0; float ty_ = (-r1.y) * 0.3 + 0.3;
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = r1.x * r5.x + r3.z; float ty_ = r1.x * r5.y + r3.w;
      r1.x = tx_; r1.y = ty_; }
    { float tx_ = MOVC(r1.z, r2.y, r1.y); float ty_ = MOVC(r1.z, r2.x, r1.x);
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = r3.y; float ty_ = r3.y; float tz_ = r3.y;
      r4.x = tx_; r4.y = ty_; r4.z = tz_; }
    }
    r0.w = (-r2.w) + 1.0;
    r0.w = r0.w * 0.3;
    r5.w = max(r0.w, r3.x);
    r0.w = r1.w * 5.204082 + r2.z;
    r0.y = (-r0.w) * 0.5 + r0.x;
    r0.x = r1.w * 5.204082 + (-r2.z);
    r1.x = r0.x * 0.5 + -6.0;
    { float tx_ = LT(0.0, r0.y); float tw_ = LT(0.0, r0.z);
      r0.x = tx_; r0.w = tw_; }
    { float tz_ = LT(r0.y, 0.0); float tw_ = LT(r0.z, 0.0);
      r1.z = tz_; r1.w = tw_; }
    { float tx_ = (-((-r0.x) + r1.z)); float tw_ = (-((-r0.w) + r1.w));
      r0.x = tx_; r0.w = tw_; }
    { float tx_ = r0.x; float tw_ = r0.w;
      r0.x = tx_; r0.w = tw_; }
    r1.y = 4.0;
    { float tx_ = r0.y * r0.x + (-r1.x); float ty_ = r0.z * r0.w + (-r1.y);
      r0.x = tx_; r0.y = ty_; }
    { float tx_ = max(r0.x, 0.0); float ty_ = max(r0.y, 0.0);
      r0.x = tx_; r0.y = ty_; }
    r0.x = r0.x * r0.x + r0.y * r0.y;
    r0.x = sqrt(r0.x);
    r0.x = r0.x + -1.0;
    r0.x = SAT(r0.x * 0.1);
    r0.x = (-r0.x) + 1.0;
    { float tx_ = r0.x * 1.0; float ty_ = r0.x * 0.082353; float tz_ = r0.x * 0.298039;
      r0.x = tx_; r0.y = ty_; r0.z = tz_; }
    r0.w = r5.w * 0.3 + 0.7;
    { float tx_ = r0.w * r0.x; float ty_ = r0.w * r0.y; float tz_ = r0.w * r0.z;
      r0.x = tx_; r0.y = ty_; r0.z = tz_; }
    { float tx_ = r4.x * r3.x + r0.x; float ty_ = r4.y * r3.x + r0.y; float tz_ = r4.z * r3.x + r0.z;
      r5.x = tx_; r5.y = ty_; r5.z = tz_; }
    { float tx_ = r5.x * v1.z; float ty_ = r5.y * v1.z; float tz_ = r5.z * v1.z; float tw_ = r5.w * v1.z;
      o0.x = tx_; o0.y = ty_; o0.z = tz_; o0.w = tw_; }
        return o0;
    }
    { float tx_ = v1.x * 300.0 + -22.200001; float tz_ = v1.y * 60.0 + -28.700001;
      r0.x = tx_; r0.z = tz_; }
    r0.w = r0.x * 0.192157;
    r0.w = FLOOR(r0.w);
    r0.w = max(r0.w, 0.0);
    r0.w = min(r0.w, 48.0);
    r0.w = r0.x * 0.192157 + (-r0.w);
    r0.w = r0.w + -0.5;
    r1.x = r0.w * 5.204082;
    { float tx_ = CB(0).x * 49.0 + 0.5; float ty_ = CB(0).y * 49.0 + 0.5;
      r2.x = tx_; r2.y = ty_; }
    { float tx_ = FLOOR(r2.x); float ty_ = FLOOR(r2.y);
      r2.x = tx_; r2.y = ty_; }
    r1.w = max(r2.x, 1.0);
    r2.x = r1.w * 5.204082;
    r2.z = r2.y * 5.204082;
    r2.w = LT(r2.z, r0.x);
    if (r2.w != 0.0) {
    r1.y = v1.y * 60.0 + -28.700001;
    { float tx_ = LT(0.0, r1.x); float ty_ = LT(0.0, r1.y);
      r3.x = tx_; r3.y = ty_; }
    { float tz_ = LT(r1.x, 0.0); float tw_ = LT(r1.y, 0.0);
      r3.z = tz_; r3.w = tw_; }
    { float tx_ = (-((-r3.x) + r3.z)); float ty_ = (-((-r3.y) + r3.w));
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = r3.x; float ty_ = r3.y;
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = r1.x * r3.x + -0.55; float ty_ = r1.y * r3.y + -7.2;
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = max(r3.x, 0.0); float ty_ = max(r3.y, 0.0);
      r3.x = tx_; r3.y = ty_; }
    r1.y = r3.x * r3.x + r3.y * r3.y;
    r1.y = sqrt(r1.y);
    r1.y = r1.y + -0.8;
    r1.y = SAT(r1.y * 0.666667);
    r3.x = r0.w * 5.204082 + -1.0;
    r3.y = v1.y * 60.0 + -30.200001;
    { float tz_ = LT(0.0, r3.x); float tw_ = LT(0.0, r3.y);
      r3.z = tz_; r3.w = tw_; }
    { float tx_ = LT(r3.x, 0.0); float ty_ = LT(r3.y, 0.0);
      r4.x = tx_; r4.y = ty_; }
    { float tz_ = (-((-r3.z) + r4.x)); float tw_ = (-((-r3.w) + r4.y));
      r3.z = tz_; r3.w = tw_; }
    { float tz_ = r3.z; float tw_ = r3.w;
      r3.z = tz_; r3.w = tw_; }
    { float tx_ = r3.x * r3.z + -0.05; float ty_ = r3.y * r3.w + -6.7;
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = max(r3.x, 0.0); float ty_ = max(r3.y, 0.0);
      r3.x = tx_; r3.y = ty_; }
    r2.w = r3.x * r3.x + r3.y * r3.y;
    r2.w = sqrt(r2.w);
    r2.w = r2.w + -0.8;
    r2.w = SAT(r2.w * 0.5);
    r3.x = LT(r0.x, r2.x);
    r1.y = (-r1.y) + 1.0;
    r3.y = r1.y * 0.6;
    r3.x = MOVC(r3.x, r1.y, r3.y);
    { float tx_ = 0.996078; float ty_ = 0.341176; float tz_ = 0.137255;
      r4.x = tx_; r4.y = ty_; r4.z = tz_; }
    } else {
    r5.x = (-r2.y) * 2.602041 + r0.x;
    r6.x = r2.y * 2.602041 + -2.0;
    { float ty_ = v1.y * 60.0 + -22.0; float tw_ = v1.y * 60.0 + -33.0;
      r5.y = ty_; r5.w = tw_; }
    { float tz_ = LT(0.0, r5.x); float tw_ = LT(0.0, r5.y);
      r3.z = tz_; r3.w = tw_; }
    { float tz_ = LT(r5.x, 0.0); float tw_ = LT(r5.y, 0.0);
      r6.z = tz_; r6.w = tw_; }
    { float tz_ = (-((-r3.z) + r6.z)); float tw_ = (-((-r3.w) + r6.w));
      r3.z = tz_; r3.w = tw_; }
    { float tz_ = r3.z; float tw_ = r3.w;
      r3.z = tz_; r3.w = tw_; }
    r6.y = 0.55;
    { float tz_ = r5.x * r3.z + (-r6.x); float tw_ = r5.y * r3.w + (-r6.y);
      r3.z = tz_; r3.w = tw_; }
    { float tz_ = max(r3.z, 0.0); float tw_ = max(r3.w, 0.0);
      r3.z = tz_; r3.w = tw_; }
    r1.y = r3.z * r3.z + r3.w * r3.w;
    r1.y = sqrt(r1.y);
    r1.y = SAT(r1.y + -1.0);
    r1.y = (-r1.y) + 1.0;
    { float tz_ = r1.y * 1.0; float tw_ = r1.y * 0.3;
      r3.z = tz_; r3.w = tw_; }
    r1.z = v1.y * 60.0 + -31.5;
    { float tx_ = LT(0.0, r1.x); float ty_ = LT(0.0, r1.z);
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = LT(r1.x, 0.0); float ty_ = LT(r1.z, 0.0);
      r6.x = tx_; r6.y = ty_; }
    { float tx_ = (-((-r5.x) + r6.x)); float ty_ = (-((-r5.y) + r6.y));
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = r5.x; float ty_ = r5.y;
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = r1.x * r5.x + -0.55; float tz_ = r1.z * r5.y + -4.5;
      r1.x = tx_; r1.z = tz_; }
    { float tx_ = max(r1.x, 0.0); float tz_ = max(r1.z, 0.0);
      r1.x = tx_; r1.z = tz_; }
    r1.x = r1.x * r1.x + r1.z * r1.z;
    r1.x = sqrt(r1.x);
    r1.x = r1.x + -0.8;
    r1.x = SAT(r1.x * 0.666667);
    r5.z = r0.w * 5.204082 + -1.0;
    { float tx_ = LT(0.0, r5.z); float ty_ = LT(0.0, r5.w);
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = LT(r5.z, 0.0); float ty_ = LT(r5.w, 0.0);
      r6.x = tx_; r6.y = ty_; }
    { float tx_ = (-((-r5.x) + r6.x)); float ty_ = (-((-r5.y) + r6.y));
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = r5.x; float ty_ = r5.y;
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = r5.z * r5.x + -0.05; float ty_ = r5.w * r5.y + -3.5;
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = max(r5.x, 0.0); float ty_ = max(r5.y, 0.0);
      r5.x = tx_; r5.y = ty_; }
    r0.w = r5.x * r5.x + r5.y * r5.y;
    r0.w = sqrt(r0.w);
    r0.w = r0.w + -0.8;
    r2.w = SAT(r0.w * 0.5);
    r0.w = (-r1.w) * 5.204082 + r0.x;
    r5.x = r0.w + 2.6;
    r5.y = v1.y * 60.0 + -22.0;
    { float tz_ = LT(0.0, r5.x); float tw_ = LT(0.0, r5.y);
      r5.z = tz_; r5.w = tw_; }
    { float tx_ = LT(r5.x, 0.0); float ty_ = LT(r5.y, 0.0);
      r6.x = tx_; r6.y = ty_; }
    { float tz_ = (-((-r5.z) + r6.x)); float tw_ = (-((-r5.w) + r6.y));
      r5.z = tz_; r5.w = tw_; }
    { float tz_ = r5.z; float tw_ = r5.w;
      r5.z = tz_; r5.w = tw_; }
    { float tx_ = r5.x * r5.z + -0.55; float ty_ = r5.y * r5.w + -0.55;
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = max(r5.x, 0.0); float ty_ = max(r5.y, 0.0);
      r5.x = tx_; r5.y = ty_; }
    r1.z = r5.x * r5.x + r5.y * r5.y;
    r1.z = sqrt(r1.z);
    r1.z = SAT(r1.z + -1.0);
    r1.x = (-r1.x) * r1.z + 1.0;
    r1.z = LT(r0.x, r2.x);
    r0.w = SAT(r0.w * 0.041667 + 1.0);
    { float tx_ = r0.w * 0.0 + 1.0; float ty_ = r0.w * 0.15 + 0.8;
      r2.x = tx_; r2.y = ty_; }
    { float tx_ = (-r1.y) * 1.0 + r2.x; float ty_ = (-r1.y) * 0.3 + r2.y;
      r2.x = tx_; r2.y = ty_; }
    { float tx_ = r1.x * r2.x + r3.z; float ty_ = r1.x * r2.y + r3.w;
      r2.x = tx_; r2.y = ty_; }
    { float tx_ = (-r1.y) * 1.0 + 1.0; float ty_ = (-r1.y) * 0.3 + 0.3;
      r5.x = tx_; r5.y = ty_; }
    { float tx_ = r1.x * r5.x + r3.z; float ty_ = r1.x * r5.y + r3.w;
      r1.x = tx_; r1.y = ty_; }
    { float tx_ = MOVC(r1.z, r2.y, r1.y); float ty_ = MOVC(r1.z, r2.x, r1.x);
      r3.x = tx_; r3.y = ty_; }
    { float tx_ = r3.y; float ty_ = r3.y; float tz_ = r3.y;
      r4.x = tx_; r4.y = ty_; r4.z = tz_; }
    }
    r0.w = (-r2.w) + 1.0;
    r0.w = r0.w * 0.3;
    r5.w = max(r0.w, r3.x);
    r0.w = r1.w * 5.204082 + r2.z;
    r0.y = (-r0.w) * 0.5 + r0.x;
    r0.x = r1.w * 5.204082 + (-r2.z);
    r1.x = r0.x * 0.5 + -6.0;
    { float tx_ = LT(0.0, r0.y); float tw_ = LT(0.0, r0.z);
      r0.x = tx_; r0.w = tw_; }
    { float tz_ = LT(r0.y, 0.0); float tw_ = LT(r0.z, 0.0);
      r1.z = tz_; r1.w = tw_; }
    { float tx_ = (-((-r0.x) + r1.z)); float tw_ = (-((-r0.w) + r1.w));
      r0.x = tx_; r0.w = tw_; }
    { float tx_ = r0.x; float tw_ = r0.w;
      r0.x = tx_; r0.w = tw_; }
    r1.y = 4.0;
    { float tx_ = r0.y * r0.x + (-r1.x); float ty_ = r0.z * r0.w + (-r1.y);
      r0.x = tx_; r0.y = ty_; }
    { float tx_ = max(r0.x, 0.0); float ty_ = max(r0.y, 0.0);
      r0.x = tx_; r0.y = ty_; }
    r0.x = r0.x * r0.x + r0.y * r0.y;
    r0.x = sqrt(r0.x);
    r0.x = r0.x + -1.0;
    r0.x = SAT(r0.x * 0.1);
    r0.x = (-r0.x) + 1.0;
    { float tx_ = r0.x * 0.996078; float ty_ = r0.x * 0.341176; float tz_ = r0.x * 0.137255;
      r0.x = tx_; r0.y = ty_; r0.z = tz_; }
    r0.w = r5.w * 0.3 + 0.7;
    { float tx_ = r0.w * r0.x; float ty_ = r0.w * r0.y; float tz_ = r0.w * r0.z;
      r0.x = tx_; r0.y = ty_; r0.z = tz_; }
    { float tx_ = r4.x * r3.x + r0.x; float ty_ = r4.y * r3.x + r0.y; float tz_ = r4.z * r3.x + r0.z;
      r5.x = tx_; r5.y = ty_; r5.z = tz_; }
    { float tx_ = r5.x * v1.z; float ty_ = r5.y * v1.z; float tz_ = r5.z * v1.z; float tw_ = r5.w * v1.z;
      o0.x = tx_; o0.y = ty_; o0.z = tz_; o0.w = tw_; }
    return o0;
}
