class_name StatusCandidaturaV4
extends RefCounted
## Apresentação das candidaturas no Linkadão V4. Só lê o estado real do ProcessoSeletivo
## e da Contratacao: não muda etapa, não cria histórico, não usa o RNG da simulação.
## Os quatro grupos são visuais. Etapa fora deles mostra o rótulo real com cor neutra.
## Copy em data/linkadao/frases_candidaturas_v4.json.

const ARQUIVO := "res://data/linkadao/frases_candidaturas_v4.json"
const GRUPOS := ["aguardando", "proxima_etapa", "nao_selecionado", "contratado"]
## Etapa real → grupo visual. Proposta NÃO é contratado. Sem resposta (ghosting) não é
## rejeição: fica em aguardando. Expirou, faltou, proposta recusada/expirada e encerrada
## não se encaixam nos quatro grupos e ficam neutras com o rótulo real.
const GRUPO_DA_ETAPA := {
	"enviada": "aguardando",
	"sem_resposta": "aguardando",
	"teste": "proxima_etapa",
	"aprovada": "proxima_etapa",
	"entrevista": "proxima_etapa",
	"proposta": "proxima_etapa",
	"reprovada": "nao_selecionado",
	"contratada": "contratado",
}
## Frase contextual só quando a etapa real comprova o evento.
const CONTEXTO_DA_ETAPA := {
	"teste": "teste_tecnico",
	"entrevista": "entrevista",
	"proposta": "proposta",
}
const COR_NEUTRA := Color("#C3BBD0")

static var _dados: Dictionary = {}


static func dados() -> Dictionary:
	if _dados.is_empty():
		var texto := FileAccess.get_file_as_string(ARQUIVO)
		var lido = JSON.parse_string(texto) if not texto.is_empty() else null
		_dados = lido if lido is Dictionary else {"grupos": {}, "contextuais": {}}
	return _dados


static func grupo(etapa: String) -> String:
	return str(GRUPO_DA_ETAPA.get(etapa, ""))


static func rotulo_grupo(g: String) -> String:
	return str(dados().get("grupos", {}).get(g, {}).get("rotulo", "Outros"))


static func cor(g: String) -> Color:
	var hexa := str(dados().get("grupos", {}).get(g, {}).get("cor", ""))
	return Color(hexa) if Color.html_is_valid(hexa) else COR_NEUTRA


static func glifo(g: String) -> String:
	return str(dados().get("grupos", {}).get(g, {}).get("glifo", "prancheta"))


## Rótulo objetivo: o nome real da etapa no jogo (Teste técnico, Entrevista marcada...).
static func rotulo_etapa(etapa: String) -> String:
	return CatalogoLinkadao.texto("etapas." + etapa, etapa)


## Frase estável: mesma candidatura + mesmo grupo + mesmo evento real = mesma frase,
## ao rerenderizar, reabrir ou carregar o save. Hash próprio, nunca o RNG da partida.
static func frase(c: Dictionary) -> String:
	var etapa := str(c.get("etapa", ""))
	var g := grupo(etapa)
	var lista: Array = []
	var chave_contexto := str(CONTEXTO_DA_ETAPA.get(etapa, ""))
	if chave_contexto != "":
		lista = dados().get("contextuais", {}).get(chave_contexto, [])
	if lista.is_empty() and g != "":
		lista = dados().get("grupos", {}).get(g, {}).get("frases", [])
	if lista.is_empty():
		return ""
	var semente := "%s|%s|%s" % [str(c.get("id", "")), g, evento(c)]
	return str(lista[posmod(semente.hash(), lista.size())])


## Identificador do evento real que levou à etapa atual (etapa + dia em que ela mudou).
static func evento(c: Dictionary) -> String:
	return "%s@%d" % [str(c.get("etapa", "")), int(c.get("dia_resultado", c.get("dia_envio", 0)))]


## Data honesta para o card: atualização real se existir; senão, a data do envio rotulada.
static func data(c: Dictionary) -> Dictionary:
	var resultado := int(c.get("dia_resultado", 0))
	if resultado > 0:
		return {"rotulo": "Atualizada", "dia": resultado}
	if c.has("dia_envio"):
		return {"rotulo": "Candidatura", "dia": int(c["dia_envio"])}
	return {}


## Linhas de histórico montadas só com campos que existem na candidatura salva.
## Não há log de eventos persistido; a lacuna é declarada em vez de inventada.
static func historico(s: GameState, c: Dictionary) -> Array:
	var linhas: Array = []
	if c.has("dia_envio"):
		linhas.append("Candidatura enviada em %s." % GameClock.formatar_data_curta(int(c["dia_envio"])))
	if c.has("acertos"):
		var total := int(ProcessoSeletivo.PERGUNTAS.get(str(c.get("nivel", "junior")), 5))
		linhas.append("Teste técnico: %d de %d acertos." % [int(c["acertos"]), total])
	elif str(c.get("etapa", "")) == "teste" and int(c.get("prazo", 0)) > 0:
		var prazo := int(c["prazo"])
		linhas.append("Teste técnico disponível até %s, %s." % [
			GameClock.formatar_data_curta(ProcessoSeletivo.dia_de(prazo)),
			GameClock.formatar_hora(prazo % ProcessoSeletivo.MINUTOS_POR_DIA)])
	if c.has("entrevista_em"):
		var em := int(c["entrevista_em"])
		var texto := "Entrevista em %s, %s." % [GameClock.formatar_data_curta(ProcessoSeletivo.dia_de(em)), GameClock.formatar_hora(em % ProcessoSeletivo.MINUTOS_POR_DIA)]
		if bool(c.get("remarcada", false)):
			texto += " Remarcada uma vez."
		linhas.append(texto)
	var d := data(c)
	if not d.is_empty() and str(d["rotulo"]) == "Atualizada":
		linhas.append("Última atualização em %s." % GameClock.formatar_data_curta(int(d["dia"])))
	return linhas
