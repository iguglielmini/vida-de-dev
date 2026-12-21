class_name CatalogoNovoJogoV2
extends RefCounted
## Arte e propostas visuais do Novo Jogo V2. Não aplica bônus nem altera o save.

const PASTA := "res://assets/art/ui/novo_jogo_v2/"
const MANIFESTO := PASTA + "manifesto.json"
const PASTA_V21B := "res://assets/art/ui/novo_jogo_v21b/"
const MANIFESTO_V21B := PASTA_V21B + "manifesto.json"
const ANCORAS_V21B := PASTA_V21B + "ancoras_pets.json"
const PILOTO := "m_musculoso_alto_moletom"
const RACAS_PILOTO := ["pug", "laranja", "peixe"]

## Proposta do ADR 0011. Não existe no catálogo real de stacks.
const PROPOSTAS_PET := {
	"caramelo": {"bonus": "Networking", "onus": "Passeios frequentes", "icone_bonus": "networking", "icone_onus": "passeio"},
	"pug": {"bonus": "Resiliência", "onus": "Pede carinho", "icone_bonus": "resiliencia", "icone_onus": "carinho"},
	"golden": {"bonus": "Comunicação", "onus": "Precisa brincar", "icone_bonus": "comunicacao", "icone_onus": "brincadeira"},
	"salsicha": {"bonus": "Foco", "onus": "Pede brincadeiras", "icone_bonus": "foco", "icone_onus": "novelo"},
	"laranja": {"bonus": "Criatividade", "onus": "Interrompe o trabalho", "icone_bonus": "criatividade", "icone_onus": "interrompe_trabalho"},
	"frajola": {"bonus": "Lógica", "onus": "Pede brincadeiras", "icone_bonus": "logica", "icone_onus": "novelo"},
	"siames": {"bonus": "Negociação", "onus": "Mia por atenção", "icone_bonus": "negociacao", "icone_onus": "miado"},
	"persa": {"bonus": "Organização", "onus": "Pede escovação", "icone_bonus": "organizacao", "icone_onus": "escovacao"},
	"peixe": {"bonus": "Paciência", "onus": "Alimentação e limpeza", "icone_bonus": "paciencia", "icone_onus": "aquario"},
}

const CABECA_PET := {
	"caramelo": Vector2(43, 22),
	"pug": Vector2(50, 51),
	"golden": Vector2(37, 10),
	"salsicha": Vector2(49, 57),
	"laranja": Vector2(56, 39),
	"frajola": Vector2(56, 39),
	"siames": Vector2(57, 39),
	"persa": Vector2(52, 38),
}

static var _manifesto: Dictionary = {}
static var _manifesto_v21b: Dictionary = {}
static var _ancoras_v21b: Dictionary = {}
static var _texturas: Dictionary = {}
static var indisponibilidades: Array[String] = []


static func manifesto() -> Dictionary:
	if not _manifesto.is_empty():
		return _manifesto
	var texto := FileAccess.get_file_as_string(MANIFESTO)
	var dados: Variant = JSON.parse_string(texto)
	if dados is Dictionary:
		_manifesto = dados
	return _manifesto


static func caminho(relativo: String) -> String:
	return PASTA + relativo


static func textura(relativo: String) -> Texture2D:
	return _carregar(caminho(relativo))


static func textura_piloto(relativo: String) -> Texture2D:
	return _carregar(PASTA_V21B + relativo)


static func _carregar(chave: String) -> Texture2D:
	if chave == "" or chave.ends_with("/"):
		return null
	if _texturas.has(chave):
		return _texturas[chave]
	if not ResourceLoader.exists(chave):
		return null
	var tex: Texture2D = load(chave)
	_texturas[chave] = tex
	return tex


static func manifesto_piloto() -> Dictionary:
	if not _manifesto_v21b.is_empty():
		return _manifesto_v21b
	var texto := FileAccess.get_file_as_string(MANIFESTO_V21B)
	var dados: Variant = JSON.parse_string(texto)
	if dados is Dictionary:
		_manifesto_v21b = dados
	return _manifesto_v21b


static func ancoras_piloto() -> Dictionary:
	if not _ancoras_v21b.is_empty():
		return _ancoras_v21b
	var texto := FileAccess.get_file_as_string(ANCORAS_V21B)
	var dados: Variant = JSON.parse_string(texto)
	if dados is Dictionary:
		_ancoras_v21b = dados
	return _ancoras_v21b


static func fundo() -> Texture2D:
	return textura(str(manifesto().get("backdrop", "cenarios/fundo.png")))


static func estudio() -> Texture2D:
	var palco: Dictionary = manifesto().get("stage", {})
	return textura(str(palco.get("path", "cenarios/estudio.png")))


static func origem(id: String) -> Texture2D:
	var mapa: Dictionary = manifesto().get("origins", {})
	return textura(str(mapa.get(id, "")))


static func icone(id: String) -> Texture2D:
	var mapa: Dictionary = manifesto().get("icons", {})
	return textura(str(mapa.get(id, "")))


static func prop(id: String) -> Texture2D:
	var mapa: Dictionary = manifesto().get("props", {})
	return textura(str(mapa.get(id, "")))


static func estilo_ui(nome: String) -> Dictionary:
	var mapa: Dictionary = manifesto().get("ui", {})
	return mapa.get(nome, {})


static func efeito(nome: String) -> Dictionary:
	var mapa: Dictionary = manifesto().get("effects", {})
	return mapa.get(nome, {})


static func chave_regiao(grupo: String, lugar: String) -> String:
	if grupo == "brasil":
		return _slug(lugar)
	if grupo == "latam":
		return "america_latina_generica"
	if grupo == "eua":
		return "eua_generico"
	if grupo == "europa":
		return "europa_generica"
	return "global_generico"


static func ilustracao_regiao(grupo: String, lugar: String) -> Texture2D:
	var mapa: Dictionary = manifesto().get("regions", {})
	var chave := chave_regiao(grupo, lugar)
	if not mapa.has(chave):
		chave = "global_generico"
	return textura(str(mapa.get(chave, mapa.get("global_generico", ""))))


static func proposta_pet(raca: String) -> Dictionary:
	return PROPOSTAS_PET.get(raca, {})


static func geometria_contato(aparencia: Dictionary) -> String:
	var geo: Dictionary = manifesto_piloto().get("geometry", {})
	if str(aparencia.get("sexo", "")) != str(geo.get("sexo", "m")):
		_registrar("piloto exige sexo masculino")
		return ""
	if str(aparencia.get("corpo", "")) != str(geo.get("corpo", "musculoso")):
		_registrar("geometria fora do piloto: " + str(aparencia.get("corpo", "")))
		return ""
	if str(aparencia.get("altura", "")) != str(geo.get("altura", "alto")):
		_registrar("altura fora do piloto: " + str(aparencia.get("altura", "")))
		return ""
	if str(aparencia.get("peca", "")) != str(geo.get("peca", "moletom")):
		_registrar("roupa sem pose de contato: " + str(aparencia.get("peca", "")))
		return ""
	var cores: Array = aparencia.get("cores_personalizadas", [])
	if not cores.is_empty():
		_registrar("recoloração sem máscara aprovada")
		return ""
	if str(aparencia.get("cabelo", "")) != "curto":
		_registrar("cabelo sem pose de contato validada: " + str(aparencia.get("cabelo", "")))
		return ""
	if bool(aparencia.get("oculos", false)):
		_registrar("óculos sem pose de contato validada")
		return ""
	var estilo := str(aparencia.get("barba_estilo", "nenhuma"))
	if not bool(aparencia.get("barba", false)) or estilo != "longa":
		_registrar("piloto exige barba longa")
		return ""
	if not CatalogoPaper.combinacao_pronta(aparencia):
		_registrar("paper doll incompleto")
		return ""
	return PILOTO


static func clipe_contato(pet: Dictionary) -> String:
	if pet.is_empty():
		return ""
	var tipo := str(pet.get("tipo", ""))
	var raca := str(pet.get("raca", ""))
	if tipo == "peixe" or raca == "peixe":
		return "aquario"
	if raca == "pug":
		return "pug"
	if raca == "laranja":
		return "gato"
	_registrar("raça sem pose de contato calibrada: " + raca)
	return ""


static func quadro_pose(geo: String, quadro: String) -> Dictionary:
	if geo != PILOTO:
		return {}
	var quadros: Dictionary = manifesto_piloto().get("frames", {})
	return quadros.get(quadro, {})


static func clipe(nome: String) -> Dictionary:
	var clips: Dictionary = manifesto_piloto().get("clips", {})
	if clips.has(nome):
		return clips[nome]
	var poses: Dictionary = manifesto().get("poses", {})
	var antigos: Dictionary = poses.get("clips", {})
	return antigos.get(nome, {})


static func junta_cabeca(_sexo: String) -> Vector2:
	var ponto: Array = manifesto_piloto().get("front_neck_unshifted", [64, 77])
	return Vector2(float(ponto[0]), float(ponto[1]))


static func cabeca_pet(raca: String, quadro: int, espelhado: bool) -> Vector2:
	var chave := "peixinho" if raca == "peixe" else raca
	var pets: Dictionary = ancoras_piloto().get("pets", {})
	if raca == "peixe":
		return Vector2(64, 56)
	var dados: Dictionary = pets.get(chave, {})
	var frames: Array = dados.get("frames", [])
	if frames.is_empty():
		var antigo: Vector2 = CABECA_PET.get(raca, Vector2(50, 50))
		return ContatoPalcoV21B.crown(antigo, espelhado)
	var i := clampi(quadro, 0, frames.size() - 1)
	var ponto: Array = frames[i].get("head", [50, 50])
	return ContatoPalcoV21B.crown(Vector2(float(ponto[0]), float(ponto[1])), espelhado)


static func quadro_contato(clipe_nome: String) -> String:
	var clip := clipe(clipe_nome)
	return str(clip.get("hold", ""))


static func pet_compativel_piloto(pet: Dictionary) -> bool:
	if pet.is_empty():
		return false
	return str(pet.get("raca", "")) in RACAS_PILOTO


static func limpar_diagnostico() -> void:
	indisponibilidades.clear()


static func registrar(texto: String) -> void:
	_registrar(texto)


static func _registrar(texto: String) -> void:
	if texto not in indisponibilidades:
		indisponibilidades.append(texto)


static func _slug(nome: String) -> String:
	var mapa := {
		"São Paulo": "sao_paulo",
		"Rio de Janeiro": "rio_de_janeiro",
		"Minas Gerais": "minas_gerais",
		"Paraná": "parana",
		"Santa Catarina": "santa_catarina",
		"Rio Grande do Sul": "rio_grande_do_sul",
		"Distrito Federal": "distrito_federal",
		"Pernambuco": "pernambuco",
		"Paraíba": "paraiba",
		"Ceará": "ceara",
		"Bahia": "bahia",
		"Amazonas": "amazonas",
	}
	return str(mapa.get(nome, "global_generico"))
