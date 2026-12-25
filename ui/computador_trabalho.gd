extends Control
## Desktop do expediente: quadro, chat, editor e simulação visual.
signal agir(acao: String, valor: int)
var _conteudo: Control
var _relogio: Label
var _tempo: Label
var _chat := false
var _fase := ""
var _aviso_zlack := ""
var _aviso_ate_ms := 0
var _animacao := 0.0
var _preview: Control
var _executando := false
var _progresso_execucao := 0.0

func _ready() -> void:
	clip_contents = true
	_conteudo = Control.new()
	add_child(_conteudo)
	Game.evento.connect(_evento)
	Game.tempo_mudou.connect(_tick)
	atualizar()

func _process(delta: float) -> void:
	if Settings.reduzir_movimento or not visible or not Game.rodando:
		return
	_animacao += delta
	if is_instance_valid(_preview):
		_preview.queue_redraw()

func _evento(nome: String) -> void:
	if nome in ["trabalho_atualizado", "dia_novo"] and visible:
		atualizar.call_deferred()

func _tick(s: GameState) -> void:
	if is_instance_valid(_relogio) and _fase == "quadro":
		_relogio.text = GameClock.formatar_hora(s.minuto)
	if is_instance_valid(_tempo):
		var d: Dictionary = s.trabalho.get("jornada", {}).get("desafio", {})
		_tempo.text = ("%d min de jogo" % maxi(0, int(d["prazo"]) - s.minuto)) if d.has("prazo") else "Sem cronômetro"
	if visible and s.trabalho.get("jornada", {}).get("fase", "") == "desafio":
		var d: Dictionary = s.trabalho["jornada"]["desafio"]
		if d.has("prazo") and s.minuto >= int(d["prazo"]):
			agir.emit("tempo_esgotado", 0)

func _caixa(pai: Control, rect: Rect2, cor: Color) -> ColorRect:
	var c := ColorRect.new()
	c.position = rect.position
	c.size = rect.size
	c.color = cor
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(c)
	return c

func _label(pai: Control, texto: String, rect: Rect2, tamanho: int = 18, cor: Color = Paleta.PAPEL) -> Label:
	var l := Label.new()
	l.text = texto
	l.position = rect.position
	l.size = rect.size
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	pai.add_child(l)
	l.size = rect.size
	return l

func _botao(pai: Control, texto: String, rect: Rect2, callback: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.position = rect.position
	b.size = rect.size
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 17)
	b.pressed.connect(callback)
	pai.add_child(b)
	b.size = rect.size
	return b


## Controles escuros do Kanban: fundo da paleta, borda lilás, texto claro.
func _botao_escuro(pai: Control, texto: String, rect: Rect2, callback: Callable) -> Button:
	var b := _botao(pai, texto, rect, callback)
	b.add_theme_font_size_override("font_size", 15)
	for estado in ["normal", "hover", "pressed", "disabled", "focus"]:
		var caixa := StyleBoxFlat.new()
		caixa.bg_color = Paleta.AZUL_NOITE.lightened(0.08 if estado in ["hover", "pressed"] else 0.0)
		caixa.border_color = Paleta.AMARELO if estado in ["hover", "focus"] else Paleta.LILAS
		caixa.set_border_width_all(1)
		caixa.content_margin_left = 6
		caixa.content_margin_right = 6
		caixa.content_margin_top = 2
		caixa.content_margin_bottom = 2
		if estado == "focus":
			caixa.draw_center = false
		b.add_theme_stylebox_override(estado, caixa)
	for chave in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(chave, Paleta.PAPEL)
	b.add_theme_color_override("font_disabled_color", Paleta.TEXTO_DESATIVADO)
	return b

func atualizar() -> void:
	if not is_inside_tree():
		return
	for c in _conteudo.get_children():
		_conteudo.remove_child(c)
		c.queue_free()
	_tempo = null
	_preview = null
	_relogio = null
	var s := Game.state
	var j: Dictionary = s.trabalho.get("jornada", {})
	_fase = str(j.get("fase", ""))
	if _fase not in ["quadro", "desafio"]:
		_chat = false
	_caixa(_conteudo, Rect2(0, 0, size.x, size.y), Paleta.FUNDO_TERMINAL)
	if _fase != "quadro" or _chat:
		_caixa(_conteudo, Rect2(0, 0, size.x, 30), Paleta.AZUL_NOITE)
		_label(_conteudo, "DEV OS  /  %s" % ("Editor de gambiarra" if _fase == "desafio" else ("Zlack · sala do time" if _chat else "Tralha")), Rect2(10, 3, 480, 24), 21, Paleta.AMARELO)
		var zlack := _botao_escuro(_conteudo, "# Zlack", Rect2(size.x - 130, 2, 122, 26), func():
			_chat = not _chat
			atualizar())
		zlack.disabled = _fase not in ["quadro", "desafio"]
	var aviso := str(s.trabalho.get("aviso", ""))
	if _fase == "quadro" and not aviso.is_empty() and aviso != _aviso_zlack:
		_aviso_zlack = aviso
		_aviso_ate_ms = Time.get_ticks_msec() + 4000
		get_tree().create_timer(4.0).timeout.connect(func():
			if is_instance_valid(self) and Time.get_ticks_msec() >= _aviso_ate_ms:
				atualizar())
	if _chat:
		_chat_view()
	elif _fase == "quadro":
		_quadro()
	elif _fase == "desafio":
		_minigame()

## Kanban do expediente: cabeçalho único com o relógio oficial, faixa da sprint, daily
## em área própria, três colunas com rolagem independente e ações escuras no rodapé.
func _quadro() -> void:
	var s := Game.state
	var j: Dictionary = s.trabalho["jornada"]
	var sprint: Dictionary = s.trabalho["sprint"]
	var numero := int(s.trabalho.get("sprint_numero", 1))
	var largura := size.x
	var altura := size.y
	_caixa(_conteudo, Rect2(0, 0, largura, 32), Paleta.AZUL_NOITE)
	_label(_conteudo, str(s.emprego.get("empresa", "Expediente")), Rect2(8, 4, 168, 24), 18, Paleta.AMARELO).clip_text = true
	_label(_conteudo, GameClock.formatar_data_compacta(s.dia), Rect2(178, 4, 92, 24), 16, Paleta.PAPEL)
	_relogio = _label(_conteudo, GameClock.formatar_hora(s.minuto), Rect2(270, 4, 58, 24), 18, Paleta.AMARELO)
	_relogio.name = "Relogio"
	_label(_conteudo, "E%d · S%d" % [s.energia, s.estresse], Rect2(330, 4, 70, 24), 15, Paleta.CINZA_CLARO)
	if Progressao.ativa(s):
		var nivel := _label(_conteudo, "Nv %d · %d/%d XP" % [Progressao.level(s), Progressao.xp_da_faixa(s), Progressao.xp_da_proxima(s)], Rect2(400, 4, 168, 24), 15, Paleta.AMARELO)
		nivel.clip_text = true
	_botao_escuro(_conteudo, "# Zlack", Rect2(largura - 118, 3, 110, 26), func():
		_chat = not _chat
		atualizar())
	# Faixa 46–74 do palco (computador em y=8) fica livre para o toast de XP/nível.
	_caixa(_conteudo, Rect2(0, 32, largura, 36), Paleta.AZUL_NOITE)
	var y_sprint := 70.0
	var dia_sprint := mini(int(sprint.get("decorridos", 0)) + 1, int(sprint.get("dias", QuadroSprint.DIAS_SPRINT)))
	var dias := int(sprint.get("dias", QuadroSprint.DIAS_SPRINT))
	var atual := QuadroSprint.feature_atual(sprint)
	var prazo := GameClock.formatar_data_compacta(int(atual.get("prazo_dia", s.dia))) if not atual.is_empty() else "—"
	var ind := QuadroSprint.indicadores(sprint)
	var texto_ind := "Sprint %d · dia %d/%d · prazo %s · Planejado %d · Concluído %d · Restante %d · Retrabalho %d" % [
		numero, dia_sprint, dias, prazo, int(ind["planejados"]), int(ind["concluidos"]), int(ind["restantes"]), int(ind["retrabalho"])]
	var li := _label(_conteudo, texto_ind, Rect2(8, y_sprint, largura - 16, 18), 14, Paleta.CINZA_CLARO)
	li.name = "Indicadores"
	li.clip_text = true
	li.autowrap_mode = TextServer.AUTOWRAP_OFF
	var y_daily := 90.0
	_caixa(_conteudo, Rect2(8, y_daily, largura - 16, 24), Paleta.AZUL_NOITE)
	var texto_daily := AgendaTrabalho.descricao(s).split("\n")[0]
	if AgendaTrabalho.bloqueia_bloco(s):
		texto_daily = "Daily primeiro; tickets depois.  " + texto_daily
	var daily := _label(_conteudo, texto_daily, Rect2(14, y_daily + 2, largura - 250, 20), 14, Paleta.PAPEL)
	daily.name = "Daily"
	daily.clip_text = true
	daily.autowrap_mode = TextServer.AUTOWRAP_OFF
	if AgendaTrabalho.pode_entrar(s):
		_botao_escuro(_conteudo, "Entrar na daily", Rect2(largura - 196, y_daily + 1, 180, 22), func(): agir.emit("entrar_daily", 0))
	elif j.get("agenda_daily", {}).get("status", "") in ["agendada", "adiada"]:
		_botao_escuro(_conteudo, "Aguardar chamada", Rect2(largura - 196, y_daily + 1, 180, 22), func(): agir.emit("esperar_daily", 0))
	var y_col := 118.0
	var aviso_visivel := not _aviso_zlack.is_empty() and Time.get_ticks_msec() < _aviso_ate_ms
	if aviso_visivel:
		var zlack := _label(_conteudo, "# Zlack · " + _aviso_zlack, Rect2(8, 116, largura - 16, 18), 14, Paleta.VERDE)
		zlack.name = "ZlackAviso"
		zlack.clip_text = true
		zlack.autowrap_mode = TextServer.AUTOWRAP_OFF
		y_col = 136.0
	var cores := [Paleta.AZUL_FOCO, Paleta.AMARELO, Paleta.VERDE]
	var bloqueado := AgendaTrabalho.bloqueia_bloco(s) or s.energia < 10 or s.minuto > int(Trabalho.horario(s)["fim"]) - 90
	var h_rodape := 30.0
	var h_col := altura - y_col - h_rodape - 6.0
	var gap := 6.0
	var w_col := (largura - 16.0 - gap * 2.0) / 3.0
	for col in 3:
		var x := 8.0 + col * (w_col + gap)
		_caixa(_conteudo, Rect2(x, y_col, w_col, h_col), Paleta.LILAS.darkened(0.45))
		_caixa(_conteudo, Rect2(x + 1, y_col + 1, w_col - 2, h_col - 2), Paleta.AZUL_NOITE)
		_label(_conteudo, "%s · %d pts" % [QuadroSprint.COLUNAS[col], QuadroSprint.soma_coluna(sprint, col)], Rect2(x + 8, y_col + 2, w_col - 16, 18), 14, cores[col])
		var scroll := ScrollContainer.new()
		scroll.name = "Coluna%d" % col
		scroll.position = Vector2(x + 4, y_col + 22)
		scroll.size = Vector2(w_col - 8, h_col - 26)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_conteudo.add_child(scroll)
		var lista := VBoxContainer.new()
		lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lista.add_theme_constant_override("separation", 4)
		scroll.add_child(lista)
		var quantidade := 0
		for t in sprint["tarefas"]:
			if QuadroSprint.coluna(t) != col:
				continue
			quantidade += 1
			lista.add_child(_card(t, col, bloqueado, str(t.get("feature", "")) == str(atual.get("id", "-"))))
		if quantidade == 0:
			var vazio := Label.new()
			vazio.text = "Nada aqui. Ainda."
			vazio.add_theme_font_size_override("font_size", 15)
			vazio.add_theme_color_override("font_color", Paleta.CINZA_CLARO)
			lista.add_child(vazio)
	var y_acao := altura - h_rodape
	_botao_escuro(_conteudo, "Pausa · 15 min", Rect2(8, y_acao, 124, 26), func(): agir.emit("pausa", 0)).disabled = int(j["pausas"]) >= 2
	_botao_escuro(_conteudo, "Almoço · 1h", Rect2(136, y_acao, 112, 26), func(): agir.emit("almoco", 0)).disabled = j["almoco"]
	_botao_escuro(_conteudo, "Cumprir restante", Rect2(252, y_acao, 150, 26), func(): agir.emit("cumprir", 0))


## Card do quadro: código, pontos, estado, bugs e ação. Bug em rosa; feature atual com borda dourada.
func _card(t: Dictionary, col: int, bloqueado: bool, destaque: bool) -> Button:
	var bug := str(t.get("tipo", "atividade")) == "bug"
	var etapa := str(t.get("etapa", "a_fazer"))
	var estado := "Concluído" if col == 2 else ("Continuar" if etapa == "andamento" else "Iniciar")
	var tipo := "bug" if bug else "atividade"
	var linha2 := str(t.get("titulo", ""))
	if int(t.get("bugs", 0)) > 0 and not bug:
		linha2 += " · %d bug%s" % [int(t["bugs"]), "" if int(t["bugs"]) == 1 else "s"]
	var b := Button.new()
	b.name = str(t.get("codigo", "T"))
	b.text = "%s · %d pts · %s · %s\n%s · %s" % [str(t.get("codigo", "T-%02d" % (int(t["id"]) + 1))), int(t.get("pontos", 1)), tipo, estado, str(t.get("feature", "")), linha2]
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 15)
	# Card escuro sobre a coluna: texto claro com contraste alto. A faixa à esquerda diz o tipo
	# (vermelho = bug, dourado = feature atual, lilás = demais); concluído fica esmaecido em verde.
	var faixa: Color = Paleta.VERMELHO if bug else (Paleta.AMARELO if destaque and col != 2 else Paleta.LILAS)
	var texto: Color = Paleta.ROSA if bug else (Paleta.AMARELO if destaque and col != 2 else Paleta.PAPEL)
	if col == 2:
		faixa = Paleta.VERDE.darkened(0.3)
		texto = Paleta.VERDE
	for estado_estilo in ["normal", "hover", "pressed", "disabled", "focus"]:
		var caixa := StyleBoxFlat.new()
		caixa.bg_color = Paleta.FUNDO_MENU.lightened(0.06 if estado_estilo in ["hover", "pressed"] else 0.0)
		caixa.border_color = Paleta.AZUL_FOCO if estado_estilo in ["hover", "focus"] else faixa
		caixa.border_width_left = 4
		caixa.border_width_top = 1 if estado_estilo in ["hover", "focus"] else 0
		caixa.border_width_bottom = caixa.border_width_top
		caixa.border_width_right = caixa.border_width_top
		caixa.content_margin_left = 10
		caixa.content_margin_right = 6
		caixa.content_margin_top = 4
		caixa.content_margin_bottom = 4
		if estado_estilo == "focus":
			caixa.draw_center = false
		b.add_theme_stylebox_override(estado_estilo, caixa)
	for chave in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(chave, texto)
	b.add_theme_color_override("font_disabled_color", texto if col == 2 else Paleta.CINZA_CLARO.darkened(0.15))
	b.custom_minimum_size = Vector2(0, 50)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.disabled = col == 2 or bloqueado
	b.tooltip_text = "Estimativa %s. Um bloco de 90 min com um desafio." % QuadroSprint.ESTIMATIVA.get(int(t.get("pontos", 1)), "?")
	b.pressed.connect(func(): agir.emit("tarefa", int(t["id"])))
	return b

func _chat_view() -> void:
	var s := Game.state
	var chefe := Catalogo.chefe(str(s.emprego.get("chefe", "")))
	_label(_conteudo, "# geral · a família que marca reunião", Rect2(16, 40, 760, 30), 23, Paleta.AZUL_FOCO)
	_label(_conteudo, "%s: Bom dia! O verde do status entrega sprint?" % chefe["nome"], Rect2(16, 80, 780, 40), 21)
	_label(_conteudo, "%s: %s" % [Trabalho.colega(s)["nome"], Trabalho.colega(s)["fala"]], Rect2(16, 126, 780, 42), 21)
	_label(_conteudo, "Agenda: " + AgendaTrabalho.descricao(s), Rect2(16, 160, 780, 36), 20, Paleta.AMARELO)
	_label(_conteudo, str(s.trabalho.get("aviso", "Nenhuma cobrança nova. Aproveite.")), Rect2(16, 198, 780, 50), 18, Paleta.VERDE)

func _minigame() -> void:
	var s := Game.state
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	var margem := 10
	if CatalogoPaper.combinacao_pronta(s.personagem):
		var janela := Control.new()
		janela.position = Vector2(8, 32)
		janela.size = Vector2(56, 52)
		janela.clip_contents = true
		janela.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_conteudo.add_child(janela)
		var figura := FiguraPersonagem.new()
		figura.definir(s.personagem)
		figura.definir_base(Expressoes.do_jogador(s))
		figura.position = figura.posicao_do_rosto(janela.size)
		janela.add_child(figura)
		margem = 70
	_label(_conteudo, str(d["pergunta"]), Rect2(margem, 34, 640 - margem, 46), 19)
	_tempo = _label(_conteudo, "%d min de jogo" % maxi(0, int(d.get("prazo", s.minuto)) - s.minuto), Rect2(654, 35, 158, 26), 18, Paleta.AMARELO)
	_tick(s)
	_preview = Control.new()
	_preview.position = Vector2(8, 86)
	_preview.size = Vector2(244, 118)
	_preview.draw.connect(_desenhar_preview.bind(_preview))
	_conteudo.add_child(_preview)
	_label(_conteudo, "PRÉVIA · selecione e execute", Rect2(12, 206, 240, 22), 16, Paleta.AZUL_FOCO)
	for i in d["opcoes"].size():
		var b := _botao(_conteudo, str(d["opcoes"][i]), Rect2(262 + (i % 2) * 277, 86 + int(i / 2.0) * 58, 270, 54), func(): agir.emit("selecionar", i))
		if str(d["opcoes"][i]).length() > 60:
			b.add_theme_font_size_override("font_size", 14)
		b.disabled = d.get("eliminadas", []).has(i)
		if int(d.get("selecao", -1)) == i:
			b.theme_type_variation = "Primario"
	var nivel := DesafiosTrabalho.nivel(s, d)
	var nomes := ["N1 · −erro", "N2 · +tempo", "N3 · −bug", "N5 · Claudete"]
	for i in 4:
		var b := _botao(_conteudo, nomes[i], Rect2(8 + i * 126, 222, 120, 32), func(): agir.emit("poder", i))
		b.disabled = not d.has("poderes") or nivel < [1, 2, 3, 5][i] or d.get("poderes", []).has(i) or (i == 3 and d.get("stack", "") != "dados")
		b.tooltip_text = "Nível %d%s. Uso único por desafio." % [[1, 2, 3, 5][i], " em Dados e IA" if i == 3 else " na especialidade"]
	_label(_conteudo, "Skill %d/5" % nivel, Rect2(515, 228, 90, 24), 18, Paleta.VERDE)
	_botao(_conteudo, ("Adicionar etapa ▶" if d.get("tipo", "") == "pipeline" and int(d.get("passo", 0)) < 2 else "Executar ▶"), Rect2(625, 220, 187, 34), func(): _executar(d)).disabled = int(d.get("selecao", -1)) < 0

func _desenhar_preview(c: Control) -> void:
	var d: Dictionary = Game.state.trabalho.get("jornada", {}).get("desafio", {})
	if d.is_empty():
		return
	var escolhido := int(d.get("selecao", -1))
	var certo := escolhido == int(d["correta"])
	var parcial := escolhido == int(d.get("parcial", -2))
	var tipo := str(d.get("tipo", "codigo"))
	c.draw_rect(Rect2(0, 0, 244, 144), Paleta.TINTA)
	var fonte: Font = get_theme_default_font()
	var pulso := 0 if Settings.reduzir_movimento else int(_animacao * 3) % 4
	if tipo in ["cor", "login", "dashboard"]:
		var mobile: bool = d.get("stack", "") == "mobile"
		var x := 65 if mobile else 12
		var w := 114 if mobile else 220
		c.draw_rect(Rect2(x, 10, w, 123), Paleta.PAPEL)
		c.draw_rect(Rect2(x, 10, w, 18), Paleta.AZUL)
		c.draw_string(fonte, Vector2(x + 7, 24), "Login" if tipo == "login" else "Preview.app", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Paleta.PAPEL)
		if tipo == "cor":
			var cor := (Paleta.AZUL if certo or parcial else Paleta.VERMELHO) if escolhido >= 0 else Paleta.LILAS
			c.draw_rect(Rect2(x + 10, 62, (w - 60 if parcial and mobile else w - 20), (18 if parcial and mobile else 35)), cor)
			c.draw_string(fonte, Vector2(x + 20, 86), "ENTRAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Paleta.AZUL_FOCO if parcial else Paleta.PAPEL)
		elif tipo == "login":
			for i in 2:
				c.draw_rect(Rect2(x + 9, 38 + i * 27, w - 18, 22), Paleta.CINZA_CLARO)
				c.draw_string(fonte, Vector2(x + 13, 54 + i * 27), ("E-mail" if i == 0 else "••••••") if certo else ("???" if escolhido >= 0 else "Campo"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Paleta.TINTA)
			c.draw_rect(Rect2(x + 9, 99, w - 18, 24), Paleta.AZUL)
			c.draw_string(fonte, Vector2(x + 16, 118), "Entrar", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Paleta.PAPEL)
		else:
			for i in 3:
				c.draw_rect(Rect2(x + 12 + i * int((w - 24) / 3.0), 99 - i * 17 - pulso, 17, 20 + i * 17 + pulso), Paleta.AZUL if certo else Paleta.ROSA)
			c.draw_string(fonte, Vector2(x + 8, 123), "R$ / mês" if certo else "Números™", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Paleta.TINTA)
		c.draw_rect(Rect2(x + w - 14, 118, 3, 8), Paleta.AZUL if pulso < 2 else Paleta.PAPEL)
	elif tipo == "pipeline":
		var passos: Array = d.get("fluxo", []).duplicate()
		passos.append(str(d["opcoes"][escolhido]) if escolhido >= 0 else "Escolha o próximo nó")
		for i in passos.size():
			c.draw_rect(Rect2(10, 8 + i * 33, 224, 27), Paleta.AZUL if i != pulso else Paleta.VERDE)
			c.draw_string(fonte, Vector2(16, 28 + i * 33), passos[i], HORIZONTAL_ALIGNMENT_LEFT, 210, 17, Paleta.TINTA if i == pulso else Paleta.PAPEL)
	else:
		c.draw_string(fonte, Vector2(12, 24), "agent.run()" if tipo == "agente" else "$ teste --sem-fe", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Paleta.VERDE)
		if escolhido >= 0:
			var palavras := str(d["opcoes"][escolhido]).split(" ")
			var linha := ""
			var y := 48
			for palavra in palavras:
				if fonte.get_string_size(linha + palavra, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x > 215:
					c.draw_string(fonte, Vector2(12, y), linha, HORIZONTAL_ALIGNMENT_LEFT, 218, 17, Paleta.AZUL_FOCO)
					y += 18
					linha = ""
				linha += palavra + " "
			c.draw_string(fonte, Vector2(12, y), linha, HORIZONTAL_ALIGNMENT_LEFT, 218, 17, Paleta.AZUL_FOCO)
		else:
			for i in 4:
				c.draw_rect(Rect2(12, 41 + i * 17, 70 + ((i + pulso) % 4) * 32, 5), Paleta.AZUL_FOCO if i % 2 == 0 else Paleta.LILAS)
		c.draw_string(fonte, Vector2(12, 130), "Prévia carregada" if escolhido >= 0 else "Aguardando comando_", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Paleta.AMARELO)
	if _executando:
		c.draw_rect(Rect2(0, 138, 244 * _progresso_execucao, 6), Paleta.VERDE)

func _executar(d: Dictionary) -> void:
	if _executando:
		return
	var escolha := int(d.get("selecao", -1))
	if escolha < 0:
		return
	if Settings.reduzir_movimento:
		agir.emit("responder", escolha)
		return
	_executando = true
	_progresso_execucao = 0
	for b in _conteudo.find_children("*", "Button", true, false):
		b.disabled = true
	var tween := create_tween()
	tween.tween_property(self, "_progresso_execucao", 1.0, 0.65)
	tween.tween_callback(func():
		_executando = false
		var atual: Dictionary = Game.state.trabalho.get("jornada", {}).get("desafio", {})
		if atual == d and visible and Game.rodando:
			agir.emit("responder", escolha)
		else:
			atualizar())
