extends Control
## Expediente completo; interface lê o estado e envia comandos ao autoload.
var _computador: Control
var _videochamada: Control
var _titulo: Label
var _rodape: HBoxContainer
var _conteudo: VBoxContainer
var _scroll: ScrollContainer
var _hud: Label
var _local: Label
var _ambiente: Control
var _casa: Button
var _pausa: Button
var _pausado := false
var _chave := ""
var _confirmar_saida := false
var _reconstruindo := false

func _ready() -> void:
	if Game.state == null:
		Game.novo_jogo()
	if Consequencias.encerrado(Game.state):
		Transicao.ir_para.call_deferred("res://scenes/fim_de_jogo/fim_de_jogo.tscn")
		return
	if Progressao.gate_pendente(Game.state):
		Transicao.ir_para.call_deferred("res://scenes/casa/casa.tscn")
		return
	$Fundo.color = Paleta.FUNDO_TERMINAL
	Trabalho.preparar(Game.state)
	_titulo = Label.new()
	_titulo.text = str(Game.state.emprego.get("empresa", "Expediente"))
	_titulo.position = Vector2(12, 8)
	_titulo.size = Vector2(420, 36)
	_titulo.clip_text = true
	_titulo.add_theme_color_override("font_color", Paleta.AMARELO)
	_titulo.add_theme_font_size_override("font_size", 26)
	$Palco.add_child(_titulo)
	_hud = Label.new()
	_hud.position = Vector2(436, 8)
	_hud.size = Vector2(396, 36)
	_hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hud.add_theme_font_size_override("font_size", 16)
	$Palco.add_child(_hud)
	_ambiente = load("res://ui/ambiente_trabalho.gd").new()
	_ambiente.position = Vector2(12, 56)
	_ambiente.size = Vector2(236, 274)
	$Palco.add_child(_ambiente)
	_local = Label.new()
	_local.position = Vector2(20, 62)
	_local.size = Vector2(220, 40)
	_local.add_theme_font_size_override("font_size", 18)
	_local.add_theme_color_override("font_color", Paleta.PAPEL)
	$Palco.add_child(_local)
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(264, 56)
	_scroll.size = Vector2(568, 274)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	$Palco.add_child(_scroll)
	_conteudo = VBoxContainer.new()
	_conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_conteudo.add_theme_constant_override("separation", 6)
	_scroll.add_child(_conteudo)
	_computador = load("res://ui/computador_trabalho.gd").new()
	# Faixa 46–74 do palco fica reservada ao toast de XP/nível (área segura).
	_computador.position = Vector2(12, 76)
	_computador.size = Vector2(820, 258)
	_computador.agir.connect(_agir)
	$Palco.add_child(_computador)
	$Palco.move_child(_computador, $Palco.get_children().find(_scroll))
	var rodape := HBoxContainer.new()
	rodape.name = "Rodape"
	rodape.position = Vector2(12, 342)
	rodape.size = Vector2(820, 36)
	rodape.add_theme_constant_override("separation", 8)
	$Palco.add_child(rodape)
	_rodape = rodape
	_casa = _botao(rodape, "Voltar à casa", func(): Transicao.ir_para("res://scenes/casa/casa.tscn"))
	_botao(rodape, "Celular", _abrir_celular)
	_pausa = _botao(rodape, "Pausar", _alternar_pausa)
	_botao(rodape, "Salvar e menu", func():
		Game.salvar()
		Transicao.ir_para("res://scenes/menu/tela_inicial.tscn"))
	_estilo_rodape()
	# Videochamada V3: a reunião ocupa o palco inteiro (cabeçalho e rodapé próprios) e fica
	# por cima de tudo; o título, a HUD textual e o rodapé global somem enquanto ela está aberta.
	_videochamada = load("res://ui/videochamada_trabalho.gd").new()
	_videochamada.name = "Videochamada"
	_videochamada.position = Vector2.ZERO
	_videochamada.size = Vector2(844, 390)
	_videochamada.agir.connect(_agir)
	$Palco.add_child(_videochamada)
	Game.tempo_mudou.connect(_relogio)
	Game.evento.connect(_evento)
	Game.rodando = Game.state.minuto < GameClock.FIM_DIA
	# A pausa "expediente" é sincronizada pelo Game: continua enquanto a entrada não for decidida.
	_mostrar()
	_relogio(Game.state)
	Som.tocar_escritorio()
	if not Settings.reduzir_movimento:
		$Palco.modulate.a = 0
		create_tween().tween_property($Palco, "modulate:a", 1.0, 0.2)

func _exit_tree() -> void:
	Game.rodando = false
	Game.retomar(Game.MOTIVO_TRABALHO)
	Game.retomar(Game.MOTIVO_EXPEDIENTE)
	Game.retomar(Game.MOTIVO_REUNIAO)
	Som.parar_escritorio()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready() and not _pausado:
		_alternar_pausa()

func _alternar_pausa() -> void:
	_pausado = not _pausado
	if _pausado:
		Game.pausar(Game.MOTIVO_TRABALHO, Game.TIPO_MANUAL)
	else:
		Game.retomar(Game.MOTIVO_TRABALHO)
	Game.rodando = Game.state.minuto < GameClock.FIM_DIA
	_pausa.text = "Retomar" if _pausado else "Pausar"
	_mostrar()

func _relogio(s: GameState) -> void:
	_hud.text = "%s · %s · energia %d · estresse %d" % [GameClock.formatar_data_curta(s.dia), GameClock.formatar_hora(s.minuto), s.energia, s.estresse]
	var chave := str([s.trabalho.get("jornada", {}).get("fase", ""), s.dia, s.minuto >= int(Trabalho.horario(s)["inicio"]), s.minuto <= int(Trabalho.horario(s)["fim"]) - 90])
	if chave != _chave:
		_chave = chave
		_agendar()

func _evento(nome: String) -> void:
	if nome == "fim_de_jogo":
		Game.rodando = false
		Transicao.ir_para("res://scenes/fim_de_jogo/fim_de_jogo.tscn")
		return
	if nome in ["trabalho_atualizado", "veiculo_comprado", "dia_novo", "contratado", "demitido", "saude_atualizada"]:
		_agendar()
	if nome == "fim_do_dia":
		Game.rodando = false
		_agendar()

func _agendar() -> void:
	if not _reconstruindo:
		_reconstruindo = true
		_mostrar.call_deferred()

func _mostrar() -> void:
	_reconstruindo = false
	if not is_inside_tree():
		return
	for filho in _conteudo.get_children():
		_conteudo.remove_child(filho)
		filho.queue_free()
	Trabalho.preparar(Game.state)
	var s := Game.state
	var t := s.trabalho
	var j: Dictionary = t.get("jornada", {})
	var desktop: bool = j.get("iniciou", false) and not j.get("fechada", false)
	var conversa: bool = str(j.get("fase", "")) in ["daily", "justificativa", "onboarding", "interrupcao"]
	var quadro: bool = desktop and j.get("fase", "") in ["quadro", "desafio"] and not _pausado
	_computador.visible = desktop and not _pausado and not conversa
	_videochamada.visible = conversa and not _pausado and not s.emprego.is_empty()
	_isolar_reuniao(_videochamada.visible)
	_layout_quadro(quadro and str(j.get("fase", "")) == "quadro")
	if _videochamada.visible:
		_videochamada.atualizar()
	_ambiente.visible = (not desktop or conversa) and not _videochamada.visible
	_local.visible = _ambiente.visible and not bool(_ambiente.get("mostra_posto"))
	_scroll.visible = not quadro
	_scroll.position = Vector2(264, 56) if not desktop or conversa else Vector2(24, 86)
	_scroll.size = Vector2(568, 274) if not desktop or conversa else Vector2(796, 242)
	if desktop:
		_computador.atualizar()
	_ambiente.atualizar()
	_local.text = "EM TRÂNSITO" if j.get("fase", "") == "trajeto" else ("ESCRITÓRIO" if j.get("local", "casa") == "escritorio" else ("HOME OFFICE" if Trabalho.remoto(s) else "EM CASA"))
	_casa.disabled = not Trabalho.pode_dormir(s)
	if _pausado:
		_texto("Pausado", Paleta.AMARELO, 26)
		_texto("Seu chefe pode esperar. Retome quando quiser.")
		return
	if s.emprego.is_empty():
		_texto("Você ainda não tem emprego. Confira o Linkadão.")
		return
	if quadro or _videochamada.visible:
		_scroll.visible = not quadro and not _videochamada.visible
		return
	var h := Trabalho.horario(s)
	_texto("%s às %s · confiança %d/100" % [GameClock.formatar_hora(int(h["inicio"])), GameClock.formatar_hora(int(h["fim"])), int(t.get("confianca", 60))], Paleta.AZUL_FOCO)
	if not str(t.get("aviso", "")).is_empty():
		_texto(str(t["aviso"]), Paleta.AMARELO, 17)
	var fase := str(j.get("fase", "pronto"))
	if fase not in ["trajeto", "retorno", "concluido"] and not Trabalho.dia_util(s):
		_texto(AgendaTrabalho.descricao(s), Paleta.VERDE, 24)
		return
	match fase:
		"pronto":
			var abre := int(h["inicio"]) - Trabalho.JANELA_ENTRADA
			if Trabalho.remoto(s):
				_texto("O escritório fica a uma cadeira de distância.")
				_acao("Iniciar expediente", "iniciar", 0, not Trabalho.pode_iniciar(s))
				if s.minuto < abre:
					_texto("Pode entrar a partir das %s." % GameClock.formatar_hora(abre))
				elif s.minuto <= int(h["inicio"]):
					_texto("Entrando agora você chega no horário (até %s)." % GameClock.formatar_hora(int(h["inicio"])), Paleta.VERDE, 17)
			else:
				_texto("Escolha como ir ao escritório", Paleta.AMARELO, 24)
				_transportes(false)
				_acao("Pedir home office: 'vou receber o técnico da internet'", "home", 0,
					int(t.get("pedido_dia", 0)) == s.dia or s.minuto >= int(h["inicio"]))
			if Trabalho.decisao_entrada_pendente(s):
				_texto("Relógio parado enquanto você decide.", Paleta.CINZA_CLARO, 16)
				_acao("Agora não (o relógio volta a correr)", "adiar_entrada")
		"trajeto":
			_texto("Chegada prevista: %s" % GameClock.formatar_hora(int(j["chegada"])), Paleta.VERDE, 26)
			_texto("O relógio segue no trajeto. Você pode usar o celular ou avançar até a chegada.")
			_acao("Chegar ao destino ▶", "esperar")
		"aguardando":
			_texto("Chegou cedo. O café ainda está compilando.")
			_acao("Esperar o expediente ▶", "esperar")
		"justificativa":
			_texto("Precisamos conversar", Paleta.AMARELO, 26)
			_dialogo_chefe("Você não apareceu no horário combinado. O que aconteceu?")
			_texto("O chefe considera a resposta e o que aconteceu no trajeto. A conversa pode recuperar confiança ou piorar a situação.", Paleta.CINZA_CLARO, 17)
			_acao("Assumir o atraso e combinar um plano", "justificar", 0)
			_acao("Explicar que o motorista cancelou a corrida", "justificar", 1)
			_acao("Culpar o colega: ele não me chamou", "justificar", 2)
		"onboarding":
			_chefe()
			_texto("ONBOARDING · 30 min", Paleta.AMARELO, 24)
			_texto("Manual do time: reproduzir o bug → corrigir → testar → abrir PR → revisar → entregar. Qual evidência libera um PR?")
			_acao("Teste do caso corrigido e dos casos afetados", "onboarding", 0)
			_acao("Um 'confia' do autor", "onboarding", 1)
			_acao("Não prestar atenção · pular em 5 min", "onboarding", 2)
		"daily":
			_chefe()
			_texto("DAILY · só quinze minutinhos", Paleta.AMARELO, 24)
			_texto("%s: %s" % [Trabalho.colega(s)["nome"], Trabalho.colega(s)["fala"]])
			_acao("Informar progresso e plano do dia", "daily", 0)
			_acao("Pedir ajuda com os impedimentos", "daily", 1)
			_acao("Dizer que está quase pronto sem olhar o ticket", "daily", 2)
		"quadro":
			_quadro()
		"desafio":
			var d: Dictionary = j["desafio"]
			_texto("BLOCO DE TRABALHO · 90 min", Paleta.AMARELO, 22)
			_texto(str(d["pergunta"]), Paleta.PAPEL, 23)
			_texto("Escolha a solução. Acerto avança; erro gera retrabalho. Energia baixa? Faça uma pausa depois.", Paleta.CINZA_CLARO, 16)
			for i in d["opcoes"].size():
				_acao(str(d["opcoes"][i]), "responder", i)
		"interrupcao":
			_texto("%s chamou você" % Trabalho.colega(s)["nome"], Paleta.AMARELO, 24)
			_texto("'Uma call rapidinha?' A agenda acabou de abrir um buraco negro.")
			_acao("Ajudar agora · 30 min", "interrupcao", 0)
			_acao("Combinar outro horário · 5 min", "interrupcao", 1)
			_acao("Fingir que caiu a conexão", "interrupcao", 2)
		"retorno":
			_texto(str(t.get("resumo", "Expediente encerrado.")), Paleta.VERDE)
			_texto("Voltar para casa", Paleta.AMARELO, 24)
			_transportes(true)
		"concluido":
			_texto(str(t.get("resumo", "Dia encerrado.")), Paleta.VERDE, 23)
			_texto("Em casa. Seu descanso não precisa de aprovação no PR.")
			_botao(_conteudo, "Dormir e começar outro dia", func():
				Game.dormir()
				Transicao.ir_para("res://scenes/casa/casa.tscn"))

## Videochamada V3: com a reunião aberta, nada do expediente fica visível, focável ou
## clicável por trás (título, HUD, rodapé global, celular aberto). O relógio fica parado pelo
## motivo "reuniao" de Game, sem pausar a árvore. Ao fechar, tudo volta como estava.
func _isolar_reuniao(aberta: bool) -> void:
	_titulo.visible = not aberta
	_hud.visible = not aberta
	_rodape.visible = not aberta
	var celular := $Palco.get_node_or_null("Celular") as Control
	if celular != null:
		celular.visible = not aberta
		celular.process_mode = Node.PROCESS_MODE_DISABLED if aberta else Node.PROCESS_MODE_INHERIT
		# O Celular V4 desenha num CanvasLayer próprio, que não herda a visibilidade do Control.
		for camada in celular.find_children("*", "CanvasLayer", false, false):
			(camada as CanvasLayer).visible = not aberta
	if aberta:
		$Palco.move_child(_videochamada, -1)
		Game.pausar(Game.MOTIVO_REUNIAO, Game.TIPO_AUTOMATICA)
	else:
		Game.retomar(Game.MOTIVO_REUNIAO)


## No Kanban o palco ganha o cabeçalho unificado do desktop; título e HUD textuais saem.
func _layout_quadro(kanban: bool) -> void:
	if _videochamada.visible:
		return
	if kanban:
		_titulo.visible = false
		_hud.visible = false
		_computador.position = Vector2(8, 8)
		_computador.size = Vector2(828, 332)
		_rodape.position = Vector2(8, 344)
		_rodape.size = Vector2(828, 30)
	elif not _videochamada.visible:
		_titulo.visible = not _pausado
		_hud.visible = not _pausado
		_computador.position = Vector2(12, 76)
		_computador.size = Vector2(820, 258)
		_rodape.position = Vector2(12, 342)
		_rodape.size = Vector2(820, 36)


func _estilo_rodape() -> void:
	if _rodape == null:
		return
	for filho in _rodape.get_children():
		if filho is Button:
			_pintar_escuro(filho as Button)


func _pintar_escuro(b: Button) -> void:
	b.custom_minimum_size.y = 28
	b.add_theme_font_size_override("font_size", 16)
	for estado in ["normal", "hover", "pressed", "disabled", "focus"]:
		var caixa := StyleBoxFlat.new()
		caixa.bg_color = Paleta.AZUL_NOITE.lightened(0.08 if estado in ["hover", "pressed"] else 0.0)
		caixa.border_color = Paleta.AMARELO if estado in ["hover", "focus"] else Paleta.LILAS
		caixa.set_border_width_all(1)
		caixa.content_margin_left = 8
		caixa.content_margin_right = 8
		if estado == "focus":
			caixa.draw_center = false
		b.add_theme_stylebox_override(estado, caixa)
	for chave in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(chave, Paleta.PAPEL)
	b.add_theme_color_override("font_disabled_color", Paleta.TEXTO_DESATIVADO)


func _chefe() -> void:
	var chefe := Catalogo.chefe(str(Game.state.emprego.get("chefe", "")))
	_texto("%s: %s" % [chefe["nome"], chefe["saudacao"]], Paleta.CINZA_CLARO, 17)

func _quadro() -> void:
	var s := Game.state
	var t := s.trabalho
	var j: Dictionary = t["jornada"]
	var sprint: Dictionary = t["sprint"]
	var ind := QuadroSprint.indicadores(sprint)
	_texto("SPRINT %d · dia útil %d/%d · %d de %d pts" % [int(t["sprint_numero"]), int(sprint["decorridos"]) + 1, int(sprint["dias"]), int(ind["concluidos"]), int(ind["esforco"])], Paleta.AMARELO, 22)
	_texto(AgendaTrabalho.descricao(s), Paleta.AZUL_FOCO, 18)
	if AgendaTrabalho.pode_entrar(s):
		_acao("Entrar na daily ▶", "entrar_daily")
	elif j.get("agenda_daily", {}).get("status", "") in ["agendada", "adiada"]:
		_acao("Aguardar chamada da daily", "esperar_daily")
	_texto("ATIVIDADES DO DIA · minigames de solução e revisão", Paleta.PAPEL, 18)
	_texto("A fazer → Em andamento / Revisão → Concluído · errou abre bug", Paleta.CINZA_CLARO, 17)
	var barra := HBoxContainer.new()
	_conteudo.add_child(barra)
	_botao(barra, "Pausa · 15 min", _agir.bind("pausa", 0)).disabled = int(j["pausas"]) >= 2
	_botao(barra, "Almoço · 1h", _agir.bind("almoco", 0)).disabled = j["almoco"]
	_acao("Cumprir restante do horário e encerrar", "cumprir")
	_botao(_conteudo, "Confirmar saída antecipada (−5 confiança)" if _confirmar_saida else "Sair mais cedo…", func():
		if _confirmar_saida:
			_agir("encerrar", 0)
			_confirmar_saida = false
		else:
			_confirmar_saida = true
			_mostrar())
	var daily_proxima := AgendaTrabalho.bloqueia_bloco(s)
	if daily_proxima:
		_texto("A daily acontece antes do próximo bloco de 90 min. Atenda ou aguarde a chamada.", Paleta.AMARELO, 17)
	var pouco_tempo := s.minuto > int(Trabalho.horario(s)["fim"]) - 90
	if pouco_tempo or s.energia < 10:
		_texto("Sem tempo para outro bloco de 90 min." if pouco_tempo else "Energia baixa: faça uma pausa ou almoce.", Paleta.ROSA)
	for tarefa in sprint["tarefas"]:
		var etapa := str(tarefa["etapa"])
		var nomes := {"a_fazer": "A fazer", "andamento": "Em andamento", "revisao": "Revisão", "concluida": "Concluído"}
		_acao("%s · %s · %d pt · %s" % [nomes[etapa], str(tarefa.get("codigo", "")), int(tarefa.get("pontos", 1)), tarefa["titulo"]], "tarefa", int(tarefa["id"]), etapa == "concluida" or pouco_tempo or daily_proxima or s.energia < 10)

func _transportes(volta: bool) -> void:
	var s := Game.state
	for modo in Transporte.MODOS:
		if modo == "pe" and not volta:
			continue
		var dados: Dictionary = Transporte.MODOS[modo]
		var saida := int(Trabalho.horario(s)["inicio"]) - int(dados["minutos"])
		var custo := Finance.formatar_moeda(Transporte.custo(s, modo, volta), s.moeda)
		var texto := "%s · %d min · %s · −%d energia" % [dados["nome"], dados["minutos"], custo, dados["energia"]]
		if not volta:
			texto += "\nSair até %s%s" % [GameClock.formatar_hora(saida), " · reserva ida/volta" if Transporte.proprio(modo) else ""]
		if modo == "app":
			texto += " · pode cancelar (+20 min)"
		if Transporte.proprio(modo) and not s.veiculos.has(modo):
			texto += " · compre na Garagem"
		var b := _botao(_conteudo, texto, _viajar.bind(modo, volta))
		b.disabled = not Transporte.pode_viajar(s, modo, volta)
	if volta:
		_texto("Sem saldo? Pode voltar a pé. Veículo próprio volta com você; combustível já foi reservado.", Paleta.CINZA_CLARO, 16)
	else:
		_texto("Compra de veículos: Celular → Garagem. Tarifas aparecem antes de sair.", Paleta.CINZA_CLARO, 16)

func _agir(acao: String, valor: int = 0) -> void:
	if _pausado:
		return
	var tinha_bug := _tem_bug()
	Game.acao_trabalho(acao, valor)
	if not tinha_bug and _tem_bug():
		Som.bug()
	var resultado := ""
	if acao in ["responder", "tempo_esgotado"]:
		resultado = Expressoes.resultado_do_aviso(str(Game.state.trabalho.get("aviso", "")))
	var fala: Dictionary = Expressoes.da_fala(acao, valor, resultado)
	if str(fala.get("jogador", "")) != "":
		_ambiente.reagir_jogador(str(fala["jogador"]))
	if str(fala.get("npc", "")) != "":
		_ambiente.reagir_npc(str(fala["npc"]))
	_scroll.scroll_vertical = 0
	_agendar()

func _tem_bug() -> bool:
	var sprint: Dictionary = Game.state.trabalho.get("sprint", {})
	var tarefas: Array = sprint.get("tarefas", [])
	for item in tarefas:
		if typeof(item) == TYPE_DICTIONARY and bool((item as Dictionary).get("bug", false)):
			return true
	return false

func _viajar(modo: String, volta: bool) -> void:
	if _pausado:
		return
	Game.viajar(modo, volta)
	_scroll.scroll_vertical = 0
	_agendar()

func _acao(texto: String, acao: String, valor: int = 0, desativado: bool = false) -> void:
	_botao(_conteudo, texto, _agir.bind(acao, valor)).disabled = desativado

func _botao(pai: Control, texto: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.y = 34
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(callback)
	pai.add_child(b)
	return b

func _texto(texto: String, cor: Color = Paleta.PAPEL, tamanho: int = 20) -> void:
	var l := Label.new()
	l.text = texto
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	_conteudo.add_child(l)

func _abrir_celular() -> void:
	if $Palco.has_node("Celular"):
		return
	var celular: Control = load("res://scenes/celular/celular.tscn").instantiate()
	$Palco.add_child(celular)


func _dialogo_chefe(fala: String) -> void:
	var painel := PanelContainer.new()
	painel.theme_type_variation = "Cartao"
	_conteudo.add_child(painel)
	var texto := Label.new()
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.add_theme_font_size_override("font_size", 22)
	var chefe := Catalogo.chefe(str(Game.state.emprego.get("chefe", "")))
	texto.text = "%s: “%s”" % [chefe["nome"], fala]
	painel.add_child(texto)
