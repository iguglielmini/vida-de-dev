extends SceneTree
## DevLab V1 no jogo real (ADR 0019): acesso pelo notebook, fluxo, save com falha e
## retentativa, cancelamento, modos práticos, histórico e saída. Cobre DL-01 a DL-20
## no que dá para verificar sem dispositivo.
##   godot --headless -s tests/verificar_devlab_jogo.gd
##   godot -s tests/verificar_devlab_jogo.gd -- --capturas            (janela 1688×780)
##   godot -s tests/verificar_devlab_jogo.gd -- --capturas --tam=844x390
var falhas := 0
var game: Node
var casa: Control
var ok_script: GDScript
var falha_script: GDScript

func _init() -> void:
	rodar.call_deferred()

func verificar(ok: bool, mensagem: String) -> void:
	if not ok:
		falhas += 1
		printerr("FALHA: " + mensagem)

func acomodar(n := 8) -> void:
	for i in n:
		await process_frame

func captura(nome: String) -> void:
	await acomodar()
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await create_timer(0.25).timeout
		await RenderingServer.frame_post_draw
		var tam := DisplayServer.window_get_size()
		var pasta := ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/devlab_v1/%dx%d/" % [tam.x, tam.y])
		DirAccess.make_dir_recursive_absolute(pasta)
		root.get_texture().get_image().save_png(pasta + nome + ".png")

func script_save(retorno: String) -> GDScript:
	var g := GDScript.new()
	g.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn %s\n" % retorno
	g.reload()
	return g

func lab() -> DevLab:
	var j = casa.devlab()
	return j.lab if j != null else null

func conferir_ctas(etapa: String) -> void:
	var l := lab()
	if l == null:
		verificar(false, "DevLab aberto: " + etapa)
		return
	var area := Rect2(l.get_global_rect().position, Vector2(844, 390) * l.get_global_transform().get_scale())
	for b in l.find_children("*", "Button", true, false):
		if not b.is_visible_in_tree() or b.get_parent() is Container:
			continue
		var r: Rect2 = b.get_global_rect()
		var escala: Vector2 = b.get_global_transform().get_scale()
		verificar(r.size.x >= 42 * escala.x - 0.5 and r.size.y >= 42 * escala.y - 0.5, "CTA ≥ 42×42 em %s: %s" % [etapa, b.text.left(24)])
		verificar(area.grow(1).encloses(r), "CTA dentro da tela em %s: %s" % [etapa, b.text.left(24)])

func correta(d: Dictionary) -> String:
	for a in d.get("alternativas", []):
		if str(a["classe"]) == "correta":
			return str(a["id"])
	return ""

func rodar() -> void:
	create_timer(60).timeout.connect(func(): quit(1))
	ok_script = script_save("OK")
	falha_script = script_save("ERR_CANT_CREATE")
	root.get_node("SaveSystem").set_script(ok_script)
	var settings := root.get_node("Settings")
	var reduzir: bool = settings.reduzir_movimento
	settings.reduzir_movimento = true
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--tam=") and DisplayServer.get_name() != "headless":
			var p := arg.trim_prefix("--tam=").split("x")
			DisplayServer.window_set_size(Vector2i(int(p[0]), int(p[1])))
	game = root.get_node("Game")
	game.state = Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	var s: GameState = game.state
	s.dia = 8
	s.minuto = 600
	s.energia = 100
	s.progressao["atributos"]["front"] = 60
	s.progressao["atributos"]["back"] = 60
	s.progressao["atributos"]["qa"] = 20
	game.chegada_pendente = false
	casa = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	current_scene = casa
	await acomodar(20)
	game.rodando = false

	# DL-01: acesso pelo notebook, bloqueio sem efeito, instância única.
	var acesso := casa.get_node_or_null("Palco/AcessoDevLab") as Button
	verificar(acesso != null, "área de toque no notebook")
	if acesso == null:
		quit(1)
		return
	verificar(acesso.size.x >= 42 and acesso.size.y >= 42, "área do notebook ≥ 42×42")
	await captura("00-quitinete-notebook")
	game.pausar(game.MOTIVO_MANUAL, game.TIPO_MANUAL)
	acesso.pressed.emit()
	await acomodar()
	verificar(casa.devlab() == null, "pausa manual bloqueia o DevLab")
	game.retomar(game.MOTIVO_MANUAL)
	var minuto := s.minuto
	acesso.pressed.emit()
	await acomodar()
	acesso.pressed.emit()
	await acomodar()
	verificar(casa.devlab() != null, "DevLab abre")
	if casa.devlab() != null:
		var z_janela: int = casa.devlab().z_index
		var z_casa := -RenderingServer.CANVAS_ITEM_Z_MAX
		for item in casa.get_node("Palco").find_children("*", "CanvasItem", true, false):
			var ci := item as CanvasItem
			if ci.visible and not casa.devlab().is_ancestor_of(ci) and ci != casa.devlab():
				z_casa = maxi(z_casa, ci.z_index)
		verificar(z_janela > z_casa, "móveis e personagem ficam atrás da janela (z %d > %d)" % [z_janela, z_casa])
		var chip := casa.find_child("AvisoChip", true, false) as Control
		verificar(chip == null or not chip.visible, "aviso antigo não cobre a janela")
	verificar(casa.get_node("Palco").find_children("DevLab", "", false, false).size() == 1, "uma instância só")
	verificar(game.pausa_automatica(), "relógio parado com o DevLab aberto")
	verificar(not casa.get_node("Palco/ChipTempo").visible and not casa.get_node("Palco/Botoes").visible, "HUD da quitinete escondida")
	verificar(s.minuto == minuto, "abrir não mexe no relógio")
	var l := lab()
	verificar(l.tela == "inicio", "abre no início")
	conferir_ctas("início")
	await captura("01-inicio")

	# DL-02 e DL-04: trilha só da área, faixas acima do atributo bloqueadas.
	l.mostrar_trilhas("front")
	await acomodar()
	var itens := 0
	var bloqueados := 0
	for b in l.find_children("*", "Button", true, false):
		if b.get_parent() is VBoxContainer and str(b.text).contains(" min · "):
			itens += 1
			if b.disabled:
				bloqueados += 1
	verificar(itens == 5, "trilha Front-end com 5 desafios (%d)" % itens)
	verificar(bloqueados == 2, "faixas 4 e 5 bloqueadas com Front-end 60 (%d)" % bloqueados)
	conferir_ctas("trilhas")
	await captura("02-trilhas-front")

	# DL-03, DL-05, DL-12: tentativa, seleção sem classificação, confirmação canônica.
	var xp := int(s.progressao["xp"])
	l.iniciar_pedido.emit("FE-01")
	await acomodar()
	verificar(l.tela == "desafio", "abre o desafio")
	var tentativa := str(l.sessao.tentativa)
	verificar(tentativa.begins_with("est-"), "tentativa com id do domínio")
	verificar(l._confirm.disabled, "confirmar desabilitado sem escolha")
	conferir_ctas("desafio quiz")
	await captura("03-debugger")
	l._select_option(correta(Estudos.desafio("FE-01")))
	verificar(not l._confirm.disabled, "confirmar habilita após escolher")
	var textos := ""
	for b in l.find_children("*", "Button", true, false):
		textos += b.text
	verificar(not textos.contains("correta") and not textos.contains("XP"), "nenhuma classificação antes de confirmar")
	l._confirm.pressed.emit()
	await acomodar()
	verificar(l.tela == "resultado", "resultado depois de gravar")
	verificar(int(s.progressao["xp"]) == xp + 15, "+15 XP aplicado uma vez")
	verificar(s.energia == 95, "energia −5")
	verificar(s.minuto == minuto + 20, "20 minutos consumidos (%d)" % (s.minuto - minuto))
	verificar(game.pausa_automatica(), "relógio volta a parar depois do custo")
	conferir_ctas("resultado")
	await captura("04-resultado")

	# DL-13: falha ao gravar mantém pendente, sem custo; retentativa aplica uma vez.
	l.iniciar_pedido.emit("BE-01")
	await acomodar()
	var d_be := Estudos.desafio("BE-01")
	l._select_option(correta(d_be))
	root.get_node("SaveSystem").set_script(falha_script)
	var energia := s.energia
	xp = int(s.progressao["xp"])
	l._confirm.pressed.emit()
	await acomodar()
	verificar(l._pending, "fica pendente quando o save falha")
	verificar(s.energia == energia and int(s.progressao["xp"]) == xp, "rollback: sem custo nem XP")
	verificar(l._message.visible, "mensagem de falha visível")
	var botoes_falha := l._base.find_children("*", "Button", true, false)
	var msg_rect: Rect2 = l._message.get_global_rect()
	var coberta := false
	for item in botoes_falha:
		var bt := item as Button
		if bt.visible and bt.get_global_rect().intersects(msg_rect):
			coberta = true
	verificar(not coberta and msg_rect.size.y <= 60.0, "mensagem de falha não fica sob o botão nem estoura a caixa")
	await captura("05-falha-ao-gravar")
	root.get_node("SaveSystem").set_script(ok_script)
	l._retry_commit()
	await acomodar()
	verificar(l.tela == "resultado", "retentativa conclui")
	verificar(int(s.progressao["xp"]) == xp + 15 and s.energia == energia - 5, "aplicado uma vez na retentativa")
	verificar(int(Estudos.estado(s)["historico"]["BE-01"]["tentativas"]) == 1, "uma tentativa registrada")

	# DL-06/07: layout muda um parâmetro por vez; reiniciar não cobra.
	l.iniciar_pedido.emit("FE-02")
	await acomodar()
	var antes: Dictionary = l._layout.duplicate()
	l._cycle("mobile", Estudos.desafio("FE-02")["config"]["mobile_cols"])
	await acomodar()
	verificar(l._layout["mobile"] != antes["mobile"] and l._layout["gap"] == antes["gap"], "layout muda só o campo tocado")
	conferir_ctas("layout")
	await captura("06-layout")
	energia = s.energia
	l._reset_layout()
	verificar(l._layout == antes and s.energia == energia, "reiniciar volta ao início sem custo")
	# DL-14: cancelar não cobra.
	l.cancelar_pedido.emit()
	await acomodar()
	verificar(s.energia == energia and l.tela == "trilhas", "cancelar não cobra e volta à trilha")
	verificar(Estudos.estado(s)["ativa"].is_empty(), "tentativa encerrada")

	# DL-08/09: system design sem duplicata nem self-loop.
	l.iniciar_pedido.emit("BE-03")
	await acomodar()
	l._pick_node("API")
	l._pick_node("API")
	verificar(l._edges.is_empty() and l._from == "", "tocar a mesma origem cancela")
	l._pick_node("API")
	l._pick_node("Fila")
	l._pick_node("API")
	l._pick_node("Fila")
	verificar(l._edges.is_empty(), "repetir o par remove a aresta")
	for par in [["API", "Fila"], ["Fila", "Worker"], ["Worker", "Dedup"], ["Dedup", "Banco"]]:
		l._pick_node(par[0])
		l._pick_node(par[1])
	conferir_ctas("system")
	await captura("07-system")
	l._undo_edge()
	verificar(l._edges.size() == 3, "desfazer remove a última")
	l.cancelar_pedido.emit()
	await acomodar()

	# DL-10/11: QA respeita o orçamento.
	l.iniciar_pedido.emit("QA-01")
	await acomodar()
	for id in ["limite", "negativo", "abaixo", "alto"]:
		l._toggle_case(id)
	verificar(l._cases.size() == 3, "não passa do orçamento")
	verificar(l._qa_buttons["alto"].disabled, "caso extra desabilitado no orçamento")
	conferir_ctas("qa")
	await captura("08-test-lab")
	l._limpar_cases()
	verificar(l._cases.is_empty() and l._confirm.disabled, "reiniciar limpa e desabilita confirmar")
	l.cancelar_pedido.emit()
	await acomodar()

	# Incident Room, Query Master e AI Lab abrem com evidências.
	for id in ["DO-01", "BE-02", "AI-01"]:
		var d := Estudos.desafio(id)
		if Estudos.motivo_desafio(s, d).is_empty():
			l.iniciar_pedido.emit(id)
			await acomodar()
			verificar(l.tela == "desafio", "abre %s (%s)" % [id, str(d["modo"])])
			await captura("09-%s-%s" % [str(d["modo"]), id])
			l.cancelar_pedido.emit()
			await acomodar()

	# DL-17: histórico não paga.
	xp = int(s.progressao["xp"])
	l.mostrar_historico()
	await acomodar()
	verificar(int(s.progressao["xp"]) == xp, "histórico não paga XP")
	conferir_ctas("histórico")
	await captura("10-historico")

	# DL-19: voltar à quitinete restaura HUD e relógio.
	l.mostrar_inicio()
	l.sair_pedido.emit()
	await acomodar()
	verificar(casa.devlab() == null, "DevLab fecha")
	verificar(casa.get_node("Palco/ChipTempo").visible and casa.get_node("Palco/Botoes").visible, "HUD volta")
	verificar(not game.pausa_automatica(), "relógio liberado ao sair")

	# App Estudos do celular abre o mesmo DevLab (guarda o celular antes).
	casa._abrir_celular()
	await acomodar()
	var cel: Node = casa.get_node_or_null("Palco/Celular")
	verificar(cel != null, "celular abre")
	if cel != null:
		var home: Node = null
		for n in cel.find_children("*", "", true, false):
			if n.has_method("_abrir_estudos"):
				home = n
				break
		verificar(home != null, "home do celular com app Estudos")
		if home != null:
			home.call("_abrir_estudos")
		for i in 90:
			if casa.devlab() != null:
				break
			await process_frame
		verificar(casa.devlab() != null, "Estudos no celular abre o DevLab")
		verificar(not casa.has_node("Palco/Celular"), "celular guardado ao abrir o DevLab")
		verificar(not casa.get_node("Palco/ChipTempo").visible, "HUD escondida com o DevLab do celular")
		if casa.devlab() != null:
			casa.devlab().fechar()
			await acomodar()
		verificar(casa.devlab() == null and casa.get_node("Palco/ChipTempo").visible, "fecha e devolve a HUD")
	settings.reduzir_movimento = reduzir
	print("DevLab no jogo: %d falhas" % falhas)
	quit(0 if falhas == 0 else 1)
