# Translates a ps_5_0 disassembly (the subset these UI shaders use) into HLSL statements, instruction by instruction,
# on float4 registers r0..r9. cb0[i] -> CB(i) (a macro the caller defines), v1 -> v1, o0 -> o0.
import re, sys

COMP = 'xyzw'

def split_operands(s):
    out, depth, cur = [], 0, ''
    for ch in s:
        if ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
        if ch == ',' and depth == 0:
            out.append(cur.strip()); cur = ''
        else:
            cur += ch
    if cur.strip():
        out.append(cur.strip())
    return out

def lit_values(body):
    vals = []
    for t in body.split(','):
        t = t.strip()
        if t.startswith('0x'):
            vals.append('HEX(%s)' % t)
        else:
            v = float(t)
            vals.append(repr(v) if v != int(v) or abs(v) > 1e6 else '%.1f' % v)
    return vals

def operand_comp(op, k):
    """Expression for component k (0..3) of a source operand, as float."""
    op = op.strip()
    neg = False
    if op.startswith('-'):
        neg = True; op = op[1:].strip()
    ab = False
    if op.startswith('|') and op.endswith('|'):
        ab = True; op = op[1:-1]
    m = re.match(r'l\((.*)\)$', op)
    if m:
        vals = lit_values(m.group(1))
        e = vals[k] if len(vals) > 1 else vals[0]
    else:
        m = re.match(r'(cb0\[(\d+)\]|r\d+|v\d+)(?:\.([xyzw]+))?$', op)
        if not m:
            raise ValueError(op)
        base = 'CB(%s)' % m.group(2) if m.group(2) else m.group(1)
        sw = m.group(3) or 'xyzw'
        c = sw[k] if len(sw) > 1 else sw[0]
        e = '%s.%s' % (base, c)
    if ab:
        e = 'abs(%s)' % e
    if neg:
        e = '(-%s)' % e
    return e

def dest(op):
    m = re.match(r'(r\d+|o0)\.([xyzw]+)$', op.strip())
    return m.group(1), m.group(2)

def translate(lines):
    out = []
    for line in lines:
        line = line.strip().strip('\x00')
        if not line or line == 'ret' or not line[0].isalpha():
            continue
        m = re.match(r'(\w+)(?:\(texture2d\)\([^)]*\))?(?:\s+(.*))?$', line)
        opc, rest = m.group(1), m.group(2)
        sat = opc.endswith('_sat')
        if sat:
            opc = opc[:-4]
        if opc == 'if_nz':
            out.append('if (%s != 0.0) {' % operand_comp(rest, 0)); continue
        if opc == 'else':
            out.append('} else {'); continue
        if opc == 'endif':
            out.append('}'); continue
        ops = split_operands(rest)
        S = lambda e: 'SAT(%s)' % e if sat else e
        if opc == 'sincos':
            sd, cd, src = ops
            out.append('{ float t_ = %s;' % operand_comp(src, 0))
            if sd != 'null':
                r, mk = dest(sd); out.append('  %s.%s = sin(t_);' % (r, mk[0]))
            if cd != 'null':
                r, mk = dest(cd); out.append('  %s.%s = cos(t_);' % (r, mk[0]))
            out.append('}')
            continue
        if opc == 'sample_indexable':
            d, uv, tex, smp = ops
            r, mk = dest(d)
            out.append('{ float4 s_ = t0.Sample(s0, float2(%s, %s));' % (operand_comp(uv, 0), operand_comp(uv, 1)))
            for i, c in enumerate(mk):
                out.append('  %s.%s = s_.%s;' % (r, c, c))
            out.append('}')
            continue
        d = ops[0]
        r, mk = dest(d)
        tmp = []
        for c in mk:
            k = COMP.index(c)
            a = [operand_comp(o, k) for o in ops[1:]]
            if opc == 'mad': e = '%s * %s + %s' % tuple(a)
            elif opc == 'mul': e = '%s * %s' % tuple(a)
            elif opc == 'add': e = '%s + %s' % tuple(a)
            elif opc == 'div': e = '%s / %s' % tuple(a)
            elif opc == 'max': e = 'max(%s, %s)' % tuple(a)
            elif opc == 'min': e = 'min(%s, %s)' % tuple(a)
            elif opc == 'mov': e = a[0]
            elif opc == 'sqrt': e = 'sqrt(%s)' % a[0]
            # Integer ops only ever turn comparison masks into a sign here: lt/ge give 1.0 for the mask (int -1), so
            # iadd(-m1, m2), int (m1 ? 1 : 0) + (m2 ? -1 : 0), is -(a + b) on those floats, and itof is a copy.
            elif opc == 'iadd': e = '(-(%s + %s))' % tuple(a)
            elif opc == 'itof': e = a[0]
            elif opc == 'round_ni': e = 'FLOOR(%s)' % a[0]
            elif opc == 'lt': e = 'LT(%s, %s)' % tuple(a)
            elif opc == 'ge': e = 'GE(%s, %s)' % tuple(a)
            elif opc == 'and': e = 'AND(%s, %s)' % tuple(a)
            elif opc == 'movc': e = 'MOVC(%s, %s, %s)' % tuple(a)
            elif opc == 'dp2':
                e = '%s * %s + %s * %s' % (operand_comp(ops[1], 0), operand_comp(ops[2], 0), operand_comp(ops[1], 1), operand_comp(ops[2], 1))
            else:
                raise ValueError(opc)
            tmp.append((c, S(e)))
        # all sources read before any component is written
        if len(tmp) == 1:
            out.append('%s.%s = %s;' % (r, tmp[0][0], tmp[0][1]))
        else:
            out.append('{ ' + ' '.join('float t%s_ = %s;' % (c, e) for c, e in tmp))
            out.append('  ' + ' '.join('%s.%s = t%s_;' % (r, c, c) for c, e in tmp) + ' }')
    return out

if __name__ == '__main__':
    print('\n'.join(translate(open(sys.argv[1]).read().splitlines())))
