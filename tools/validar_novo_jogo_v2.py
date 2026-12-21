#!/usr/bin/env python3
"""Valida os assets do Novo Jogo V2 já copiados para o projeto."""
from pathlib import Path
from PIL import Image
import json
import hashlib

ROOT = Path(__file__).resolve().parents[1]
A = ROOT / "assets/art/ui/novo_jogo_v2"
M = json.loads((A / "manifesto.json").read_text())
checks = 0


def ok(cond, msg):
	global checks
	assert cond, msg
	checks += 1


def sha(p):
	return hashlib.sha256(p.read_bytes()).hexdigest()


for rel, item in M["files"].items():
	path = A / rel
	ok(path.is_file(), rel)
	ok(sha(path) == item["sha256"], rel + " hash")
	with Image.open(path) as f:
		ok(list(f.size) == item["size"], rel + " size")
		f.verify()
	with Image.open(path).convert("RGBA") as f:
		ok(f.getbbox() is not None, rel + " empty")
actual = {str(p.relative_to(A)) for p in A.rglob("*.png")}
ok(actual == set(M["files"]), "manifest png set")
for name, style in M["ui"].items():
	l, t, r, b = style["ninepatch"]
	w, h = style["size"]
	ok(l + r < w and t + b < h, name + " nine patch")
for name, clip in M["effects"].items():
	ok(len(clip["frames"]) == len(clip["durations_ms"]) == 4, name)
	ok(len({sha(A / f) for f in clip["frames"]}) == 4, name + " duplicate frames")
	ok(all(d > 0 for d in clip["durations_ms"]), name + " duration")
for name, geo in M["poses"]["geometries"].items():
	ok(geo["canvas"] == [176, 256], name + " canvas")
	for frame, d in geo["frames"].items():
		b = Image.open(A / d["texture"]).convert("RGBA")
		ok(b.size == (176, 256), frame)
		ok(b.getbbox()[3] == 244, frame + " foot")
		x, y = d["neck"]
		ok(0 <= x < 176 and 0 <= y < 244, frame + " neck")
		if d["hand_candidate"] is not None:
			x, y = d["hand_candidate"]
			ok(0 <= x < 176 and 0 <= y < 244, frame + " hand")
		base = b.getchannel("A")
		for c, p in d["mapas"].items():
			a = Image.open(A / p).convert("RGBA")
			ok(a.size == b.size, frame + " mask size")
			ok(all(v <= w for v, w in zip(a.getchannel("A").tobytes(), base.tobytes())), frame + " mask alpha")
		if d["maos_frente"]:
			fg = Image.open(A / d["maos_frente"]).convert("RGBA")
			ok(fg.size == b.size and fg.getbbox() is not None, frame + " palm")
			ok(all(v <= w for v, w in zip(fg.getchannel("A").tobytes(), base.tobytes())), frame + " palm alpha")
	for clip, c in M["poses"]["clips"].items():
		ok(len(c["frames"]) == len(c["durations_ms"]) and all(f in geo["frames"] for f in c["frames"]), name + " " + clip)
		ok(all(i > 0 for i in c["durations_ms"]), name + " " + clip + " durations")
mockups = list((ROOT / "referencia/novo_jogo/v2/mockups_aprovados").glob("*.png"))
ok(len(mockups) == 10, "dez mockups aprovados")
print(f"{checks} verificações OK | {len(actual)} PNGs de produção | {len(mockups)} mockups")
