extends SceneTree
## HUD V1.1 (redesign aprovado em 2026-12-24) na casa real: geometria, textos inteiros,
## valores extremos, seleção do tempo e selo de notificação. Cliques por evento de entrada real.
##   godot --headless -s tests/verificar_hud_v11.gd
##   godot --resolution 844x390  -s tests/verificar_hud_v11.gd -- --capturas
##   godot --resolution 1688x780 -s tests/verificar_hud_v11.gd -- --capturas
## Capturas em _arquivo_local/relatorios_validacao/hud_v11/<resolução>/. Save isolado em memória.

const MARGEM_MIN := 8.0
const MARGEM_MAX := 12.0

var falhas := 0
var game: Node
var casa: Control


func _init() -> void:
	rodar.call_deferred()


func verificar(ok: bool, mensagem: String) -> void:
	if not ok:
		falhas += 1
		printerr("FALHA: " + mensagem)


func acomodar(n := 6) -> void:
	for i in n:
		await process_frame


func captura(nome: String) -> void:
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		var tam := DisplayServer.window_get_size()
		var pasta := ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/hud_v11/%dx%d/" % [tam.x, tam.y])
		DirAccess.make_dir_recursive_absolute(pasta)
		root.get_texture().get_image().save_png(pasta + nome + ".png")


func _clicar(no: Control) -> void:
	var c := no.get_global_rect().get_center()
	var mover := InputEventMouseMotion.new()
	mover.position = c
	root.push_input(mover, true)
	for pressionado in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = c
		e.global_position = c
		e.pressed = pressionado
		root.push_input(e, true)
		await acomodar(2)


func _r(caminho: String) -> Rect2:
	return (casa.get_node(caminho) as Control).get_global_rect()


## Texto inteiro dentro do rótulo, com a fonte e o tamanho que ele usa de verdade.
func _cabe(rotulo: Label, contexto: String) -> void:
	var fonte := rotulo.get_theme_font("font")
	var largura := fonte.get_string_size(rotulo.text, HORIZONTAL_ALIGNMENT_LEFT, -1, rotulo.get_theme_font_size("font_size")).x
	verificar(largura <= rotulo.size.x + 0.5, "%s: \"%s\" cabe (%.0f de %.0f px)" % [contexto, rotulo.text, largura, rotulo.size.x])
	var pai := rotulo.get_parent() as Control
	while pai != null and not (pai is PanelContainer or pai.name == "Palco"):
		pai = pai.get_parent() as Control
	if pai is PanelContainer:
		verificar(pai.get_global_rect().grow(0.5).encloses(rotulo.get_global_rect()), contexto + ": rótulo dentro do painel")


func _sem_sobreposicao(nos: Array, contexto: String) -> void:
	for i in nos.size():
		for j in range(i + 1, nos.size()):
			var a: Rect2 = (nos[i] as Control).get_global_rect()
			var b: Rect2 = (nos[j] as Control).get_global_rect()
			verificar(not a.grow(-0.5).intersects(b.grow(-0.5)), "%s: %s × %s" % [contexto, nos[i].name, nos[j].name])


func _geometria(contexto: String) -> void:
	# A tela lógica é o Palco (844×390). Sem janela a viewport tem outro tamanho e o
	# Palco fica deslocado, então as margens são medidas a partir dele.
	var TELA := (casa.get_node("Palco") as Control).get_global_rect()
	var tempo := _r("Palco/ChipTempo")
	var status := _r("Palco/ChipStatus")
	var botoes := _r("Palco/Botoes")
	verificar(absf(tempo.size.x - 200.0) <= 1.0 and absf(tempo.size.y - 58.0) <= 1.0, "%s: relógio 200×58 (%s)" % [contexto, tempo.size])
	verificar(absf(status.size.x - 215.0) <= 1.0 and absf(status.size.y - 58.0) <= 1.0, "%s: indicadores 215×58 (%s)" % [contexto, status.size])
	var esq := tempo.position.x - TELA.position.x
	var topo := tempo.position.y - TELA.position.y
	verificar(esq >= MARGEM_MIN and esq <= MARGEM_MAX and topo >= MARGEM_MIN and topo <= MARGEM_MAX, "%s: margem do relógio 8–12 (%.0f, %.0f)" % [contexto, esq, topo])
	var dir := TELA.end.x - status.end.x
	var topo_dir := status.position.y - TELA.position.y
	verificar(dir >= MARGEM_MIN and dir <= MARGEM_MAX and topo_dir >= MARGEM_MIN and topo_dir <= MARGEM_MAX, "%s: margem dos indicadores 8–12 (%.0f, %.0f)" % [contexto, dir, topo_dir])
	var baixo := TELA.end.y - botoes.end.y
	verificar(baixo >= MARGEM_MIN and baixo <= MARGEM_MAX and TELA.end.x - botoes.end.x >= MARGEM_MIN, contexto + ": margem do rodapé 8–12")
	for no in [tempo, status, botoes]:
		verificar(TELA.encloses(no), contexto + ": HUD dentro da tela")
	_sem_sobreposicao([casa.get_node("Palco/ChipTempo"), casa.get_node("Palco/ChipStatus"), casa.get_node("Palco/Botoes")], contexto + " blocos")
	var visiveis: Array = casa.get_node("Palco/Botoes").get_children().filter(func(b): return b is Button and b.visible)
	_sem_sobreposicao(visiveis, contexto + " rodapé")
	for b in visiveis:
		var r: Rect2 = (b as Button).get_global_rect()
		verificar(r.size.y >= 28.0 and r.size.y <= 32.0 and r.size.x >= 44.0, "%s: %s com ~30 px de altura e alvo confortável (%s)" % [contexto, b.name, r.size])
		verificar((b as Button).icon != null, contexto + ": " + str(b.name) + " com ícone")
	var controles: Array = casa.get_node("Palco/ChipTempo/Itens/Controles").get_children()
	_sem_sobreposicao(controles, contexto + " controles de tempo")
	for b in controles:
		verificar(tempo.encloses((b as Control).get_global_rect()), contexto + ": " + str(b.name) + " dentro do relógio")
	_cabe(casa.get_node("%Data"), contexto + " data")
	_cabe(casa.get_node("%Hora"), contexto + " hora")
	_cabe(casa.get_node("%Saldo"), contexto + " saldo")
	for nome in ["EnergiaValor", "HumorValor", "EstresseValor"]:
		_cabe(casa.get_node("%" + nome), contexto + " " + nome)
	var medidores: Array = casa.get_node("Palco/ChipStatus/Itens/Medidores").get_children()
	_sem_sobreposicao(medidores, contexto + " medidores lado a lado")


func _selecionado(nome: String) -> bool:
	var b: Button = casa.get_node("%" + nome)
	var sb := b.get_theme_stylebox("normal") as StyleBoxFlat
	return sb != null and sb.bg_color.is_equal_approx(TemaHudV1.OURO)


func rodar() -> void:
	create_timer(120).timeout.connect(func():
		printerr("verificar_hud_v11 estourou o tempo")
		quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nvar dados: Dictionary = {}\nfunc escrever(d: Dictionary) -> Error:\n\tdados = d.duplicate(true)\n\treturn OK\nfunc ler() -> Dictionary:\n\treturn dados.duplicate(true)\nfunc tem_save() -> bool:\n\treturn not dados.is_empty()\nfunc apagar() -> void:\n\tdados = {}\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	game = root.get_node("Game")
	var settings: Node = root.get_node("Settings")
	var velocidade_antes: String = settings.velocidade_tempo
	var reduzir_antes: bool = settings.reduzir_movimento
	settings.reduzir_movimento = true
	game.state = Simulation.nova_partida({"semente": 42, "origem": "faculdade"})
	game.chegada_pendente = false
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	casa = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	await acomodar(10)
	# O relógio fica parado: o verificador muda valores à mão e não deve rodar simulação.
	game.rodando = false

	verificar(casa.get_node("%Data").text == GameClock.formatar_data_compacta(game.state.dia), "data compacta com ano")
	verificar(casa.get_node("%Data").text.ends_with("/24"), "ano na data (" + casa.get_node("%Data").text + ")")
	verificar(not casa.get_node("Palco/ChipTempo").get_theme_stylebox("panel") is StyleBoxTexture, "relógio sem moldura do celular")
	verificar(not casa.get_node("Palco/ChipStatus").get_theme_stylebox("panel") is StyleBoxTexture, "indicadores sem moldura do celular")
	var borda := (casa.get_node("Palco/ChipStatus").get_theme_stylebox("panel") as StyleBoxFlat)
	verificar(borda != null and borda.border_width_left >= 1 and borda.border_width_left <= 2, "borda roxa de 1–2 px")
	verificar(casa.get_node_or_null("Palco/ChipStatus/Itens/LinhaEnergia") == null, "sem barras grandes empilhadas")
	_geometria("inicial")
	await captura("01-hud-normal")

	# Seleção de tempo: só o controle ativo em dourado.
	for caso in [["Rapido", "rapido"], ["MuitoRapido", "muito_rapido"], ["Normal", "normal"]]:
		await _clicar(casa.get_node("%" + caso[0]))
		await acomodar(3)
		verificar(game.velocidade_id == caso[1], "clique em %s muda a velocidade" % caso[0])
		var dourados := ["Pausar", "Normal", "Rapido", "MuitoRapido"].filter(func(n): return _selecionado(n))
		verificar(dourados == [caso[0]], "só %s em dourado (%s)" % [caso[0], str(dourados)])
		if caso[0] == "MuitoRapido":
			await captura("02-velocidade-maxima")

	# Valores extremos.
	var s: GameState = game.state
	var extremos := [
		[0, 0, 0, 0, "03-zerado"],
		[99999999999, 100, 100, 100, "04-maximo"],
		[-1234567890, 1, 0, 100, "05-negativo"],
	]
	for e in extremos:
		s.saldo = int(e[0])
		s.energia = int(e[1])
		s.humor = int(e[2])
		s.estresse = int(e[3])
		casa._atualizar(s)
		await acomodar(4)
		_geometria("extremo %s" % e[4])
		verificar(is_equal_approx(casa.get_node("%Energia").value, float(e[1])) and is_equal_approx(casa.get_node("%Estresse").value, float(e[3])), "minibarras proporcionais em %s" % e[4])
		await captura(str(e[4]))

	# Emprego (Trabalhar no rodapé) e notificações.
	s.saldo = 150000
	s.energia = 64
	s.humor = 72
	s.estresse = 38
	s.emprego = {"empresa": "Codeify IT Services", "contrato": "PJ remoto", "dias_de_trabalho": [1, 2, 3, 4, 5]}
	for i in 3:
		s.mensagens.append({"id": "hud-%d" % i, "lida": false, "titulo": "Teste", "texto": "", "dia": s.dia, "minuto": s.minuto})
	casa._atualizar(s)
	casa._atualizar_notificacoes()
	await acomodar(6)
	var selo: Label = casa.get_node("%Celular").get_node("Selo")
	verificar(selo.visible and selo.text == "3", "selo de notificação com o número")
	verificar(casa.get_node("%Celular").text == "Celular", "texto do botão não muda com notificação")
	verificar(casa.get_node("Palco/Botoes").get_global_rect().grow(6).encloses(selo.get_global_rect()), "selo junto do botão, sem sair do rodapé")
	verificar(casa.get_node("Palco/Botoes/Trabalhar").visible, "Trabalhar aparece com emprego")
	_geometria("com emprego e notificação")
	await captura("06-rodape-completo")
	for i in 120:
		s.mensagens.append({"id": "hud-x%d" % i, "lida": false, "titulo": "Teste", "texto": "", "dia": s.dia, "minuto": s.minuto})
	casa._atualizar_notificacoes()
	await acomodar(4)
	verificar(selo.text == "99+", "selo limita a 99+")
	_cabe(selo, "selo 99+")
	for m in s.mensagens:
		m["lida"] = true
	casa._atualizar_notificacoes()
	await acomodar(2)
	verificar(not selo.visible, "sem mensagem, sem selo")

	# Teclado: foco alcança os controles de tempo e o rodapé.
	casa.get_node("%Rapido").grab_focus()
	await acomodar(2)
	verificar(root.gui_get_focus_owner() == casa.get_node("%Rapido"), "controle de tempo aceita foco")
	casa.get_node("%Celular").grab_focus()
	await acomodar(2)
	verificar(root.gui_get_focus_owner() == casa.get_node("%Celular"), "rodapé aceita foco")

	game.rodando = false
	# Trocar a velocidade grava user://config.cfg com todas as opções: devolve as do jogador.
	settings.reduzir_movimento = reduzir_antes
	game.definir_velocidade(velocidade_antes)
	settings.velocidade_tempo = velocidade_antes
	settings.salvar()
	casa.queue_free()
	await acomodar(4)
	print("HUD V1.1: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
