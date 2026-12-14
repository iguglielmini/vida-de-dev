class_name BancoPerguntas
extends RefCounted
## Banco de perguntas dos testes técnicos (data/perguntas.json).
## Para editar ou criar perguntas: tools/gerar_perguntas.py, depois rode o script.
## Em cada pergunta a alternativa certa é a primeira; o jogo embaralha na hora do teste.

const CAMINHO := "res://data/perguntas.json"
const CAMINHO_ENTREVISTA := "res://data/entrevista.json"
const STACKS := ["geral", "front", "back", "mobile", "devops", "dados"]
const NIVEIS := ["junior", "pleno", "senior"]

static var _cache: Array = []
static var _cache_entrevista: Array = []


static func todas() -> Array:
	if _cache.is_empty():
		_cache = carregar(CAMINHO)
	return _cache


## Perguntas da entrevista com o RH (data/entrevista.json, gerado por tools/gerar_entrevista.py).
static func entrevista() -> Array:
	if _cache_entrevista.is_empty():
		_cache_entrevista = carregar(CAMINHO_ENTREVISTA)
	return _cache_entrevista


## Sorteia perguntas da entrevista. "Pra começar, me fala de você" é sempre a primeira
## e "Alguma pergunta para mim?" é sempre a última, como na vida real.
static func sortear_entrevista(quantidade: int, rng: RandomNumberGenerator) -> Array:
	var todas := entrevista()
	if todas.size() < 3:
		return todas.slice(0, quantidade)
	var primeira = todas[0]
	var ultima = null
	var meio: Array = []
	for p in todas.slice(1):
		if str(p["pergunta"]).begins_with("Alguma pergunta"):
			ultima = p
		else:
			meio.append(p)
	_embaralhar(meio, rng)
	var lista: Array = [primeira] + meio.slice(0, quantidade - (2 if ultima else 1))
	if ultima:
		lista.append(ultima)
	return lista


static func carregar(caminho: String) -> Array:
	var recurso = load(caminho)
	var dados = recurso.data if recurso is JSON else JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if typeof(dados) != TYPE_DICTIONARY or not dados.has("perguntas"):
		push_error("Banco de perguntas ilegível: %s" % caminho)
		return []
	return dados["perguntas"]


## Perguntas que servem para uma vaga: da stack dela ou gerais, até o nível da vaga.
## As do mesmo nível vêm primeiro (embaralhadas), depois as de níveis abaixo.
static func sortear(banco: Array, stack: String, nivel: String, quantidade: int, rng: RandomNumberGenerator) -> Array:
	var alvo := NIVEIS.find(nivel)
	var mesmo_nivel: Array = []
	var abaixo: Array = []
	for p in banco:
		if p["stack"] != stack and p["stack"] != "geral":
			continue
		var n := NIVEIS.find(p["nivel"])
		if n == alvo:
			mesmo_nivel.append(p)
		elif n < alvo:
			abaixo.append(p)
	_embaralhar(mesmo_nivel, rng)
	_embaralhar(abaixo, rng)
	return (mesmo_nivel + abaixo).slice(0, quantidade)


static func _embaralhar(lista: Array, rng: RandomNumberGenerator) -> void:
	for i in range(lista.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = lista[i]
		lista[i] = lista[j]
		lista[j] = tmp
