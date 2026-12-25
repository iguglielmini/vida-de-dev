extends Node
## Dono do estado da partida em andamento. Faz o relógio andar e salva.
## As cenas só leem Game.state e escutam os sinais.
## Velocidade e motivos de pausa ficam aqui: uma cena não retoma o relógio
## enquanto outro motivo ainda pede o tempo parado.

signal tempo_mudou(state: GameState)
signal evento(nome: String)
signal controle_temporal_mudou

const TIPO_MANUAL := "manual"
const TIPO_AUTOMATICA := "automatica"
const MOTIVO_MANUAL := "manual"
const MOTIVO_INTRODUCAO := "introducao"
const MOTIVO_GATE := "gate"
const MOTIVO_FIM_DO_DIA := "fim_do_dia"
const MOTIVO_DAILY := "daily"
const MOTIVO_EXPEDIENTE := "expediente"
const MOTIVO_ENTREVISTA := "entrevista"
const MOTIVO_TESTE := "teste"
const MOTIVO_TRABALHO := "trabalho"
## Videochamada V3: reunião do expediente aberta na tela (onboarding, conversa, call).
## A daily já congela pelo motivo "daily"; a tela do expediente pede e libera este.
const MOTIVO_REUNIAO := "reuniao"
## DevLab (ADR 0019): relógio parado enquanto o DevLab está aberto; só a confirmação
## de um desafio consome tempo.
const MOTIVO_ESTUDO := "estudo"

var state: GameState
var rodando := false   # a cena de jogo autoriza o relógio; pausas entram pelos motivos
var pet_dormindo := false # estado visual da casa; não entra no save
var teste_candidatura := "" # candidatura do teste técnico que vai ser feito agora
var entrevista_candidatura := "" # candidatura da entrevista que vai acontecer agora
var chegada_pendente := false # cinematográfica da quitinete; não entra no save
var retorno_celular: Dictionary = {} # Entrevista V2: reabrir o Linkadão na volta para casa; não entra no save
var velocidade_id := GameClock.VELOCIDADE_NORMAL

var _minutos_acumulados := 0.0
var _saindo := false
var _motivos: Dictionary = {} # motivo -> tipo


func _ready() -> void:
	# Fechar a janela passa pela animação de desligar em vez de cortar na hora.
	get_tree().set_auto_accept_quit(false)
	velocidade_id = GameClock.velocidade_valida(Settings.velocidade_tempo)
	_instalar_convites.call_deferred()


## Partida com as escolhas padrão. Serve para rodar uma cena direto no editor (F6).
func novo_jogo() -> void:
	comecar_partida({"pet": {"tipo": "cachorro", "raca": "caramelo", "nome": ""}})


## Cria a partida com as escolhas do Novo jogo e já salva.
func comecar_partida(escolhas: Dictionary) -> void:
	state = Simulation.nova_partida(escolhas)
	_minutos_acumulados = 0.0
	_motivos.clear()
	chegada_pendente = true
	retorno_celular = {}
	salvar()


func continuar() -> bool:
	var dados := SaveSystem.ler()
	if dados.is_empty():
		return false
	state = GameState.from_dict(dados)
	_minutos_acumulados = 0.0
	_motivos.clear()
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


# ---------- Relógio e pausa (ADR 0024) ----------

func relogio_anda() -> bool:
	return rodando and _motivos.is_empty() and state != null


func pausa_manual() -> bool:
	for tipo in _motivos.values():
		if str(tipo) == TIPO_MANUAL:
			return true
	return false


func pausa_automatica() -> bool:
	return not _motivos.is_empty() and not pausa_manual()


func tem_motivo(motivo: String) -> bool:
	return _motivos.has(motivo)


func motivos_pausa() -> Array[String]:
	var lista: Array[String] = []
	for chave in _motivos.keys():
		lista.append(str(chave))
	lista.sort()
	return lista


func pausar(motivo: String, tipo: String) -> void:
	if motivo.is_empty():
		return
	var atual := str(_motivos.get(motivo, ""))
	if atual == tipo:
		return
	_motivos[motivo] = tipo
	controle_temporal_mudou.emit()


func retomar(motivo: String) -> void:
	if not _motivos.has(motivo):
		return
	_motivos.erase(motivo)
	controle_temporal_mudou.emit()


func limpar_pausas() -> void:
	if _motivos.is_empty():
		return
	_motivos.clear()
	controle_temporal_mudou.emit()


func definir_velocidade(id: String) -> void:
	if pausa_manual() or pausa_automatica():
		return
	var valida := GameClock.velocidade_valida(id)
	if valida == velocidade_id:
		return
	velocidade_id = valida
	Settings.set_velocidade_tempo(valida)
	controle_temporal_mudou.emit()


func minutos_acumulados() -> float:
	return _minutos_acumulados


func acao_bloqueada_pela_pausa() -> bool:
	return pausa_manual()


# ---------- Progressão (ADR 0015) ----------
# A interface chama estas funções; elas chamam Progressao e só confirmam depois de gravar.
# Se a gravação falhar, a mudança é desfeita em memória e a função devolve false: nada
# aparece como feito sem estar no save.

func atribuir_ponto(id: String, pool: String, operacao: String) -> bool:
	if state == null or acao_bloqueada_pela_pausa():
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
	if state == null or acao_bloqueada_pela_pausa():
		return false
	var antes := state.progressao.duplicate(true)
	if not Progressao.comecar_carreira(state):
		return false
	if not salvar_ok():
		state.progressao = antes
		return false
	_emitir(["progressao", "carreira_comecou"])
	return true


## Fonte de XP auxiliar (testes e efeitos pontuais). O trabalho credita pelo domínio
## Trabalho._pagar_xp. Estudo continua nos ADRs 0018 e 0019. Devolve o resultado de Progressao.
func conceder_xp(quantidade: int, evento: String) -> Dictionary:
	if state == null:
		return {"ok": false, "motivo": "sem_partida"}
	if acao_bloqueada_pela_pausa():
		return {"ok": false, "motivo": "pausado"}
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


# ---------- Estudos / DevLab (ADR 0019) ----------
# A UI pede; Estudos decide; o Game grava, desfaz se a gravação falhar e avança o relógio.

## Motivo para não abrir o DevLab agora, ou "".
func estudo_bloqueio() -> String:
	if state == null:
		return "Sem partida."
	if pausa_manual():
		return "O jogo está pausado."
	return Estudos.motivo_bloqueio(state)


## Abre o DevLab: congela o relógio. Devolve o motivo do bloqueio, ou "".
func estudo_abrir() -> String:
	var motivo := estudo_bloqueio()
	if motivo.is_empty():
		pausar(MOTIVO_ESTUDO, TIPO_AUTOMATICA)
	return motivo


## Fecha o DevLab: descarta tentativa aberta sem custo e libera o relógio.
func estudo_fechar() -> void:
	if state != null:
		var e := Estudos.estado(state)
		var ativa: Dictionary = e.get("ativa", {})
		if not ativa.is_empty():
			Estudos.cancelar(state, str(ativa.get("tentativa_id", "")))
			salvar()
	retomar(MOTIVO_ESTUDO)
	if state != null:
		_sincronizar_pausas_automaticas()


func estudo_iniciar(desafio_id: String) -> Dictionary:
	if state == null or pausa_manual():
		return {"ok": false, "motivo": "O jogo está pausado."}
	var antes: Dictionary = Estudos.estado(state).duplicate(true)
	var r := Estudos.iniciar(state, desafio_id)
	if not bool(r.get("ok", false)):
		return r
	if not salvar_ok():
		state.estudos = antes
		return {"ok": false, "motivo": "Não foi possível gravar. Tente de novo."}
	return r


func estudo_cancelar(tentativa_id: String) -> bool:
	if state == null or not Estudos.cancelar(state, tentativa_id):
		return false
	salvar()
	return true


## Confirma uma tentativa: aplica, grava (ou desfaz) e só então avança o relógio, parando
## no próximo evento obrigatório. Repetir o mesmo id devolve o mesmo resultado, sem custo.
func estudo_confirmar(tentativa_id: String, submission: Dictionary) -> Dictionary:
	if state == null or pausa_manual():
		return {"ok": false, "motivo": "O jogo está pausado."}
	var antes := {"estudos": Estudos.estado(state).duplicate(true), "progressao": state.progressao.duplicate(true), "energia": state.energia}
	var r := Estudos.aplicar(state, tentativa_id, submission.duplicate(true))
	if not bool(r.get("ok", false)) or bool(r.get("repetida", false)):
		return r
	if not salvar_ok():
		state.estudos = antes["estudos"]
		state.progressao = antes["progressao"]
		state.energia = int(antes["energia"])
		return {"ok": false, "motivo": "Não foi possível gravar. Tente de novo.", "falha_ao_salvar": true}
	var minutos := Estudos.minutos_ate_evento(state, int(r.get("minutos", 0)))
	var eventos: Array[String] = Simulation.avancar_tempo(state, minutos)
	eventos.append_array(Trabalho.atualizar(state))
	if int(r.get("xp", 0)) > 0:
		eventos.append("progressao")
	if int(r.get("niveis", 0)) > 0:
		eventos.append("level_up")
	eventos.append("estudo_aplicado")
	salvar()
	_sincronizar_pausas_automaticas()
	_emitir(eventos)
	tempo_mudou.emit(state)
	r["minutos_aplicados"] = minutos
	return r


func dormir() -> void:
	if acao_bloqueada_pela_pausa():
		return
	var eventos := Simulation.dormir(state)
	if Consequencias.encerrado(state):
		rodando = false
	retomar(MOTIVO_FIM_DO_DIA)
	salvar()
	_emitir(eventos)
	tempo_mudou.emit(state)


func cuidar_saude(acao: String) -> bool:
	if acao_bloqueada_pela_pausa():
		return false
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
	if acao_bloqueada_pela_pausa():
		return false
	var eventos := Consequencias.aposentar(state)
	if eventos.is_empty():
		return false
	rodando = false
	salvar()
	_emitir(eventos)
	tempo_mudou.emit(state)
	return true


func responder_proposta(id: String, aceitar: bool) -> bool:
	if acao_bloqueada_pela_pausa():
		return false
	var eventos := Contratacao.aceitar(state, id) if aceitar else Contratacao.recusar(state, id)
	if eventos.is_empty():
		return false
	salvar()
	_emitir(eventos)
	tempo_mudou.emit(state)
	return true


func pagar_conta(id: String) -> bool:
	if acao_bloqueada_pela_pausa():
		return false
	var eventos := Banco.pagar_conta(state, id)
	if eventos.is_empty():
		return false
	salvar()
	_emitir(eventos)
	tempo_mudou.emit(state)
	return true


func _process(delta: float) -> void:
	_sincronizar_pausas_automaticas()
	if not relogio_anda():
		return
	_minutos_acumulados += delta * GameClock.minutos_por_segundo(velocidade_id)
	var minutos := int(_minutos_acumulados)
	if minutos == 0:
		return
	_minutos_acumulados -= float(minutos)
	var eventos: Array[String] = []
	var processados := 0
	for _i in minutos:
		var passo := Simulation.avancar_tempo(state, 1, pet_dormindo)
		processados += 1
		for nome in passo:
			if not eventos.has(nome):
				eventos.append(nome)
		if _interrompeu(passo):
			# O minuto do evento entra. O restante espera a retomada, sem perder nem duplicar.
			_minutos_acumulados += float(minutos - processados)
			break
	_sincronizar_pausas_automaticas()
	if eventos.has("trabalho_atualizado") or eventos.has("banco_atualizado"):
		salvar()
	_emitir(eventos)
	tempo_mudou.emit(state)


func _interrompeu(eventos: Array[String]) -> bool:
	if eventos.has("fim_do_dia") or eventos.has("hora_trabalho") or eventos.has("fim_de_jogo"):
		return true
	return _daily_pendente()


func _sincronizar_pausas_automaticas() -> void:
	if state == null:
		return
	if _daily_pendente():
		pausar(MOTIVO_DAILY, TIPO_AUTOMATICA)
	else:
		retomar(MOTIVO_DAILY)
	# Expediente V2: enquanto a decisão de entrada estiver aberta o relógio fica congelado,
	# em qualquer cena (casa, celular, transição, expediente). Ver Trabalho.decisao_entrada_pendente.
	if Trabalho.decisao_entrada_pendente(state):
		pausar(MOTIVO_EXPEDIENTE, TIPO_AUTOMATICA)
	else:
		retomar(MOTIVO_EXPEDIENTE)


func _daily_pendente() -> bool:
	if state == null or state.emprego.is_empty():
		return false
	var j: Dictionary = state.trabalho.get("jornada", {})
	var a: Dictionary = j.get("agenda_daily", {})
	if not Trabalho.dia_util(state) or bool(j.get("fechada", false)):
		return false
	# Expediente V2, lote 3: o relógio também fica parado durante a reunião; só a resposta
	# da daily avança os 15 minutos combinados.
	if str(a.get("status", "")) == "em_andamento" and str(j.get("fase", "")) == "daily":
		return true
	return bool(a.get("alerta", false)) and str(a.get("status", "")) == "convocada"


func _emitir(eventos: Array[String]) -> void:
	for nome in eventos:
		if nome == "hora_trabalho":
			pausar(MOTIVO_EXPEDIENTE, TIPO_AUTOMATICA)
		elif nome == "fim_do_dia":
			pausar(MOTIVO_FIM_DO_DIA, TIPO_AUTOMATICA)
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
	if acao_bloqueada_pela_pausa() or (state != null and Progressao.gate_pendente(state)):
		return false
	var ok := _resultado_trabalho(Trabalho.agir(state, acao, valor))
	if ok:
		_sincronizar_pausas_automaticas()
	return ok


func viajar(modo: String, volta: bool = false) -> bool:
	if acao_bloqueada_pela_pausa() or (state != null and Progressao.gate_pendente(state)):
		return false
	var ok := _resultado_trabalho(Trabalho.viajar(state, modo, volta))
	if ok:
		_sincronizar_pausas_automaticas()
	return ok


func comprar_veiculo(modo: String) -> bool:
	if acao_bloqueada_pela_pausa():
		return false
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
	var toast: CanvasLayer = load("res://ui/toast_progresso.gd").new()
	toast.name = "ToastProgresso"
	add_child(toast)
