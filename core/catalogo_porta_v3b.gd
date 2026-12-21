class_name CatalogoPortaV3B
extends RefCounted
## Porta modular candidata da quitinete. Batente fixo e sete quadros da folha.

const MANIFESTO := "res://assets/art/moradias/v1/porta_v3b/manifesto.json"
const RAIZ := "assets/art/moradias/v1/porta_v3b/"
const ESTRUTURA := "assets/art/moradias/v1/estrutura/quitinete_v3b.png"
const ESTRUTURA_ROLLBACK := "assets/art/moradias/v1/estrutura/quitinete.png"
const QUADROS := 7
const DURACAO_QUADRO := 0.11
const BATENTE_FONTE := Vector2(864, 32)
const BATENTE_TAM := Vector2(138, 330)
const FOLHA_TAM := Vector2(107, 284)
const FOLHA_OFFSET := Vector2(17, 18)
const ALTURA_LIVRE_DEMO := 234.0

static var _manifesto: Dictionary = {}


static func manifesto() -> Dictionary:
	if _manifesto.is_empty():
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFESTO))
		if typeof(lido) == TYPE_DICTIONARY:
			_manifesto = lido
	return _manifesto


static func caminho_folha(quadro: int) -> String:
	return RAIZ + "%02d.png" % clampi(quadro, 0, QUADROS - 1)


static func caminho_batente() -> String:
	return RAIZ + "batente.png"


static func posicao_batente() -> Vector2:
	return CatalogoMoradiasV1.para_palco(BATENTE_FONTE)


static func tamanho_batente() -> Vector2:
	return CatalogoMoradiasV1.tamanho_palco(BATENTE_TAM)


static func posicao_folha() -> Vector2:
	return posicao_batente() + CatalogoMoradiasV1.tamanho_palco(FOLHA_OFFSET)


static func tamanho_folha() -> Vector2:
	return CatalogoMoradiasV1.tamanho_palco(FOLHA_TAM)


static func altura_livre() -> float:
	return tamanho_folha().y


static func cabe_personagem(altura_visual: float) -> bool:
	return altura_visual > 0.0 and altura_visual <= altura_livre() + 1.0


## Altura visual aproximada no palco. Médio ~227 px; baixo −14; alto +14.
static func altura_visual(aparencia: Dictionary) -> float:
	match str(aparencia.get("altura", "medio")):
		"baixo":
			return 213.0
		"alto":
			return 241.0
		_:
			return 227.0


static func passagem_liberada(aparencia: Dictionary) -> bool:
	return cabe_personagem(altura_visual(aparencia))
