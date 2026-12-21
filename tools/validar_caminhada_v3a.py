#!/usr/bin/env python3
"""Validação do piloto candidato de caminhada V3A. Exige Pillow. Não modifica arquivos."""
from pathlib import Path
import hashlib
import json
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
A = ROOT / "assets/art/personagem/paper/caminhada_v3a"
COLECAO = ROOT / "assets/art/personagem/paper/colecao_aprovada"
m = json.loads((A / "manifesto.json").read_text())
c = json.loads((A / "cobertura.json").read_text())
n = 0
REFS = {
    "presets/m_camiseta.png": COLECAO / "presets/m_camiseta.png",
    "cabecas/m.png": COLECAO / "cabecas/m.png",
    "cabelos/frente/m_curto.png": COLECAO / "cabelos/frente/m_curto.png",
    "presets/f_camiseta.png": COLECAO / "presets/f_camiseta.png",
    "cabecas/f.png": COLECAO / "cabecas/f.png",
    "cabelos/frente/f_curto.png": COLECAO / "cabelos/frente/f_curto.png",
}


def ck(ok, msg):
    global n
    n += 1
    if not ok:
        raise AssertionError(msg)


def png(e, body=False):
    p = ROOT / e["arquivo"]
    raw = p.read_bytes()
    ck(hashlib.sha256(raw).hexdigest() == e["sha256"], f"hash {p}")
    with Image.open(p) as im:
        ck(im.mode == "RGBA" and im.size == (128, 256), f"canvas {p}")
        bbox = im.getbbox()
        ck(list(bbox) == e["bbox"], f"bbox {p}")
        ck(bbox[3] == 245, f"pé {p}")
        if body:
            ck(bbox[1] >= 70, f"cabeça não removida {p}")


for rel, e in m["referencias_originais"].items():
    p = REFS[rel]
    raw = p.read_bytes()
    ck(hashlib.sha1(f"blob {len(raw)}\0".encode() + raw).hexdigest() == e["git_blob"], f"Git blob {rel}")
    ck(hashlib.sha256(raw).hexdigest() == e["sha256"], f"hash {rel}")
ck(m["canvas"] == [128, 256] and m["ancora_pe"] == [64, 244], "contrato")
ck(len(c) == 72 and sum(x["estado"].startswith("candidato") for x in c) == 2, "cobertura")
ck(len(m["presets"]) == 2, "presets")
for p in m["presets"].values():
    ck(set(p["direcoes"]) == {"frente", "direita", "esquerda", "costas"}, "direções")
    png(p["repouso"])
    for e in p["frontais_corpo_vestido"]:
        png(e, True)
    for d, frames in p["direcoes"].items():
        ck(len(frames) == 4 and len({x["sha256"] for x in frames}) == 4, f"quadros distintos {d}")
        for e in frames:
            png(e)
    for direita, esquerda in zip(p["direcoes"]["direita"], p["direcoes"]["esquerda"]):
        with Image.open(ROOT / direita["arquivo"]) as r, Image.open(ROOT / esquerda["arquivo"]) as l:
            ck(
                all(
                    r.getpixel((x, y)) == l.getpixel((128 - x, y))
                    for x in range(1, 128)
                    for y in range(256)
                    if r.getpixel((x, y))[3] or l.getpixel((128 - x, y))[3]
                ),
                "espelho com compensação de âncora",
            )
print(
    f"{n} verificações, 0 falhas; 32 quadros compostos, 8 corpos frontais e 2 repousos. 2 candidatos exatos de 72 geometrias."
)
