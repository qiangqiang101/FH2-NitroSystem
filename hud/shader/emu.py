import re, struct, math, sys
from asm2hlsl import translate
def asfloat(u): return struct.unpack('<f', struct.pack('<I', int(u) & 0xffffffff))[0]
def asuint(f): return struct.unpack('<I', struct.pack('<f', f))[0]
F = lambda x: struct.unpack('<f', struct.pack('<f', x))[0]
ENV = dict(SAT=lambda x: min(1.0, max(0.0, x)), LT=lambda a, b: 1.0 if a < b else 0.0,
           GE=lambda a, b: 1.0 if a >= b else 0.0, AND=lambda a, b: b if a != 0 else 0.0,
           MOVC=lambda c, a, b: a if c != 0 else b, FLOOR=math.floor, HEX=asfloat, abs=abs, sqrt=math.sqrt,
           sin=math.sin, cos=math.cos, max=max, min=min)
class V:
    def __init__(s, x=0.0, y=0.0, z=0.0, w=0.0): s.x, s.y, s.z, s.w = x, y, z, w
def compile_py(asm):
    code = '\n'.join(translate(open(asm).read().splitlines()))
    code = code.replace('{ float t_ =', 't_ =').replace('{ float4 s_', 's_').replace('}', '').replace('{ ', '')
    code = re.sub(r'float (t[xyzw]_) =', r'\1 =', code).replace(';', '\n')
    return '\n'.join(l.strip() for l in code.split('\n') if l.strip())
def run(code, uv, cb):
    env = dict(ENV)
    for r in ('r0', 'r1', 'r2', 'r3', 'r4', 'r5', 'o0'): env[r] = V()
    env['v1'] = V(uv[0], uv[1], 1.0)
    env['CB'] = lambda n: V(*cb[n])
    exec(code, env)
    o = env['o0']; return (o.x, o.y, o.z, o.w)
if __name__ == '__main__':
    code = compile_py(sys.argv[1])
    cb = [(0.18, 0.70, 1.0, 1.0), (float(sys.argv[2]), 0.0, float(sys.argv[3]), 0.0)]
    N = 24
    for j in range(N):
        row = ''
        for i in range(N):
            o = run(code, ((i + 0.5) / N, (j + 0.5) / N), cb)
            a = o[3]
            row += ' ' if a < 0.05 else ('.' if a < 0.3 else ('o' if o[0] < 0.6 else '#'))
        print(row)
