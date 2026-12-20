#!/usr/bin/env python3
"""Valida o piloto V2.1B no projeto real. Não é aceite visual."""
from pathlib import Path
import hashlib
import json
import itertools
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
A = ROOT / "assets/art/ui/novo_jogo_v21b"
PETS = ROOT / "assets/art/pets/v2_anim"
M = json.loads((A / "manifesto.json").read_text())
H = json.loads((A / "ancoras_pets.json").read_text())
C = json.loads((A / "cobertura.json").read_text())
count = 0


def ok(cond, why):
	global count
	assert cond, why
	count += 1


def sha(p: Path) -> str:
	return hashlib.sha256(p.read_bytes()).hexdigest()


def alpha(p: Path):
	return Image.open(p).convert("RGBA").getchannel("A")


ok(len(C["looks"]) == 72, "72 fontes de catálogo")
expected = set(itertools.product(["m", "f"], ["magro", "medio", "musculoso", "gordo"], ["baixo", "medio", "alto"], ["camiseta", "moletom", "social"]))
ok({tuple(x[k] for k in ("sexo", "corpo", "altura", "roupa")) for x in C["looks"]} == expected, "cobertura de IDs")
ok(sum(x["status"] == "piloto_novo_v21b" for x in C["looks"]) == 1, "só 1 piloto novo")
ok(sum(x["status"] == "candidato_v2_nao_aprovado" for x in C["looks"]) == 2, "2 candidatos legados")
ok(sum(x["status"] == "pendente" for x in C["looks"]) == 69, "69 sem desenho novo/legado")
ok(len(M["files"]) == 8, "6 bases e 2 palmas")
ok(set(M["files"]) == {str(p.relative_to(A)) for p in A.rglob("*.png")}, "manifesto completo")
for f, d in M["files"].items():
	p = A / f
	a = alpha(p)
	ok(sha(p) == d["sha256"], f + " hash")
	ok(a.size == (176, 256), f + " canvas")
	ok(set(a.tobytes()) <= {0, 255}, f + " alfa binário")
	ok(a.getbbox() is not None, f + " não vazio")
	if not f.endswith("_palmas.png"):
		ok(a.getbbox()[3] == 245, f + " sola")
for id, d in M["frames"].items():
	ok(d["feet"] == [64, 244], id + " pé")
	ok(0 <= d["neck"][0] < 176 and 0 <= d["neck"][1] < 245, id + " pescoço")
	if "palms" in d:
		a = alpha(A / d["palms"])
		b = alpha(A / d["texture"])
		ok(all(x <= y for x, y in zip(a.tobytes(), b.tobytes())), id + " palmas dentro da base")
		ok(len(d["grips"]) == 2, id + " duas mãos")
	elif "hand" in d:
		a = alpha(A / d["texture"])
		ok(any(a.getpixel((x, y)) > 0 for x in range(d["hand"][0] - 2, d["hand"][0] + 3) for y in range(d["hand"][1] - 2, d["hand"][1] + 3)), id + " mão presente")
for n, c in M["clips"].items():
	ok(len(c["frames"]) == len(c["durations_ms"]), n + " duração")
	ok(all(x in M["frames"] for x in c["frames"]), n + " quadros")
	ok(all(x > 0 for x in c["durations_ms"]), n + " tempos")
for race, data in H["pets"].items():
	for f in data["frames"]:
		p = PETS / f["path"]
		ok(p.exists(), f["path"] + " no projeto")
		a = alpha(p)
		ok(sha(p) == f["sha256"], f["path"] + " hash")
		ok(a.size == (128, 112) and a.getbbox()[3] == 104, f["path"] + " chão")
		x, y = f["head"]
		ok(a.getpixel((x, y)) > 0, f["path"] + " ponto real na silhueta")
for f in H["peixinho"]["frames"]:
	p = PETS / f["path"]
	ok(p.exists() and sha(p) == f["sha256"], f["path"] + " hash do peixe")
print(count, "verificações, 0 falhas; piloto no projeto real, sem aceite visual")
