class_name CatalogoPaper
extends RefCounted
## Caminhos do paper doll. Arquivo ausente não é trocado por outro.

const _ROTULOS := {
	"careca": "Careca",
	"curto": "Curto",
	"longo": "Longo",
	"cacheado": "Cacheado",
	"camiseta": "Camiseta",
	"moletom": "Moletom",
	"camisa": "Social",
}


static func caminho(relativo: String) -> String:
	return ContratoPersonagem.RAIZ + relativo


static func existe(relativo: String) -> bool:
	return relativo != "" and FileAccess.file_exists(caminho(relativo))


static func ausentes() -> Array[String]:
	var lista: Array[String] = []
	for relativo in ContratoPersonagem.obrigatorios():
		var nome := str(relativo)
		if not existe(nome):
			lista.append(nome)
	return lista


static func prova_pronta() -> bool:
	return ausentes().is_empty()


static func corpo(sexo: String, corpo_id: String, altura_id: String) -> String:
	return "corpos/%s_%s_%s.png" % [sexo, corpo_id, altura_id]


static func cabeca(sexo: String) -> String:
	return "cabecas/%s.png" % sexo


static func cabelo_frente(sexo: String, cabelo: String) -> String:
	if cabelo == "careca" or cabelo == "raspado":
		return ""
	return "cabelos/frente/%s_%s.png" % [sexo, cabelo]


static func cabelo_tras(sexo: String, cabelo: String) -> String:
	if cabelo in ["careca", "raspado", "curto"]:
		return ""
	return "cabelos/tras/%s_%s.png" % [sexo, cabelo]


static func roupa(peca: String, sexo: String, corpo_id: String, altura_id: String) -> String:
	return "roupas/%s_%s_%s_%s.png" % [peca, sexo, corpo_id, altura_id]


static func calca(sexo: String, corpo_id: String, altura_id: String) -> String:
	return "calcas/%s_%s_%s.png" % [sexo, corpo_id, altura_id]


static func calcado(sexo: String, corpo_id: String, altura_id: String) -> String:
	return "calcados/%s_%s_%s.png" % [sexo, corpo_id, altura_id]


static func oculos(ligado: bool, sexo: String = "m") -> String:
	if not ligado:
		return ""
	if sexo == "f":
		return "acessorios/oculos_f.png"
	return "acessorios/oculos.png"


static func barba(sexo: String, ligada: bool) -> String:
	if sexo != "m" or not ligada:
		return ""
	return "barbas/m_curta.png"


static func camadas_de(aparencia: Dictionary) -> Dictionary:
	var sexo := str(aparencia.get("sexo", "m"))
	var corpo_id := str(aparencia.get("corpo", "medio"))
	var altura_id := str(aparencia.get("altura", "medio"))
	var cabelo := str(aparencia.get("cabelo", "curto"))
	var peca := str(aparencia.get("peca", "camiseta"))
	return {
		"corpo": corpo(sexo, corpo_id, altura_id),
		"cabeca": cabeca(sexo),
		"calca": calca(sexo, corpo_id, altura_id),
		"calcado": calcado(sexo, corpo_id, altura_id),
		"roupa": roupa(peca, sexo, corpo_id, altura_id),
		"cabelo_frente": cabelo_frente(sexo, cabelo),
		"cabelo_tras": cabelo_tras(sexo, cabelo),
		"oculos": oculos(bool(aparencia.get("oculos", false)), sexo),
		"barba": barba(sexo, bool(aparencia.get("barba", false))),
		"olhos": "",
		"sobrancelhas": "",
		"boca": "",
		"bigode": "",
		"acessorio": "",
	}


static func cabelo_disponivel(sexo: String, cabelo: String) -> bool:
	if cabelo == "careca":
		return true
	var frente := cabelo_frente(sexo, cabelo)
	if not existe(frente):
		return false
	var tras := cabelo_tras(sexo, cabelo)
	return tras == "" or existe(tras)


static func opcoes_cabelo(sexo: String) -> Array:
	var saida: Array = []
	for id in ["careca", "curto", "longo", "cacheado"]:
		if cabelo_disponivel(sexo, id):
			saida.append([id, _ROTULOS[id]])
	return saida


static func opcoes_peca(sexo: String, corpo_id: String, altura_id: String) -> Array:
	var saida: Array = []
	for id in ["camiseta", "moletom", "camisa"]:
		if existe(roupa(id, sexo, corpo_id, altura_id)):
			saida.append([id, _ROTULOS[id]])
	return saida
