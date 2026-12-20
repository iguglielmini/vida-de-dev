class_name ValidacaoNovoJogo
extends RefCounted
## Validação do Novo Jogo. Não cria partida e não grava save.
## O popup só apresenta o título e a mensagem daqui.

const MSG_NOME_DEV := "Todo dev precisa de um nome, até no Slack."
const MSG_NOME_PET := "Nem seu pet merece uma variável sem nome."
const MSG_ORIGEM := "Escolha como você entrou nesse universo de bugs e reuniões."
const MSG_REGIAO := "Escolha onde sua carreira vai começar."
const TITULO_NOME_DEV := "Opa, Dev!"
const TITULO_NOME_PET := "Seu companheiro precisa de um nome!"
const TITULO_ORIGEM := "Toda carreira tem um começo!"
const TITULO_REGIAO := "Onde vamos fazer deploy?"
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


static func origem_valida(origem: String) -> bool:
	return origem in Catalogo.ORIGENS


static func regiao_valida(grupo: String, lugar_nome: String) -> bool:
	if not Catalogo.REGIOES.has(grupo):
		return false
	for item in Catalogo.REGIOES[grupo]["lugares"]:
		if str(item["nome"]) == lugar_nome:
			return true
	return false


static func erros(escolhas: Dictionary) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var personagem: Dictionary = escolhas.get("personagem", {})
	if not nome_dev_valido(str(personagem.get("nome", ""))):
		lista.append(_erro("nome_dev", 0, TITULO_NOME_DEV, MSG_NOME_DEV))
	var pet: Dictionary = escolhas.get("pet", {})
	if not nome_pet_valido(pet):
		lista.append(_erro("nome_pet", 1, TITULO_NOME_PET, MSG_NOME_PET))
	if not origem_valida(str(escolhas.get("origem", ""))):
		lista.append(_erro("origem", 2, TITULO_ORIGEM, MSG_ORIGEM))
	if not regiao_valida(str(escolhas.get("regiao_grupo", "")), str(escolhas.get("regiao_lugar", ""))):
		lista.append(_erro("regiao", 3, TITULO_REGIAO, MSG_REGIAO))
	return lista


static func pode_avancar(escolhas: Dictionary, etapa: int) -> bool:
	for erro in erros(escolhas):
		if int(erro["etapa"]) <= etapa:
			return false
	return true


static func pode_comecar(escolhas: Dictionary) -> bool:
	return erros(escolhas).is_empty()


static func primeiro_erro_ate(escolhas: Dictionary, etapa: int) -> Dictionary:
	for erro in erros(escolhas):
		if int(erro["etapa"]) <= etapa:
			return erro
	return {}


static func _erro(campo: String, etapa: int, titulo: String, mensagem: String) -> Dictionary:
	return {
		"campo": campo,
		"etapa": etapa,
		"titulo": titulo,
		"mensagem": mensagem,
		"tipo": "erro",
	}
