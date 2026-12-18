#!/usr/bin/env python3
"""Valida somente o novo piloto; não usa nem altera o contrato da coleção antiga."""
from pathlib import Path
import json
from PIL import Image, ImageChops
ROOT = Path(__file__).resolve().parent.parent
BASE = ROOT / "assets/art/personagem/paper/posto_v1"
M = json.loads((BASE / "manifesto.json").read_text())
COUNT = 0
def open_png(rel, tamanho=None, limite_cores=None):
    global COUNT
    p = BASE / rel
    assert p.is_file(), f"Ausente: {rel}"
    with Image.open(p) as im:
        assert im.format == "PNG" and im.mode == "RGBA", str(p)
        img = im.copy()
    assert tamanho is None or tuple(tamanho) == img.size, f"Dimensão: {rel}"
    assert set(img.getchannel("A").get_flattened_data() if hasattr(img.getchannel("A"),"get_flattened_data") else img.getchannel("A").getdata()) <= {0,255}, f"Alpha: {rel}"
    assert img.getchannel("A").getbbox(), f"Vazio: {rel}"
    if limite_cores:
        cores = img.getcolors(img.width*img.height)
        assert sum(c[1][3]==255 for c in cores) <= limite_cores, f"Paleta: {rel}"
    COUNT += 1
    return img
def pixels(im):
    return list(im.get_flattened_data() if hasattr(im,"get_flattened_data") else im.getdata())
def identical(a,b): return a.tobytes() == b.tobytes()
for sexo, data in M["poses"].items():
    base = None
    for id, f in data["frames"].items():
        sprite = open_png(f["sprite"], M["canvas_personagem"],48)
        assert sprite.getchannel("A").getbbox()[3] == M["ancora_pes"][1]+1, f"Sola: {sexo}/{id}"
        composed=Image.new("RGBA",sprite.size)
        occupied=[False]*(sprite.width*sprite.height)
        for name,path in f["camadas"].items():
            layer = open_png(path,sprite.size,48)
            alpha = pixels(layer.getchannel("A"))
            assert all(not (x and y) for x,y in zip(occupied,alpha)), f"Sobreposição: {sexo}/{id}/{name}"
            occupied=[x or bool(y) for x,y in zip(occupied,alpha)]
            composed.alpha_composite(layer)
            if name in f["mascaras"]:
                mask=open_png(f["mascaras"][name],sprite.size)
                assert identical(mask.getchannel("A"),layer.getchannel("A")), f"Alpha mapa: {name}"
                assert set(pixels(mask.getchannel("G"))) <= {0,64,96,128,144}
                assert all(p[0]==p[2]==0 for p in pixels(mask))
                assert mask.getchannel("G").getbbox(), f"Máscara sem efeito: {name}"
        assert identical(composed,sprite), f"Composição divergente: {sexo}/{id}"
        if id=="base":
            base=sprite
        else:
            assert base is not None
            diffs=[(idx%128,idx//128) for idx,(a,b) in enumerate(zip(pixels(base),pixels(sprite))) if a!=b]
            assert diffs, f"Animação estática: {sexo}/{id}"
            assert all(44<=x<=92 and 140<=y<=166 for x,y in diffs), f"Movimento escapou das mãos: {sexo}/{id}"
            print(f"{sexo}/{id}: {len(diffs)} pixels alterados nas mãos")
for name, prop in M["mobilia"].items():
    im=open_png(prop["arquivo"],prop["tamanho"])
    x,y=prop["posicao_top_left"]
    w,h=im.size
    assert 0<=x and 0<=y and x+w<=M["canvas_composicao"][0] and y+h<=M["canvas_composicao"][1], f"Fora do palco: {name}"
assert COUNT==66,COUNT
print(f"OK: {COUNT} PNGs (6 sprites completos, 30 camadas, 24 máscaras, 6 móveis/objetos).")
print("Limites: validação de arquivos e de montagem; não executa Godot nem valida aparência das 72 combinações.")
