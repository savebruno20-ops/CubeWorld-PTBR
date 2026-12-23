import hashlib,lzma,re,sys,zipfile
from pathlib import Path
sha=lambda b:hashlib.sha256(b).hexdigest()
z=zipfile.ZipFile(sys.argv[1])
b=z.read('CubeWorld-PTBR-1.1.2.exe')
if sha(b)!='fe83bf87b3d1538a5e8ed74fcc89c013a26f2643352078af7b612fc94809434f':raise ValueError('Expected original 1.1.2')
d=lzma.LZMADecompressor(format=lzma.FORMAT_RAW,filters=[dict(id=lzma.FILTER_LZMA1,dict_size=8388608)]).decompress(b[b.index(b'NullsoftInst')+25:])
def read(i):return d[i+4:i+4+int.from_bytes(d[i:i+4],'little')]
if read(66329)!=Path('install.ps1').read_bytes():raise ValueError('Script mismatch')
lines=read(66329).decode('utf-8-sig').splitlines()
names,hashes=[re.findall("'([^']+)'",s) for s in lines[7:9]]
out=Path('dist')
for i,n,h in zip([296668,482382,591866,602788,521206,72408],names,hashes,strict=True):
 p=out/'payload'/n
 data=read(i)
 if sha(data)!=h:raise ValueError(n)
 p.parent.mkdir(parents=True,exist_ok=True)
 p.write_bytes(data)
 print(h,n)
for n in ['Creditos.txt','Previa.png']:(out/n).write_bytes(z.read(n))
