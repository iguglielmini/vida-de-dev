"""Validação dos assets e do contrato geométrico do Celular V3.

Roda na raiz do repositório, depois da importação:
    python3 tools/validar_celular_v3.py
"""
import hashlib
import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
M = json.loads((ROOT / "assets/art/ui/celular_v3/manifesto.json").read_text())
checks = 0


def verify(value, label):
	global checks
	assert value, label
	checks += 1


def inside(a, b):
	x, y, w, h = a
	X, Y, W, H = b
	return w > 0 and h > 0 and x >= X and y >= Y and x + w <= X + W and y + h <= Y + H


for item in M["arquivos"]:
	p = ROOT / item["caminho"]
	verify(p.is_file(), str(p))
	verify(hashlib.sha256(p.read_bytes()).hexdigest() == item["sha256"], str(p) + " hash")
	with Image.open(p) as img:
		verify(img.mode == "RGBA", str(p) + " RGBA")
		verify(list(img.size) == item["tamanho"], str(p) + " tamanho")
		verify(list(img.getchannel("A").getbbox()) == item["bbox_alpha"], str(p) + " alpha")
		verify(img.getchannel("A").getextrema()[0] == 0 and img.getchannel("A").getextrema()[1] >= 250, str(p) + " transparência")
for name in ("vertical", "paisagem"):
	layout = M[name]
	verify(inside([*layout["posicao"], *layout["tamanho"]], [0, 0, *M["canvas"]]), name + " viewport")
	verify(inside(layout["area_segura"], [0, 0, *layout["tamanho"]]), name + " safe area")
	for key in ("cabecalho", "grade", "conteudo", "rodape"):
		if key in layout:
			verify(inside(layout[key], layout["area_segura"]), name + " " + key)
verify(M["paisagem"]["conteudo"][2:] == [548, 204], "contrato apps ativos")
verify(M["vertical"]["grade"][2:] == [3 * M["vertical"]["celula"][0], 3 * M["vertical"]["celula"][1]], "grade 3x3")
verify([sum(a["pagina"] == p for a in M["apps"]) for p in (0, 1)] == [9, 5], "paginação")
active = {a["id"]: a["rotulo"] for a in M["apps"] if a["status"] == "ativo"}
verify(active == {"vagas": "Linkadão", "empregos": "Contratos", "banco": "Banco", "mensagens": "Mensagens", "agenda": "Agenda", "saude": "Saúde", "trabalho": "Expediente", "transporte": "Garagem"}, "rotas existentes")
verify(all(a["id"] is None for a in M["apps"] if a["status"] == "planejado_v1"), "sem rota inventada")
for a in M["apps"]:
	verify((ROOT / "assets/art/ui/celular_v3" / a["icone"]).is_file(), a["rotulo"])
for p in (ROOT / "assets/art/ui/celular_v3/icones").glob("*.png"):
	with Image.open(p) as i:
		verify(i.size == (44, 44), p.name)
print(f"{checks} verificações OK; {len(M['arquivos'])} PNGs; {len(active)} rotas existentes.")
