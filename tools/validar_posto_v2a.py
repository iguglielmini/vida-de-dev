#!/usr/bin/env python3
"""Validação isolada de Posto V2A. Exige a mobília V1, sem alterar seus arquivos."""
from pathlib import Path
from PIL import Image
from hashlib import sha256
import argparse,json

ROOT=Path(__file__).resolve().parent.parent
BASE=ROOT/"assets/art/personagem/paper/posto_v2a"
parser=argparse.ArgumentParser()
parser.add_argument("--v1-root", type=Path, default=ROOT/"assets/art/personagem/paper/posto_v1")
args=parser.parse_args()
V1=args.v1_root
M=json.loads((BASE/"manifesto.json").read_text(encoding="utf-8"))
seen=set()
figures=set()

def pixels(im):
    return list(im.get_flattened_data() if hasattr(im,"get_flattened_data") else im.getdata())

def get_png(rel, size=None, palette=None):
    path=BASE/rel
    assert path.resolve().is_relative_to(BASE.resolve()) and path.is_file(),f"Caminho inválido: {rel}"
    assert rel not in seen,f"Caminho repetido: {rel}"
    seen.add(rel)
    with Image.open(path) as im:
        assert im.mode=="RGBA" and im.format=="PNG",rel
        a=im.copy()
    assert size is None or a.size==tuple(size),f"Tamanho: {rel}"
    assert set(pixels(a.getchannel("A"))) <= {0,255},f"Alpha: {rel}"
    assert a.getchannel("A").getbbox(),f"Vazio: {rel}"
    assert all(p[3]!=0 or p[:3]==(0,0,0) for p in pixels(a)),f"RGB em alpha 0: {rel}"
    if palette:
        assert sum(v[1][3]==255 for v in a.getcolors(a.width*a.height))<=palette,f"Paleta: {rel}"
    return a

def validate_no_islands(im):
    alpha=pixels(im.getchannel("A"))
    w,h=im.size
    for i,v in enumerate(alpha):
        if v:
            x,y=i%w,i//w
            assert ((x>0 and alpha[i-1]) or (x+1<w and alpha[i+1]) or (y>0 and alpha[i-w]) or (y+1<h and alpha[i+w])),f"Pixel opaco isolado {(x,y)}"

expected={(s,f) for s in ["m","f"] for f in ["magro","medio","musculoso","gordo"]}
assert len(M["poses"])==8
for id,pose in M["poses"].items():
    assert pose["altura"]=="medio" and pose["roupa"]=="camiseta"
    assert pose["cabelo"]==("cacheado" if pose["sexo"]=="m" else "curto")
    assert pose.get("oculos") is False and pose.get("barba")=="sem" and pose.get("bigode")=="sem"
    figures.add((pose["sexo"],pose["fisico"]))
    assert pose["posicao_top_left"]==[52,0]
    assert pose["ancora_pes"]==[64,244]
    base=None; distinct=set()
    for fid,f in pose["frames"].items():
        sprite=get_png(f["sprite"],[128,256],48)
        assert sprite.getchannel("A").getbbox()[3]==245,f"{id}/{fid}: sola"
        validate_no_islands(sprite)
        # Paired shoes near the fixed anchor; ground line unchanged.
        a=pixels(sprite.getchannel("A"))
        feet=[i%128 for i,v in enumerate(a) if v and i//128>=233]
        assert abs((min(feet)+max(feet))/2-64)<=1.5,f"Centro dos pés: {id}/{fid}"
        assert set(f["camadas"])=={"pele","cabelo","roupa","calca","calcado"}
        assert set(f["mascaras"])=={"pele","cabelo","roupa","calca"}
        occupied=[False]*(128*256); composed=Image.new("RGBA",(128,256))
        for n,p in f["camadas"].items():
            img=get_png(p,[128,256],48); alpha=pixels(img.getchannel("A"))
            assert all(not(x and y) for x,y in zip(occupied,alpha)),f"Camadas sobrepostas: {id}/{fid}/{n}"
            occupied=[x or bool(y) for x,y in zip(occupied,alpha)]
            composed.alpha_composite(img)
            if n in f["mascaras"]:
                mask=get_png(f["mascaras"][n],[128,256])
                assert mask.getchannel("A").tobytes()==img.getchannel("A").tobytes(),f"Alpha mapa: {id}/{fid}/{n}"
                assert all(p[0]==p[2]==0 for p in pixels(mask)),f"RGB máscara: {id}/{fid}/{n}"
                assert set(pixels(mask.getchannel("G"))) <= {0,64,96,128,144}
                assert mask.getchannel("G").getbbox(),f"Mapa sem efeito: {id}/{fid}/{n}"
        assert composed.tobytes()==sprite.tobytes(),f"Recomposição divergente: {id}/{fid}"
        digest=sha256(sprite.tobytes()).hexdigest()
        assert digest not in distinct
        distinct.add(digest)
        if fid=="base":
            base=sprite
        else:
            assert base is not None
            diffs=[(i%128,i//128) for i,(a,b) in enumerate(zip(pixels(sprite),pixels(base))) if a!=b]
            assert diffs and all(55<=x<=94 and 140<=y<=166 for x,y in diffs),f"Movimento fora das mãos: {id}/{fid}"
            print(f"{id}/{fid}: {len(diffs)} pixels alterados nas mãos")
    assert len(distinct)==3 and set(pose["frames"])=={"base","digitar_esq","digitar_dir"}
assert figures==expected
assert len(seen)==240
assert seen=={str(p.relative_to(BASE)) for p in BASE.rglob("*.png")}, "PNG inesperado ou não catalogado"
assert M["ordem_composicao"]==["mesa","monitor","caneca","teclado","mouse","personagem","cadeira"]
v1m=json.loads((V1/"manifesto.json").read_text(encoding="utf-8"))
assert M["ordem_composicao"]==v1m["ordem_composicao"]
assert M["canvas_composicao"]==v1m["canvas_composicao"]
for n,v in M["mobilia"].items():
    p=V1/v["arquivo"]
    assert p.is_file(),f"Dependência V1 ausente: {p}"
    assert sha256(p.read_bytes()).hexdigest()==v["sha256"],f"Mobília V1 divergente: {n}"
    for field in ["arquivo","posicao_top_left","tamanho","ordem"]:
        assert v[field]==v1m["mobilia"][n][field],f"Contrato V1 divergente: {n}/{field}"
print("OK: 8 presets, 24 sprites completos, 120 camadas, 96 máscaras; 240 PNGs novos.")
print("OK: 6 dependências de mobília V1 com hashes e contrato idênticos. Nenhum PNG V1 duplicado.")
print("Limite: estes testes validam os arquivos e encaixes de composição, não executam o Godot nem cobrem opções ainda sem arte.")
