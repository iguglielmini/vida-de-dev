class_name DevLabSessao
extends RefCounted
## DevLab V1: máquina de estado de uma tentativa na tela (ociosa → ativa → pendente →
## concluída ou cancelada). Só a UI usa; o resultado autoritativo é recalculado pelo
## domínio (Estudos.aplicar) a partir da submission e do catálogo canônico.
var estado := "ociosa"
var desafio := {}
var tentativa := ""
var resultado := {}
var _melhor_xp := 0

func iniciar(d: Dictionary, atributo: int, energia: int, id_tentativa: String, melhor_xp: int, permitir_todas := false) -> bool:
	if estado in ["ativa","pendente"] or id_tentativa.is_empty():
		return false
	var c := DevLabRegras.custo(int(d.get("faixa",0)))
	if c.is_empty() or energia < int(c.energia) or (not permitir_todas and not DevLabRegras.habilitado(d,atributo)):
		return false
	desafio = d.duplicate(true)
	tentativa = id_tentativa
	_melhor_xp = melhor_xp
	resultado.clear()
	estado = "ativa"
	return true

func confirmar(submission: Dictionary) -> Dictionary:
	if estado != "ativa":
		return {"ok":false,"motivo":"Tentativa não está ativa."}
	var evaluated := DevLabRegras.avaliar(desafio,submission)
	if not evaluated.ok:
		return evaluated
	var award := DevLabRegras.recompensa(desafio,evaluated,_melhor_xp)
	resultado = evaluated.merged(award,true)
	resultado["desafio_id"] = desafio.id
	resultado["tentativa_id"] = tentativa
	resultado["area"] = desafio.area
	resultado["submission"] = submission.duplicate(true)
	resultado["catalog_versao"] = int(desafio.get("versao",1))
	estado = "pendente"
	return resultado.duplicate(true)

## Somente após persistência atômica pelo adaptador real. Falha deixa pendente
## e não permite reavaliar nem emitir nova premiação; retry usa o mesmo id.
func registrar_confirmacao(id_tentativa: String) -> bool:
	if estado != "pendente" or tentativa != id_tentativa:
		return false
	estado = "concluida"
	return true

func cancelar() -> bool:
	if estado != "ativa":
		return false
	estado = "cancelada"
	return true
