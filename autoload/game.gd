extends Node
## Dono do estado da partida em andamento. Faz o relógio andar e salva.
## As cenas só leem Game.state e escutam os sinais.

signal tempo_mudou(state: GameState)
signal evento(nome: String)

var state: GameState
var rodando := false   # o relógio só anda quando uma cena de jogo liga isso
var pet_dormindo := false # estado visual da casa; não entra no save
var teste_candidatura := "" # candidatura do teste técnico que vai ser feito agora
var entrevista_candidatura := "" # candidatura da entrevista que vai acontecer agora
var chegada_pendente := false # cinematográfica da quitinete; não entra no save
var retorno_celular: Dictionary = {} # Entrevista V2: reabrir o Linkadão na volta para casa; não entra no save

var _minutos_acumulados := 0.0
var _saindo := false


func _ready() -> void:
	# Fechar a janela passa pela animação de desligar em vez de cortar na hora.
	get_tree().set_auto_accept_quit(false)
	_instalar_convites.call_deferred()


## Partida com as escolhas padrão. Serve para rodar uma cena direto no editor (F6).
func novo_jogo() -> void:
	comecar_partida({"pet": {"tipo": "cachorro", "raca": "caramelo", "nome": ""}})


## Cria a partida com as escolhas do Novo jogo e já salva.
func comecar_partida(escolhas: Dictionary) -> void:
	state = Simulation.nova_partida(escolhas)
	_minutos_acumulados = 0.0
	chegada_pendente = true
	retorno_celular = {}
	salvar()


func continuar() -> bool:
	var dados := SaveSystem.ler()
	if dados.is_empty():
		return false
	state = GameState.from_dict(dados)
	_minutos_acumulados = 0.0
	chegada_pendente = false
	retorno_celular = {}
	var eventos := Banco.atualizar(state)
	if not eventos.is_empty():
		salvar()
		_emitir(eventos)
	return true


func salvar() -> void:
	if state != null:
		SaveSystem.escrever(state.to_dict())


## Como salvar(), mas diz se o arquivo foi gravado. Usado onde a falha precisa aparecer.
func salvar_ok() -> bool:
	return state != null and SaveSystem.escrever(state.to_dict()) == OK


# ---------- Progressão (ADR 0015) ----------
# A interface chama estas funções; elas chamam Progressao e só confirmam depois de gravar.
# Se a gravação falhar, a mudança é desfeita em memória e a função devolve false: nada
# aparece como feito sem estar no save.

func atribuir_ponto(id: String, pool: String, operacao: String) -> bool:
	if state == null:
		return false
	var antes := state.progressao.duplicate(true)
	if not Progressao.atribuir(state, id, pool, operacao):
		return false
	if not salvar_ok():
		state.progressao = antes
		return false
	_emitir(["progressao"])
	return true


func comecar_carreira() -> bool:
	if state == null:
		return false
	var antes := state.progressao.duplicate(true)
	if not Progressao.comecar_carreira(state):
		return false
	if not salvar_ok():
		state.progressao = antes
		return false
	_emitir(["progressao", "carreira_comecou"])
	return true


## Fonte de XP do jogo. Nenhuma atividade chama isto ainda: os valores de estudo e
## trabalho serão definidos nos ADRs 0018 e 0019. Devolve o resultado de Progressao.
func conceder_xp(quantidade: int, evento: String) -> Dictionary:
	if state == null:
		return {"ok": false, "motivo": "sem_partida"}
	var antes := state.progressao.duplicate(true)
	var r := Progressao.conceder_xp(state, quantidade, evento)
	if not r["ok"]:
		return r
	if not salvar_ok():
		state.progressao = antes
		return {"ok": false, "motivo": "falha_ao_salvar"}
	var eventos: Array[String] = ["progressao"]
	if int(r["niveis"]) > 0:
		eventos.append("level_up")
	_emitir(eventos)
	return r


func dormir() -> void:
	var eventos := Simulation.dormir(state)
	if Consequencias.encerrado(state):
		rodando = false
	salvar()
	_emitir(eventos)
	tempo_mudou.emit(state)


func cuidar_saude(acao: String) -> bool:
	var eventos := Consequencias.cuidar(state, acao)
	if eventos.is_empty():
		return false
	if Consequencias.encerrado(state):
		rodando = false
	salvar()
	_emitir(eventos)
	tempo_mudou.emit(state)
	return true


func aposentar() -> bool:
	var eventos := Consequencias.aposentar(state)
	if eventos.is_empty():
		return false
	rodando = false
	salvar()
	_emitir(eventos)
	tempo_mudou.emit(state)
	return true


func responder_proposta(id: String, aceitar: bool) -> bool:
	var eventos := Contratacao.aceitar(state, id) if aceitar else Contratacao.recusar(state, id)
	if eventos.is_empty():
		return false
	salvar()
	_emitir(eventos)
	tempo_mudou.emit(state)
	return true


func pagar_conta(id: String) -> bool:
	var eventos := Banco.pagar_conta(state, id)
	if eventos.is_empty():
		return false
	salvar()
	_emitir(eventos)
	tempo_mudou.emit(state)
	return true


func _process(delta: float) -> void:
	if not rodando or state == null:
		return
	_minutos_acumulados += delta * GameClock.MINUTOS_POR_SEGUNDO
	var minutos := int(_minutos_acumulados)
	if minutos == 0:
		return
	_minutos_acumulados -= minutos
	var eventos := Simulation.avancar_tempo(state, minutos, pet_dormindo)
	if eventos.has("trabalho_atualizado") or eventos.has("banco_atualizado"):
		salvar()
	_emitir(eventos)
	tempo_mudou.emit(state)


func _emitir(eventos: Array[String]) -> void:
	for nome in eventos:
		evento.emit(nome)


## Salva e sai com a animação de desligar o computador.
func sair_do_jogo() -> void:
	if _saindo:
		return
	_saindo = true
	salvar()
	var efeito := EfeitoDesligar.new()
	get_tree().root.add_child(efeito)
	efeito.desligar()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		salvar() # o celular mandou o app para segundo plano
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		sair_do_jogo()


func acao_trabalho(acao: String, valor: int = 0) -> bool:
	return _resultado_trabalho(Trabalho.agir(state, acao, valor))


func viajar(modo: String, volta: bool = false) -> bool:
	return _resultado_trabalho(Trabalho.viajar(state, modo, volta))


func comprar_veiculo(modo: String) -> bool:
	return _resultado_trabalho(Transporte.comprar(state, modo))


func _resultado_trabalho(eventos: Array[String]) -> bool:
	if eventos.is_empty():
		return false
	eventos.append_array(Trabalho.atualizar(state))
	salvar()
	_emitir(eventos)
	tempo_mudou.emit(state)
	return true


func _instalar_convites() -> void:
	var convite: CanvasLayer = load("res://ui/convite_daily.gd").new()
	convite.name = "ConviteDaily"
	add_child(convite)
