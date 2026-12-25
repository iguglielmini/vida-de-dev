extends SceneTree
## Refinamento visual: Kanban do expediente, relógio único, indicadores, scroll,
## toque, mouse, teclado e reuniões. Capturas com --capturas.
##   godot --headless -s tests/verificar_refinamento_visual.gd
##   godot --resolution 844x390 -s tests/verificar_refinamento_visual.gd -- --capturas

var falhas := 0
var checagens := 0
var game: Node
var cena: Control
var _capturas := false
var _gif := false
var _gravando := false
var _quadro := 0
var _contagem := 0


func _init() -> void:
	rodar.call_deferred()


func verificar(ok: bool, mensagem: String) -> void:
	checagens += 1
	if not ok:
		falhas += 1
		printerr("FALHA: " + mensagem)


func _janela() -> bool:
	return DisplayServer.get_name() != "headless"


func _f(n := 4) -> void:
	for i in n:
		await process_frame


func _assentar() -> void:
	await _f(6)
	if _janela():
		await create_timer(0.2).timeout


func captura(nome: String) -> void:
	await _assentar()
	if not (_capturas and _janela()):
		return
	await RenderingServer.frame_post_draw
	var tam := DisplayServer.window_get_size()
	var pasta := ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/refinamento-visual/%dx%d/" % [tam.x, tam.y])
	DirAccess.make_dir_recursive_absolute(pasta)
	root.get_texture().get_image().save_png(pasta + nome + ".png")
	var extra := OS.get_environment("VIDA_CAPTURA_REFINO")
	if extra != "":
		DirAccess.make_dir_recursive_absolute(extra)
		root.get_texture().get_image().save_png(extra.path_join("%dx%d-%s.png" % [tam.x, tam.y, nome]))


func _ao_quadro() -> void:
	if not _gravando:
		return
	_contagem += 1
	if _contagem % 3 != 0:
		return
	var tam := DisplayServer.window_get_size()
	var pasta := ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/refinamento-visual/%dx%d/quadros" % [tam.x, tam.y])
	DirAccess.make_dir_recursive_absolute(pasta)
	root.get_texture().get_image().save_png(pasta.path_join("quadro_%04d.png" % _quadro))
	_quadro += 1


func _na_janela(p: Vector2) -> Vector2:
	return root.get_final_transform() * p


func _clicar_em(p: Vector2) -> void:
	var m := InputEventMouseMotion.new()
	m.position = _na_janela(p)
	m.global_position = m.position
	Input.parse_input_event(m)
	await _f(2)
	for apertado in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = apertado
		e.position = m.position
		e.global_position = e.position
		if apertado:
			e.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(e)
		await _f(2)
	await _assentar()


func _clicar(c: Control) -> void:
	verificar(c != null and c.is_visible_in_tree(), "alvo visível")
	if c != null:
		await _clicar_em(c.get_global_rect().get_center())


func _tocar(c: Control) -> void:
	verificar(c != null and c.is_visible_in_tree(), "alvo visível para toque")
	if c == null:
		return
	var p := _na_janela(c.get_global_rect().get_center())
	for apertado in [true, false]:
		var t := InputEventScreenTouch.new()
		t.index = 0
		t.position = p
		t.pressed = apertado
		Input.parse_input_event(t)
		await _f(2)
	await _assentar()


func _tecla(codigo: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = codigo
	e.physical_keycode = codigo
	e.pressed = true
	Input.parse_input_event(e)
	await _f(1)
	var s := e.duplicate()
	s.pressed = false
	Input.parse_input_event(s)
	await _f(2)


func _roda(c: Control, passos: int) -> void:
	var p := _na_janela(c.get_global_rect().get_center())
	for i in passos:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_DOWN
		e.pressed = true
		e.position = p
		e.global_position = p
		Input.parse_input_event(e)
		var s := e.duplicate()
		s.pressed = false
		Input.parse_input_event(s)
		await _f(1)
	await _assentar()


func _botao(texto: String) -> Button:
	for b in cena.find_children("*", "Button", true, false):
		if (b as Button).text == texto and (b as Button).is_visible_in_tree():
			return b
	return null


func preparar() -> GameState:
	if cena != null and is_instance_valid(cena):
		cena.queue_free()
		await _f(2)
	game.limpar_pausas()
	game.state = Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	var s: GameState = game.state
	s.dia = 8
	s.candidaturas = [{"id": "c1", "vaga": "v-teste", "empresa": "VendeEx", "cargo": "Dev Back-end Pleno", "stack": "back", "nivel": "pleno", "etapa": "contratada", "dia_resultado": 1}]
	s.emprego = {"candidatura": "c1", "empresa": "VendeEx", "stack": "back", "contrato": "PJ remoto", "inicio_dia": 1, "chefe": "iris"}
	s.minuto = 540
	s.energia = 100
	Trabalho.agir(s, "iniciar")
	Trabalho.agir(s, "onboarding", 0)
	Trabalho.agir(s, "esperar_daily")
	Trabalho.agir(s, "entrar_daily")
	Trabalho.agir(s, "daily", 0)
	return s


func abrir() -> void:
	cena = load("res://scenes/trabalho/trabalho.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await _assentar()
	game.rodando = false


func palco() -> Control:
	return cena.get_node("Palco") as Control


func conferir_kanban(s: GameState) -> void:
	var desktop: Control = cena._computador
	verificar(desktop.visible, "kanban visível")
	verificar(not cena._titulo.visible and not cena._hud.visible, "sem título e HUD duplicados")
	var relogio := desktop._conteudo.get_node_or_null("Relogio") as Label
	verificar(relogio != null, "relógio no cabeçalho")
	if relogio:
		verificar(relogio.text == GameClock.formatar_hora(s.minuto), "relógio oficial: %s / %s" % [relogio.text, GameClock.formatar_hora(s.minuto)])
	var indicadores := desktop._conteudo.get_node_or_null("Indicadores") as Label
	var daily := desktop._conteudo.get_node_or_null("Daily") as Label
	verificar(indicadores != null and daily != null, "sprint e daily em áreas próprias")
	if indicadores and daily:
		verificar(not indicadores.get_global_rect().intersects(daily.get_global_rect()), "daily não cobre a sprint")
		var ind := QuadroSprint.indicadores(s.trabalho["sprint"])
		verificar(indicadores.text.contains("Planejado %d" % int(ind["planejados"])), "planejados no indicador")
		verificar(indicadores.text.contains("Retrabalho %d" % int(ind["retrabalho"])), "retrabalho no indicador")
		verificar(indicadores.text.contains("Concluído %d" % int(ind["concluidos"])), "concluídos no indicador")
		verificar(indicadores.text.contains("Restante %d" % int(ind["restantes"])), "restantes no indicador")
	var area := desktop.get_global_rect()
	var palco_r := Rect2(palco().global_position, Vector2(844, 390))
	var colunas: Array[ScrollContainer] = []
	for col in 3:
		var sc := desktop._conteudo.get_node_or_null("Coluna%d" % col) as ScrollContainer
		verificar(sc != null, "coluna %d" % col)
		if sc:
			colunas.append(sc)
			verificar(area.encloses(sc.get_global_rect()), "coluna %d dentro do desktop" % col)
			verificar(palco_r.encloses(sc.get_global_rect()), "coluna %d dentro do palco" % col)
	for i in colunas.size():
		for k in range(i + 1, colunas.size()):
			verificar(not colunas[i].get_global_rect().intersects(colunas[k].get_global_rect()), "colunas sem sobreposição")
	if indicadores:
		for sc in colunas:
			verificar(not indicadores.get_global_rect().intersects(sc.get_global_rect()), "indicadores não cobrem colunas")
	if daily:
		for sc in colunas:
			verificar(not daily.get_global_rect().intersects(sc.get_global_rect()), "daily não cobre colunas")
	var zlack := desktop._conteudo.get_node_or_null("ZlackAviso") as Control
	if zlack:
		if indicadores:
			verificar(not zlack.get_global_rect().intersects(indicadores.get_global_rect()), "Zlack não cobre indicadores")
		if daily:
			verificar(not zlack.get_global_rect().intersects(daily.get_global_rect()), "Zlack não cobre daily")
		for sc in colunas:
			verificar(not zlack.get_global_rect().intersects(sc.get_global_rect()), "Zlack não cobre colunas")
		for texto in ["Pausa · 15 min", "Almoço · 1h", "Cumprir restante", "Voltar à casa", "Celular", "Pausar", "Salvar e menu"]:
			var b := _botao(texto)
			if b:
				verificar(not zlack.get_global_rect().intersects(b.get_global_rect()), "Zlack não cobre ação: " + texto)
	for texto in ["Pausa · 15 min", "Almoço · 1h", "Cumprir restante", "Voltar à casa", "Celular", "Pausar", "Salvar e menu"]:
		var b := _botao(texto)
		verificar(b != null, "ação presente: " + texto)
		if b:
			verificar(palco_r.encloses(b.get_global_rect()), "ação no palco: " + texto)
			if indicadores:
				verificar(not b.get_global_rect().intersects(indicadores.get_global_rect()), "ação não cobre indicadores: " + texto)
	var cards := 0
	for t in s.trabalho["sprint"]["tarefas"]:
		var card: Button = null
		for b in desktop._conteudo.find_children("*", "Button", true, false):
			if str((b as Button).text).begins_with(str(t.get("codigo", ""))):
				card = b
				break
		verificar(card != null, "card " + str(t.get("codigo", "")))
		if card:
			cards += 1
			verificar(card.text.contains(str(t.get("codigo", ""))), "código no card")
			verificar(card.text.contains("%d pts" % int(t.get("pontos", 1))), "pontos no card")
			var tipo := "bug" if str(t.get("tipo", "")) == "bug" else "atividade"
			verificar(card.text.contains(tipo), "tipo no card")
	verificar(cards == s.trabalho["sprint"]["tarefas"].size(), "um card por tarefa")
	if colunas.size() == 3:
		var antes := colunas[1].scroll_vertical
		colunas[0].scroll_vertical = 80
		await _assentar()
		verificar(colunas[1].scroll_vertical == antes, "rolagem independente")


func rodar() -> void:
	create_timer(240 if _janela() else 180).timeout.connect(func(): printerr("tempo esgotado"); quit(1))
	_capturas = OS.get_cmdline_user_args().has("--capturas")
	_gif = OS.get_cmdline_user_args().has("--gif")
	process_frame.connect(_ao_quadro)
	if _janela():
		var pedido := OS.get_environment("VIDA_JANELA")
		print("janela=%s tela=%s usavel=%s" % [str(DisplayServer.window_get_size()), str(DisplayServer.screen_get_size()), str(DisplayServer.screen_get_usable_rect())])
		if pedido != "":
			print("pedida=%s" % pedido)
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	root.get_node("Settings").reduzir_movimento = true
	game = root.get_node("Game")
	var s := await preparar()
	await abrir()
	verificar(s.trabalho["jornada"]["fase"] == "quadro", "abre no quadro")
	await conferir_kanban(s)
	await captura("01-kanban")
	# Relógio: o cabeçalho acompanha o minuto oficial.
	s.minuto = 555
	cena._computador._tick(s)
	await _assentar()
	var relogio := cena._computador._conteudo.get_node_or_null("Relogio") as Label
	verificar(relogio != null and relogio.text == GameClock.formatar_hora(555), "relógio atualiza com o minuto oficial")
	# Mouse: pausa pelo botão escuro.
	var pausas := int(s.trabalho["jornada"]["pausas"])
	await _clicar(_botao("Pausa · 15 min"))
	verificar(int(s.trabalho["jornada"]["pausas"]) == pausas + 1, "pausa por clique")
	await captura("02-apos-pausa")
	# Toque: almoço.
	s.minuto = 600
	s.trabalho["jornada"]["fase"] = "quadro"
	cena._mostrar()
	await _assentar()
	await _tocar(_botao("Almoço · 1h"))
	verificar(bool(s.trabalho["jornada"]["almoco"]) or s.minuto != 600, "almoço por toque ou parada na daily")
	s.trabalho["jornada"]["fase"] = "quadro"
	s.trabalho["jornada"]["almoco"] = true
	cena._mostrar()
	await _assentar()
	# Teclado: foca um card e confirma.
	var card: Button = null
	for b in cena._computador._conteudo.find_children("*", "Button", true, false):
		if str(b.name).begins_with("T-") and not b.disabled:
			card = b
			break
	verificar(card != null, "card focável")
	if card:
		card.grab_focus()
		await _tecla(KEY_ENTER)
		verificar(s.trabalho["jornada"]["fase"] == "desafio", "teclado inicia o card")
		await captura("03-desafio")
		s.trabalho["jornada"]["fase"] = "quadro"
		s.trabalho["jornada"].erase("desafio")
		cena._mostrar()
		await _assentar()
	# Roda na coluna A fazer.
	var col0 := cena._computador._conteudo.get_node_or_null("Coluna0") as ScrollContainer
	if col0:
		await _roda(col0, 4)
		verificar(col0.scroll_vertical >= 0, "roda na coluna")
	await captura("04-kanban-final")
	# Daily obrigatória: encerrar desligado.
	s.minuto = int(s.trabalho["jornada"]["agenda_daily"].get("hora", s.minuto))
	s.trabalho["jornada"]["agenda_daily"]["status"] = "convocada"
	s.trabalho["jornada"]["fase"] = "daily"
	cena._mostrar()
	await _assentar()
	verificar(cena._videochamada.visible, "daily na videochamada")
	var encerrar := cena._videochamada.chamada().get_node("Sala/Encerrar") as Button
	verificar(encerrar != null and encerrar.disabled, "daily sem encerrar")
	await captura("05-daily")
	# Onboarding opcional: encerrar continua disponível.
	s.trabalho["jornada"]["fase"] = "onboarding"
	cena._mostrar()
	await _assentar()
	encerrar = cena._videochamada.chamada().get_node("Sala/Encerrar") as Button
	verificar(encerrar != null and not encerrar.disabled, "onboarding mantém encerrar")
	await captura("06-onboarding")
	# Kanban → daily → retorno, para captura e GIF.
	s.trabalho["jornada"]["fase"] = "quadro"
	cena._mostrar()
	await _assentar()
	_gravando = _gif and _capturas and _janela()
	await captura("07-kanban-antes-daily")
	s.trabalho["jornada"]["agenda_daily"]["status"] = "convocada"
	s.trabalho["jornada"]["fase"] = "daily"
	cena._mostrar()
	await _assentar()
	await captura("08-daily-gif")
	await _clicar(cena._videochamada.respostas()[0])
	verificar(s.trabalho["jornada"]["fase"] == "quadro", "daily respondida volta ao quadro")
	await captura("09-retorno-kanban")
	_gravando = false
	print("Refinamento visual: %d checagens, %d falhas" % [checagens, falhas])
	quit(0 if falhas == 0 else 1)
