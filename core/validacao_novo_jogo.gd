class_name ValidacaoNovoJogo
extends RefCounted
## Validação de nomes do Novo Jogo. Não cria partida e não grava save.

const MSG_NOME_DEV := "Todo dev precisa de um nome. Até no Slack."
const MSG_NOME_PET := "Seu companheiro de carreira também merece um nome!"
const PLACEHOLDERS := ["Dev", "Como te chamam no Slack", "Ex.: Nemo", "Ex.: Bug", "Ex.: Deploy"]


static func nome_limpo(texto: String) -> String:
	return texto.strip_edges()


static func nome_dev_valido(texto: String) -> bool:
	var nome := nome_limpo(texto)
	if nome.is_empty():
		return false
	if nome in PLACEHOLDERS:
		return false
	return true


static func nome_pet_valido(pet: Dictionary) -> bool:
	if pet.is_empty():
		return true
	var nome := nome_limpo(str(pet.get("nome", "")))
	if nome.is_empty():
		return false
	if nome in PLACEHOLDERS:
		return false
	return true


static func erros(escolhas: Dictionary) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var personagem: Dictionary = escolhas.get("personagem", {})
	if not nome_dev_valido(str(personagem.get("nome", ""))):
		lista.append({"campo": "nome_dev", "etapa": 0, "mensagem": MSG_NOME_DEV})
	var pet: Dictionary = escolhas.get("pet", {})
	if not nome_pet_valido(pet):
		lista.append({"campo": "nome_pet", "etapa": 1, "mensagem": MSG_NOME_PET})
	return lista


static func pode_avancar(escolhas: Dictionary, etapa: int) -> bool:
	for erro in erros(escolhas):
		if int(erro["etapa"]) <= etapa:
			return false
	return true


static func pode_comecar(escolhas: Dictionary) -> bool:
	return erros(escolhas).is_empty()
