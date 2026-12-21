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
	if CatalogoCaminhadaV3B.presets().has(preset):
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
	return "aparência sem pose de caminhada: %s/%s/%s/%s/%s. Diferente do preset V3B.1 em: %s" % [
		str(aparencia.get("sexo", "")),
		str(aparencia.get("corpo", "")),
		str(aparencia.get("altura", "")),
		str(aparencia.get("peca", "")),
		str(aparencia.get("cabelo", "")),
		", ".join(diferencas_v3b(aparencia)),
	]


## O que impede a aparência de usar a caminhada V3B.1 (barba longa e óculos).
## Diagnóstico para decidir qual arte produzir; não muda nenhuma regra.
static func diferencas_v3b(aparencia: Dictionary) -> PackedStringArray:
	var exigido := {"sexo": "m", "corpo": "medio", "altura": "medio", "peca": "camiseta", "cabelo": "curto", "barba_estilo": "longa"}
	var faltas := PackedStringArray()
	for campo in exigido:
		if str(aparencia.get(campo, "")) != str(exigido[campo]):
			faltas.append("%s=%s (precisa %s)" % [campo, str(aparencia.get(campo, "")), exigido[campo]])
	if not bool(aparencia.get("oculos", false)):
		faltas.append("oculos=false (precisa true)")
	var cores: Variant = aparencia.get("cores_personalizadas", [])
	if cores is Array and not (cores as Array).is_empty():
		faltas.append("cores_personalizadas=%s (precisa Pintada)" % str(cores))
	return faltas
