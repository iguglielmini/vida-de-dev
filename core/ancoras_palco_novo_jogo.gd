class_name AncorasPalcoNovoJogo
extends RefCounted
## Âncoras do palco do Novo Jogo. Coordenadas da arte do estúdio, convertidas para a vitrine.
## Não desenha e não altera save.

const PES_DEV := Vector2(64, 244)
const PES_PET := Vector2(64, 104)
const LARGURA_DEV := 128.0
const LARGURA_PET := 128.0
## Distância entre os pés do par. Cabe na plataforma e mantém o pet perto do dev.
const VAO_PAR := 56.0


static func ponto_arte(stage: Dictionary, chave: String, padrao: Array) -> Vector2:
	var par: Array = stage.get(chave, padrao)
	return Vector2(float(par[0]), float(par[1]))


static func para_ui(ponto: Vector2, origem_estudio: Vector2, escala: Vector2) -> Vector2:
	return origem_estudio + Vector2(ponto.x * escala.x, ponto.y * escala.y)


static func origem_estudio(chao_ui: Vector2, piso_arte: Vector2, escala: Vector2) -> Vector2:
	return Vector2(
		chao_ui.x - piso_arte.x * escala.x,
		chao_ui.y - piso_arte.y * escala.y
	)


static func mapa(stage: Dictionary, origem_estudio: Vector2, escala: Vector2, com_pet: bool) -> Dictionary:
	var piso := ponto_arte(stage, "floor_anchor", [155, 245])
	var cafe := ponto_arte(stage, "coffee_emitter", [83, 144])
	var estrela := ponto_arte(stage, "star_emitter", [279, 120])
	var holofote := Vector2(piso.x, 0.0)
	var chao := para_ui(piso, origem_estudio, escala)
	var centro := Vector2(chao.x, chao.y)
	var pe_dev := centro
	var pe_pet := centro
	if com_pet:
		pe_dev = Vector2(centro.x - VAO_PAR * 0.5, chao.y)
		pe_pet = Vector2(centro.x + VAO_PAR * 0.5, chao.y)
	return {
		"centro_palco": centro,
		"chao_palco": chao,
		"centro_holofote": para_ui(holofote, origem_estudio, escala),
		"posicao_personagem": pe_dev - PES_DEV,
		"posicao_pet": pe_pet - PES_PET,
		"pe_personagem": pe_dev,
		"pe_pet": pe_pet,
		"origem_fumaca_cafe": para_ui(cafe, origem_estudio, escala),
		"origem_brilho": para_ui(estrela, origem_estudio, escala),
	}
