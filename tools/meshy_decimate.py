#!/usr/bin/env python3
"""Shrink a heavy Meshy export (hundreds of thousands of triangles, 4096 px textures) into a small game-ready GLB.

Steps: read the GLB -> weld -> quadric edge-collapse decimation WITH texture coordinates (pymeshlab) -> smooth normals ->
downscale textures (base colour 1024 jpg, metallic-roughness 512, normal map 1024) -> turn the model so its barrel points to +Z,
put the origin at the grip and scale it to a real size -> write a new GLB with the textures embedded.

Needs: pip install pymeshlab numpy pillow (and `apt-get install libopengl0` on a bare Linux box).
Usage: python3 tools/meshy_decimate.py IN.glb OUT.glb FACES LENGTH_M GRIP_X GRIP_Y [BARREL_AXIS]
  GRIP_X / GRIP_Y: the grip position in the ORIGINAL file's coordinates (read it off a side render), BARREL_AXIS: -x (default) or +x,
  the direction the barrel points in the original file. Used for assets/models/Weapon_*.glb (see docs/ASSETS.md).
"""
import json, struct, sys, io
import numpy as np
from PIL import Image
import pymeshlab, os, tempfile

def load(p):
    d=open(p,'rb').read()
    ln=struct.unpack('<I',d[8:12])[0]; off=12; js=None; b=None
    while off<ln:
        cl,ct=struct.unpack('<II',d[off:off+8]); c=d[off+8:off+8+cl]
        if ct==0x4E4F534A: js=json.loads(c)
        elif ct==0x004E4942: b=c
        off+=8+cl
    return js,b

def acc(js,b,i):
    a=js['accessors'][i]; bv=js['bufferViews'][a['bufferView']]
    ct={5126:np.float32,5125:np.uint32,5123:np.uint16}[a['componentType']]
    n={'SCALAR':1,'VEC2':2,'VEC3':3}[a['type']]
    off=bv.get('byteOffset',0)+a.get('byteOffset',0)
    return np.frombuffer(b,dtype=ct,count=a['count']*n,offset=off).reshape(-1,n)

def image(js,b,i):
    bv=js['bufferViews'][js['images'][i]['bufferView']]
    off=bv.get('byteOffset',0)
    return Image.open(io.BytesIO(b[off:off+bv['byteLength']]))

def run(src,dst_prefix,target):
    js,b=load(src)
    pr=js['meshes'][0]['primitives'][0]
    P=acc(js,b,pr['attributes']['POSITION']).astype(np.float64)
    UV=acc(js,b,pr['attributes']['TEXCOORD_0']).astype(np.float64)
    I=acc(js,b,pr['indices']).reshape(-1,3).astype(np.int64)
    # weld positions
    key=np.round(P*1e5).astype(np.int64)
    _,first,inv=np.unique(key,axis=0,return_index=True,return_inverse=True)
    Pw=P[first]; Fw=inv[I]
    wuv=UV[I].reshape(-1,2)
    ms=pymeshlab.MeshSet()
    import os
    Image.new('RGB',(4,4),(128,128,128)).save('dummy.png')
    open('tmp.mtl','w').write('newmtl m\nKd 1 1 1\nmap_Kd dummy.png\n')
    with open('tmp.obj','w') as f:
        f.write('mtllib tmp.mtl\nusemtl m\n')
        f.write(''.join('v %.6f %.6f %.6f\n'%tuple(p) for p in Pw))
        f.write(''.join('vt %.6f %.6f\n'%tuple(u) for u in wuv))
        n=Fw.shape[0]
        ids=np.arange(n*3).reshape(-1,3)+1
        f.write(''.join('f %d/%d %d/%d %d/%d\n'%(a+1,i0,b+1,i1,c+1,i2) for (a,b,c),(i0,i1,i2) in zip(Fw,ids)))
    ms.load_new_mesh('tmp.obj')
    print(src.split('/')[-1],'in faces',Fw.shape[0],'welded verts',Pw.shape[0])
    ms.apply_filter('meshing_decimation_quadric_edge_collapse_with_texture',targetfacenum=target,qualitythr=0.5,extratcoordw=1.0,preserveboundary=True,boundaryweight=1.0,optimalplacement=True,preservenormal=True)
    m=ms.current_mesh()
    V=m.vertex_matrix(); F=m.face_matrix(); W=m.wedge_tex_coord_matrix()
    print(' out faces',F.shape[0],'verts',V.shape[0])
    # per-position smooth normals
    fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])
    N=np.zeros_like(V)
    for k in range(3): np.add.at(N,F[:,k],fn)
    N/= (np.linalg.norm(N,axis=1,keepdims=True)+1e-12)
    # split vertices by (pos idx, uv)
    corner_pos=F.reshape(-1); corner_uv=np.round(W*1e6).astype(np.int64)
    kk=np.concatenate([corner_pos[:,None],corner_uv],axis=1)
    _,f2,inv2=np.unique(kk,axis=0,return_index=True,return_inverse=True)
    outP=V[corner_pos[f2]].astype(np.float32); outN=N[corner_pos[f2]].astype(np.float32); outUV=W[f2].astype(np.float32)
    outI=inv2.reshape(-1,3).astype(np.uint32)
    imgs=[image(js,b,i) for i in range(3)]
    np.savez(dst_prefix+'_mesh.npz',P=outP,N=outN,UV=outUV,I=outI)
    for i,im in enumerate(imgs): print(' img',i,im.size,im.mode)
    imgs[0].convert('RGB').resize((1024,1024),Image.LANCZOS).save(dst_prefix+'_base.jpg',quality=88)
    imgs[1].resize((512,512),Image.LANCZOS).save(dst_prefix+'_mr.png',optimize=True)
    imgs[2].resize((1024,1024),Image.LANCZOS).save(dst_prefix+'_normal.png',optimize=True)



def pad(b,c=b'\x00'):
    return b+c*((4-len(b)%4)%4)
def write(prefix,out,R=np.eye(3),scale=1.0,shift=(0,0,0)):
    z=np.load(prefix+'_mesh.npz')
    P=z['P'].astype(np.float64); N=z['N'].astype(np.float64)
    P=(P@R.T)*scale+np.array(shift); N=N@R.T
    P=P.astype(np.float32); N=N.astype(np.float32); UV=z['UV'].astype(np.float32); I=z['I']
    idx=I.reshape(-1).astype(np.uint16 if P.shape[0]<65536 else np.uint32)
    parts=[]; views=[]
    def add(data,target=None):
        off=sum(len(p) for p in parts)
        d=pad(data); parts.append(d)
        v={'buffer':0,'byteOffset':off,'byteLength':len(data)}
        if target: v['target']=target
        views.append(v); return len(views)-1
    vp=add(P.tobytes(),34962); vn=add(N.tobytes(),34962); vu=add(UV.tobytes(),34962); vi=add(idx.tobytes(),34963)
    imgs=[]
    for suffix,mime in (('_base.jpg','image/jpeg'),('_mr.png','image/png'),('_normal.png','image/png')):
        imgs.append((add(open(prefix+suffix,'rb').read()),mime))
    acc=[{'bufferView':vp,'componentType':5126,'count':len(P),'type':'VEC3','min':P.min(0).tolist(),'max':P.max(0).tolist()},
         {'bufferView':vn,'componentType':5126,'count':len(N),'type':'VEC3'},
         {'bufferView':vu,'componentType':5126,'count':len(UV),'type':'VEC2'},
         {'bufferView':vi,'componentType':5125 if idx.dtype==np.uint32 else 5123,'count':len(idx),'type':'SCALAR'}]
    js={'asset':{'version':'2.0','generator':'decimated from a Meshy export'},
        'scene':0,'scenes':[{'nodes':[0]}],'nodes':[{'mesh':0}],
        'meshes':[{'primitives':[{'attributes':{'POSITION':0,'NORMAL':1,'TEXCOORD_0':2},'indices':3,'material':0}]}],
        'materials':[{'pbrMetallicRoughness':{'baseColorTexture':{'index':0},'metallicRoughnessTexture':{'index':1},'metallicFactor':1.0,'roughnessFactor':1.0},'normalTexture':{'index':2},'doubleSided':True}],
        'textures':[{'source':i} for i in range(3)],
        'images':[{'bufferView':bv,'mimeType':m} for bv,m in imgs],
        'accessors':acc,'bufferViews':views,'buffers':[{'byteLength':sum(len(p) for p in parts)}]}
    j=pad(json.dumps(js).encode(),b' '); b=b''.join(parts)
    glb=struct.pack('<4sII',b'glTF',2,12+8+len(j)+8+len(b))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(b),b'BIN\x00')+b
    open(out,'wb').write(glb); return P


def main():
    src, dst, faces, length, gx, gy = sys.argv[1], sys.argv[2], int(sys.argv[3]), float(sys.argv[4]), float(sys.argv[5]), float(sys.argv[6])
    axis = sys.argv[7] if len(sys.argv) > 7 else "-x"
    src = os.path.abspath(src)
    os.chdir(tempfile.mkdtemp())
    run(src, "m", faces)
    z = np.load("m_mesh.npz")
    ext = z["P"][:, 0].max() - z["P"][:, 0].min()
    sc = length / ext
    # rotate about Y so that the barrel axis ends up on +Z
    R = np.array([[0, 0, 1], [0, 1, 0], [-1, 0, 0]], float) if axis == "-x" else np.array([[0, 0, -1], [0, 1, 0], [1, 0, 0]], float)
    shift = -(R @ np.array([gx, gy, 0.0])) * sc
    P = write("m", os.path.abspath(dst) if os.path.isabs(dst) else os.path.join(OLD_CWD, dst), R, sc, shift)
    print("scale %.4f" % sc, "min", P.min(0).round(3), "max", P.max(0).round(3))


OLD_CWD = os.getcwd()
if __name__ == "__main__":
    main()
