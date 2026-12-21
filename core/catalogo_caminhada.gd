class_name CatalogoCaminhada
extends RefCounted
## Resolvedor único da caminhada candidata. Tenta V3A e depois V3B.1.
## Não troca a aparência do jogador por outro preset.

const DIRECOES: Array[String] = ["frente", "costas", "direita", "esquerda"]
const QUADROS := 4
const CADENCIA := 0.21


static func preset_de(aparencia: Dictionary) -> String:
	var v3a := CatalogoCaminhadaV3A.preset_de(aparencia)
	if v3a != "":
		return v3a
	return CatalogoCaminhadaV3B.preset_de(aparencia)


static func familia(preset: String) -> String:
	if CatalogoCaminhadaV3A.PRESETS.has(preset):
		return "v3a"
	if preset == CatalogoCaminhadaV3B.PRESET:
		return "v3b"
	return ""


static func velocidade(direcao: String) -> float:
	return CatalogoCaminhadaV3A.velocidade(direcao)


static func direcao_do_vetor(vetor: Vector2) -> String:
	return CatalogoCaminhadaV3A.direcao_do_vetor(vetor)


static func avancar_fase(fase: float, distancia: float, vel: float) -> float:
	return CatalogoCaminhadaV3A.avancar_fase(fase, distancia, vel)


static func quadro_de_fase(fase: float, reduzir: bool) -> int:
	return CatalogoCaminhadaV3A.quadro_de_fase(fase, reduzir)


static func tem_repouso_direcional(preset: String) -> bool:
	return familia(preset) == "v3b"


static func tem_alcance(preset: String) -> bool:
	return familia(preset) == "v3b"


static func limitacao(aparencia: Dictionary) -> String:
	if preset_de(aparencia) != "":
		return ""
	return "aparência sem pose de caminhada: %s/%s/%s/%s/%s" % [
		str(aparencia.get("sexo", "")),
		str(aparencia.get("corpo", "")),
		str(aparencia.get("altura", "")),
		str(aparencia.get("peca", "")),
		str(aparencia.get("cabelo", "")),
	]
