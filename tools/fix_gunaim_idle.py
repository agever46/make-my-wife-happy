#!/usr/bin/env python3
"""Fix character GLBs (2026-12-20 playtest):
- GunAim: left arm chain frozen in a natural down pose (averaged from Walking)
  so the pistol is held ONE-handed, left arm at the side instead of reaching
  for a two-handed grip.
- Add a static "Idle" clip (constant pose: neutral Walking frame for legs,
  averaged arms/hips) so standing characters do not walk/run in place.
Usage: fix_gunaim_idle.py Char_Husband.glb [more.glb ...]
"""
import struct, json, sys, math

def load(path):
    d = open(path, 'rb').read()
    ln = struct.unpack('<I', d[12:16])[0]
    g = json.loads(d[20:20+ln])
    off = 20 + ln
    bln = struct.unpack('<I', d[off:off+4])[0]
    buf = bytearray(d[off+8:off+8+bln])
    return g, buf

def save(path, g, buf):
    js = json.dumps(g, separators=(',', ':')).encode()
    js += b' ' * ((4 - len(js) % 4) % 4)
    bb = bytes(buf)
    bb += b'\x00' * ((4 - len(bb) % 4) % 4)
    out = struct.pack('<III', 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(bb))
    out += struct.pack('<II', len(js), 0x4E4F534A) + js
    out += struct.pack('<II', len(bb), 0x004E4942) + bb
    open(path, 'wb').write(out)

def acc_data(g, buf, ai):
    a = g['accessors'][ai]; bv = g['bufferViews'][a['bufferView']]
    comp = {5126: 'f', 5123: 'H', 5125: 'I'}[a['componentType']]
    sz = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
    start = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    stride = bv.get('byteStride', struct.calcsize(comp) * sz)
    return [struct.unpack_from('<' + comp * sz, buf, start + i * stride)
            for i in range(a['count'])]

def write_acc(g, buf, ai, values):
    a = g['accessors'][ai]; bv = g['bufferViews'][a['bufferView']]
    comp = {5126: 'f'}[a['componentType']]
    sz = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
    start = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    stride = bv.get('byteStride', struct.calcsize(comp) * sz)
    for i, v in enumerate(values):
        struct.pack_into('<' + comp * sz, buf, start + i * stride, *v)

def sampler_of(g, anim, node_name, path):
    for c in anim['channels']:
        if g['nodes'][c['target']['node']].get('name') == node_name and c['target']['path'] == path:
            return anim['samplers'][c['sampler']]
    return None

def avg_quat(vals):
    ref = vals[0]; acc = [0.0] * 4
    for v in vals:
        s = 1.0 if sum(a * b for a, b in zip(v, ref)) >= 0 else -1.0
        for i in range(4):
            acc[i] += s * v[i]
    n = math.sqrt(sum(x * x for x in acc))
    return tuple(x / n for x in acc)

def avg_vec(vals):
    return tuple(sum(v[i] for v in vals) / len(vals) for i in range(len(vals[0])))

LEFT_CHAIN = ('LeftShoulder', 'LeftArm', 'LeftForeArm', 'LeftHand')
ARM_CHAIN = LEFT_CHAIN + ('RightShoulder', 'RightArm', 'RightForeArm', 'RightHand')

def is_left(node_name):
    base = node_name.split(':')[-1]
    return base.startswith('LeftHand') or base in LEFT_CHAIN

def is_arm(node_name):
    base = node_name.split(':')[-1]
    return base.startswith(('LeftHand', 'RightHand')) or base in ARM_CHAIN

def add_accessor(g, buf, values, typ):
    """Append float data to the binary buffer; return accessor index."""
    while len(buf) % 4:
        buf.append(0)
    offset = len(buf)
    flat = [x for v in values for x in (v if isinstance(v, tuple) else (v,))]
    buf.extend(struct.pack('<%df' % len(flat), *flat))
    g['bufferViews'].append({'buffer': 0, 'byteOffset': offset,
                             'byteLength': len(flat) * 4})
    sz = {'SCALAR': 1, 'VEC3': 3, 'VEC4': 4}[typ]
    mins = [min(v[i] for v in values) if sz > 1 else min(values) for i in range(sz)]
    maxs = [max(v[i] for v in values) if sz > 1 else max(values) for i in range(sz)]
    g['accessors'].append({'bufferView': len(g['bufferViews']) - 1,
                           'componentType': 5126, 'count': len(values),
                           'type': typ, 'min': mins, 'max': maxs})
    g['buffers'][0]['byteLength'] = len(buf)
    return len(g['accessors']) - 1

def process(path):
    g, buf = load(path)
    anims = {a['name']: a for a in g.get('animations', [])}
    if 'Walking' not in anims:
        print(path, 'no Walking, skipped'); return
    walking = anims['Walking']
    # neutral Walking frame: both thighs closest to rest
    nodes = {n.get('name'): n for n in g['nodes']}
    times = acc_data(g, buf, sampler_of(g, walking, 'mixamorig:Hips', 'translation')['input'])
    leg_vals = []
    for bone in ('mixamorig:LeftUpLeg', 'mixamorig:RightUpLeg'):
        s = sampler_of(g, walking, bone, 'rotation')
        leg_vals.append((acc_data(g, buf, s['output']), nodes[bone].get('rotation', [0, 0, 0, 1])))
    best_i, best_score = 0, 1e9
    for i in range(len(times)):
        score = sum(2 * math.acos(min(1, abs(sum(a * b for a, b in zip(vals[i], rest)))))
                    for vals, rest in leg_vals)
        if score < best_score:
            best_i, best_score = i, score

    def walking_constant(node_name, path_):
        s = sampler_of(g, walking, node_name, path_)
        if s is None:
            return None
        vals = acc_data(g, buf, s['output'])
        base = node_name.split(':')[-1]
        if is_arm(node_name) or node_name.endswith(':Hips') or 'Leg' in base or 'Foot' in base or 'Toe' in base:
            return avg_quat(vals) if path_ == 'rotation' else avg_vec(vals)
        return vals[min(best_i, len(vals) - 1)]

    # 1) GunAim: freeze left arm down (one-hand hold)
    if 'GunAim' in anims:
        for c in anims['GunAim']['channels']:
            node_name = g['nodes'][c['target']['node']].get('name', '')
            if is_left(node_name) and c['target']['path'] in ('rotation', 'translation'):
                const = walking_constant(node_name, c['target']['path'])
                s = anims['GunAim']['samplers'][c['sampler']]
                count = g['accessors'][s['output']]['count']
                write_acc(g, buf, s['output'], [const] * count)

    # 2) Static Idle clip from Walking constants
    if 'Idle' not in anims:
        time_acc = add_accessor(g, buf, [(0.0,), (1.0,)], 'SCALAR')
        channels, samplers = [], []
        for c in walking['channels']:
            node_name = g['nodes'][c['target']['node']].get('name', '')
            path_ = c['target']['path']
            const = walking_constant(node_name, path_)
            if const is None:
                continue
            typ = 'VEC4' if path_ == 'rotation' else 'VEC3'
            out_acc = add_accessor(g, buf, [const, const], typ)
            samplers.append({'input': time_acc, 'output': out_acc,
                             'interpolation': 'LINEAR'})
            channels.append({'sampler': len(samplers) - 1,
                             'target': {'node': c['target']['node'], 'path': path_}})
        g['animations'].append({'name': 'Idle', 'channels': channels, 'samplers': samplers})
    save(path, g, buf)
    print(path, 'done, neutral frame', best_i)

for p in sys.argv[1:]:
    process(p)
