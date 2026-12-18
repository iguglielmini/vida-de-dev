class_name ContratoPersonagem
extends RefCounted
## Contrato do paper doll. A arte entra como PNG externo neste canvas.
## Este arquivo não desenha personagem.

const MANIFESTO := "res://assets/art/personagem/paper/prova.json"
const RAIZ := "res://assets/art/personagem/paper/"

static var _dados: Dictionary = {}


static func dados() -> Dictionary:
	if _dados.is_empty():
		var lido = JSON.parse_string(FileAccess.get_file_as_string(MANIFESTO))
		if lido is Dictionary:
			_dados = lido
	return _dados


static func largura() -> int:
	return int(dados()["largura"])


static func altura() -> int:
	return int(dados()["altura"])


static func ordem() -> Array:
	return dados()["ordem"]


static func obrigatorios() -> Array:
	return dados()["obrigatorios"]


static func preparados() -> Array:
	return dados()["preparados"]


static func animacoes() -> Array:
	return dados()["animacoes"]


static func ausencias() -> Array:
	return dados()["ausencias"]


static func pes() -> Vector2i:
	var ponto: Array = dados()["pes"]
	return Vector2i(int(ponto[0]), int(ponto[1]))


static func ancora_base() -> Dictionary:
	var saida := {}
	var origem: Dictionary = dados()["ancora_base"]
	for chave in origem:
		var ponto: Array = origem[chave]
		saida[chave] = Vector2i(int(ponto[0]), int(ponto[1]))
	return saida


## Pés ficam no mesmo pixel. Altura move a cabeça. Corpo afasta os ombros.
## Olho, nariz, boca e pescoço podem variar por sexo, sem esticar o desenho.
static func ancoras(sexo: String, corpo: String, altura_id: String) -> Dictionary:
	var a := ancora_base()
	var por_sexo: Dictionary = dados().get("por_sexo", {})
	if por_sexo.has(sexo):
		var especifico: Dictionary = por_sexo[sexo]
		for chave in especifico:
			var ponto_sexo: Array = especifico[chave]
			a[chave] = Vector2i(int(ponto_sexo[0]), int(ponto_sexo[1]))
	var ombros: Dictionary = dados()["ombro_do_corpo"]
	var deslocamentos: Dictionary = dados()["deslocamento_altura"]
	var centro := pes().x
	var ombro := int(ombros.get(corpo, 22))
	if sexo == "f" and corpo != "gordo":
		ombro -= 2
	var y_ombro := int(dados()["ancora_base"]["ombro_esquerdo"][1])
	a["ombro_esquerdo"] = Vector2i(centro - ombro, y_ombro)
	a["ombro_direito"] = Vector2i(centro + ombro, y_ombro)
	var dy := int(deslocamentos.get(altura_id, 0))
	for chave in [
		"cabeca", "olho_esquerdo", "olho_direito", "nariz", "boca", "pescoco",
		"ombro_esquerdo", "ombro_direito", "quadril",
		"mao_esquerda", "mao_direita",
	]:
		if not a.has(chave):
			continue
		var ponto: Vector2i = a[chave]
		a[chave] = Vector2i(ponto.x, ponto.y + dy)
	return a
