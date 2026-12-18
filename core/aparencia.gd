class_name Aparencia
extends RefCounted
## Contrato da aparência do jogador e dos NPCs. Os ids cabem no save e não
## dependem do desenho. O BonecoDev é só o visual provisório: a arte final entra
## em camadas PNG (CAMADAS), no frame de gameplay e no retrato, com filtro Nearest.

const FRAME := 128
const RETRATO := 256
const ANCORA_PE := Vector2i(64, 120)
const CAMADAS: Array[String] = [
	"corpo", "cabeca", "olhos", "sobrancelhas", "boca",
	"cabelo_tras", "cabelo_frente", "barba", "roupa", "calcado", "acessorio",
]

const SEXOS: Array[String] = ["m", "f"]
const CORPOS: Array[String] = ["magro", "medio", "musculoso", "gordo"]
const ALTURAS: Array[String] = ["baixo", "medio", "alto"]
const CABELOS: Array[String] = [
	"raspado", "curto", "social", "baguncado", "medio", "longo",
	"cacheado", "liso", "ondas", "franja", "rabo", "coque", "chanel",
]
const OLHOS: Array[String] = ["castanho", "mel", "verde", "azul", "cinza"]
const BARBAS: Array[String] = ["nenhuma", "barba", "curta", "longa", "bigode", "cavanhaque"]
const PECAS: Array[String] = ["camiseta", "moletom", "camisa", "polo", "blazer"]
const EXPRESSOES: Array[String] = [
	"neutro", "feliz", "triste", "irritado", "estressado", "cansado", "sonolento",
	"confuso", "surpreso", "entediado", "desesperado", "sarcastico", "concentrado",
	"constrangido", "frustrado", "motivado", "falsa_felicidade",
]
const PAPEIS: Array[String] = [
	"junior", "pleno", "senior", "tech_lead", "scrum_master", "po", "gerente",
	"ceo", "qa", "devops", "designer", "recrutador", "cliente",
]

const ALIAS_CABELO := {
	"careca": "raspado",
	"desarrumado": "baguncado",
	"ondulado": "ondas",
	"preso": "coque",
	"rabo_de_cavalo": "rabo",
}

const EXPRESSAO_DO_PAPEL := {
	"junior": ["confuso", "neutro"],
	"pleno": ["concentrado", "cansado"],
	"senior": ["cansado", "sarcastico"],
	"tech_lead": ["estressado", "cansado"],
	"scrum_master": ["falsa_felicidade", "motivado"],
	"po": ["motivado", "confuso"],
	"gerente": ["irritado", "estressado"],
	"ceo": ["motivado", "falsa_felicidade"],
	"qa": ["concentrado", "sarcastico"],
	"devops": ["desesperado", "cansado"],
	"designer": ["neutro", "concentrado"],
	"recrutador": ["falsa_felicidade", "feliz"],
	"cliente": ["confuso", "irritado"],
}


static func padrao() -> Dictionary:
	var a := Catalogo.personagem_padrao()
	a["olhos"] = "castanho"
	a["barba_estilo"] = "nenhuma"
	a["expressao"] = "neutro"
	a["olheiras"] = false
	a["sardas"] = false
	a["headset"] = false
	a["cracha"] = false
	a["smartwatch"] = false
	a["papel"] = ""
	return a


## Completa um dicionário vindo do save, do criador ou de um NPC.
## Ids antigos (baguncado, longo, moletom, camisa) continuam válidos.
static func normalizar(bruto: Dictionary) -> Dictionary:
	var a := padrao()
	a.merge(bruto, true)
	a["sexo"] = "f" if str(a.get("sexo", "m")) == "f" else "m"
	if str(a.get("corpo", "")) not in CORPOS:
		a["corpo"] = "medio"
	if str(a.get("altura", "")) not in ALTURAS:
		a["altura"] = "medio"
	var cabelo := str(ALIAS_CABELO.get(str(a.get("cabelo", "")), a.get("cabelo", "")))
	if cabelo not in CABELOS:
		cabelo = "liso" if str(a["sexo"]) == "f" else "baguncado"
	a["cabelo"] = cabelo
	if str(a.get("olhos", "")) not in OLHOS:
		a["olhos"] = "castanho"
	var estilo := str(a.get("barba_estilo", ""))
	if estilo not in BARBAS:
		estilo = "barba" if bool(a.get("barba", false)) else "nenhuma"
	elif bool(a.get("barba", false)) and estilo == "nenhuma":
		estilo = "barba"
	a["barba_estilo"] = estilo
	a["barba"] = estilo != "nenhuma"
	if bruto.has("cores_personalizadas") and bruto["cores_personalizadas"] is Array:
		var cores: Array[String] = []
		for item in bruto["cores_personalizadas"]:
			var nome := str(item)
			if nome in ["pele", "cor_cabelo", "cor_roupa", "cor_calca"] and nome not in cores:
				cores.append(nome)
		a["cores_personalizadas"] = cores
	var expressao := str(a.get("expressao", "neutro"))
	if expressao not in EXPRESSOES:
		expressao = "neutro"
	a["expressao"] = expressao
	for flag in ["olheiras", "sardas", "headset", "cracha", "smartwatch"]:
		a[flag] = bool(a.get(flag, false))
	if str(a.get("peca", "")) not in PECAS and str(a.get("peca", "")) not in ["moletom", "camisa"]:
		a["peca"] = "moletom"
	if str(a.get("papel", "")) not in PAPEIS:
		a["papel"] = ""
	return a


## Peça que o desenho provisório sabe pintar. O id escolhido permanece no save.
static func peca_visivel(peca: String) -> String:
	return "moletom" if peca == "moletom" else "camisa"


## NPC estável: a mesma semente e o mesmo papel geram a mesma pessoa.
## O papel não escolhe o sexo nem o tipo físico.
static func gerar_npc(semente: int, papel: String) -> Dictionary:
	var cargo := papel if papel in PAPEIS else "pleno"
	var n := _passo(semente if semente != 0 else 1)
	var a := padrao()
	a["sexo"] = SEXOS[posmod(n, SEXOS.size())]
	n = _passo(n)
	a["corpo"] = CORPOS[posmod(n, CORPOS.size())]
	n = _passo(n)
	a["altura"] = ALTURAS[posmod(n, ALTURAS.size())]
	n = _passo(n)
	var cabelos := _cabelos_de(str(a["sexo"]))
	a["cabelo"] = cabelos[posmod(n, cabelos.size())]
	n = _passo(n)
	a["olhos"] = OLHOS[posmod(n, OLHOS.size())]
	n = _passo(n)
	a["pele"] = Catalogo.PELES[posmod(n, Catalogo.PELES.size())][0]
	n = _passo(n)
	a["cor_cabelo"] = Catalogo.CORES_CABELO[posmod(n, Catalogo.CORES_CABELO.size())][0]
	n = _passo(n)
	a["cor_roupa"] = Catalogo.CORES_ROUPA[posmod(n, Catalogo.CORES_ROUPA.size())][0]
	if str(a["sexo"]) == "m":
		n = _passo(n)
		a["barba_estilo"] = BARBAS[posmod(n, BARBAS.size())]
	var opcoes: Array = EXPRESSAO_DO_PAPEL[cargo]
	n = _passo(n)
	var expressa: String = opcoes[posmod(n, opcoes.size())]
	if expressa not in EXPRESSOES:
		expressa = "neutro"
	a["expressao"] = expressa
	a["papel"] = cargo
	a["nome"] = cargo
	return normalizar(a)


## Cortes que o paper doll sabe desenhar. Careca vira raspado na normalização.
static func _cabelos_de(_sexo: String) -> Array[String]:
	return ["careca", "curto", "longo", "cacheado"]


static func _passo(n: int) -> int:
	return int(posmod(n * 1103515245 + 12345, 2147483647))
