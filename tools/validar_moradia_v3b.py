#!/usr/bin/env python3
"""Validador dos assets candidatos da moradia V3B.1 no repositório do jogo."""
from pathlib import Path
from hashlib import sha256
import json
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
A = ROOT / "assets/art/personagem/paper/caminhada_v3b"
B = ROOT / "assets/art/moradias/v1/porta_v3b"
ESTRUTURA = ROOT / "assets/art/moradias/v1/estrutura/quitinete.png"
ESTRUTURA_V3B = ROOT / "assets/art/moradias/v1/estrutura/quitinete_v3b.png"
n = 0


def ck(v, d):
    global n
    n += 1
    assert v, d


for root in (A, B):
    man = json.loads((root / "manifesto.json").read_text())
    ck(set(man["arquivos"]) == {str(p.relative_to(root)) for p in root.rglob("*.png")}, "arquivos")
    for rel, meta in man["arquivos"].items():
        p = root / rel
        i = Image.open(p)
        ck(i.mode == "RGBA", rel)
        ck(list(i.size) == meta["canvas"], rel)
        ck(sha256(p.read_bytes()).hexdigest() == meta["sha256"], rel)
        if root == A:
            ck(i.size == (128, 256), rel)
            ck(i.getchannel("A").getbbox()[3] == 245, rel)
for d in ["frente", "costas", "direita", "esquerda"]:
    ck(len({sha256(p.read_bytes()).digest() for p in (A / d).glob("*.png")}) == 4, d)
widths = []
for q in range(7):
    i = Image.open(B / f"{q:02d}.png")
    x1, _, x2, _ = i.getchannel("A").getbbox()
    ck(i.size == (107, 284), q)
    ck(x2 >= 105, q)
    widths.append(x2 - x1)
ck(all(x > y for x, y in zip(widths, widths[1:])), widths)
c = json.loads((A / "cobertura.json").read_text())
ck(len(c["geometrias"]) == 72, "cobertura")
ck(sum(g["v3a_pintada_curto_sem_acessorios"] for g in c["geometrias"]) == 2, "V3A")
ck(sum(g["v3b1_aparencia_exata"] for g in c["geometrias"]) == 1, "V3B1")
ck(not any(g["completa_modular"] for g in c["geometrias"]), "modular")
ck(ESTRUTURA.exists() and ESTRUTURA_V3B.exists(), "estruturas")
ck(sha256(ESTRUTURA.read_bytes()).hexdigest() == "96087dc62b3901b5e2877d3c2be24e58d07812ba642d81b3a3e018761bd6d21c", "rollback estrutura")
ck(Image.open(ESTRUTURA_V3B).size == (1024, 474), "estrutura v3b canvas")
ck((ROOT / "assets/art/moradias/v1/porta/00_fechada.png").exists(), "porta v1 rollback")
print(f"{n} verificações | 0 falhas | moradia V3B1 candidata")
