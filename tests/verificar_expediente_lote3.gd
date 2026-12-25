extends SceneTree
## Expediente V2, lote 3 (ADR 0025): videochamadas, convite da daily, XP e toast de nível.
##   godot --headless -s tests/verificar_expediente_lote3.gd
##   godot -s tests/verificar_expediente_lote3.gd -- --capturas
var falhas := 0
var game: Node
var cena: Control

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
		await create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		var tam := DisplayServer.window_get_size()
		var pasta := ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/expediente_v2_lote3/%dx%d/" % [tam.x, tam.y])
		DirAccess.make_dir_recursive_absolute(pasta)
		root.get_texture().get_image().save_png(pasta + nome + ".png")
		var extra := OS.get_environment("VIDA_CAPTURA_LOTE3")
		if extra != "":
			DirAccess.make_dir_recursive_absolute(extra)
			root.get_texture().get_image().save_png(extra.path_join(nome + ".png"))

func botoes_visiveis(no: Node) -> Array[Button]:
	var r: Array[Button] = []
	for b in no.find_children("*", "Button", true, false):
		if b.is_visible_in_tree():
			r.append(b)
	return r

func conferir_videochamada(nome: String) -> void:
	var v = cena._videochamada
	verificar(v.visible, "videochamada visível: " + nome)
	verificar(not cena._computador.visible, "desktop escondido na reunião: " + nome)
	var area: Rect2 = v.get_global_rect()
	var respostas: Array[Button] = v.respostas()
	verificar(respostas.size() == 3, "três respostas: " + nome)
	# Videochamada V3: a sala fica em v.chamada(); quadros por id (principal, voce, terceiro).
	var sala := v.chamada().get_node("Sala") as Control
	var rolagem := sala.get_node("Respostas") as Control
	for b in respostas:
		verificar(rolagem.get_global_rect().grow(1).encloses(b.get_global_rect()) or b.get_global_rect().position.y >= rolagem.get_global_rect().end.y, "resposta dentro da rolagem: " + nome)
	for quadro in ["principal", "voce"]:
		var q: Control = v.chamada().tile(quadro)
		verificar(q != null and area.encloses(q.get_global_rect()), "quadro %s dentro: %s" % [quadro, nome])
	var fala := sala.get_node_or_null("Fala") as Control
	verificar(fala != null and not fala.get_global_rect().intersects(rolagem.get_global_rect()), "fala não cobre respostas: " + nome)

func rodar() -> void:
	create_timer(180).timeout.connect(func(): quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	var settings := root.get_node("Settings")
	var reduzir_original: bool = settings.reduzir_movimento
	settings.reduzir_movimento = true
	game = root.get_node("Game")
	game.state = Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	var s: GameState = game.state
	s.dia = 8
	s.candidaturas = [{"id": "c1", "vaga": "v-teste", "empresa": "Firma da Daily Eterna", "cargo": "Dev Back-end Pleno", "stack": "back", "nivel": "pleno", "etapa": "contratada", "dia_resultado": 1}]
	s.emprego = {"candidatura": "c1", "empresa": "Firma da Daily Eterna", "stack": "back", "contrato": "PJ remoto", "inicio_dia": 1, "chefe": "nara"}
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	cena = load("res://scenes/trabalho/trabalho.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await acomodar()
	game.rodando = false
	# 1. Onboarding como videochamada.
	conferir_videochamada("onboarding")
	await captura("01-onboarding")
	cena._videochamada.respostas()[0].pressed.emit()
	await acomodar()
	verificar(s.trabalho["jornada"]["fase"] == "quadro", "onboarding responde pela videochamada")
	# 2. Ação que avança o relógio para na chamada; convite com participantes e relógio parado.
	var hora := int(s.trabalho["jornada"]["agenda_daily"]["hora"])
	game.acao_trabalho("almoco")
	await acomodar()
	verificar(s.minuto == hora, "almoço para na chamada da daily (%d/%d)" % [s.minuto, hora])
	var convite = game.get_node("ConviteDaily")
	verificar(convite._fundo.visible, "convite da daily aberto")
	verificar(convite._texto.text.contains("Firma da Daily Eterna") and convite._texto.text.contains("Na chamada"), "convite mostra empresa e participantes")
	verificar(convite._recusar.visible, "opção Não participar")
	verificar(convite._adiar.visible, "Adiar 5 minutos na primeira chamada")
	verificar(game.pausa_automatica(), "relógio congelado pela daily")
	await captura("02-convite-daily")
	convite._adiar.pressed.emit()
	await acomodar()
	verificar(s.trabalho["jornada"]["agenda_daily"]["status"] == "adiada", "adiar registra")
	verificar(not convite._fundo.visible, "convite fecha ao adiar")
	s.minuto = int(s.trabalho["jornada"]["agenda_daily"]["proxima"])
	Trabalho.atualizar(s)
	var eventos_daily: Array[String] = ["daily_convocada", "trabalho_atualizado"]
	game._emitir(eventos_daily)
	convite._atualizar(s)
	await acomodar()
	verificar(convite._fundo.visible, "segunda chamada abre o convite")
	verificar(not convite._adiar.visible, "Adiar some na segunda chamada")
	verificar(convite._entrar.visible and convite._recusar.visible, "entrar e não participar continuam")
	await captura("02b-segunda-chamada-sem-adiar")
	var minuto := s.minuto
	game.rodando = true
	await create_timer(0.5).timeout
	verificar(s.minuto == minuto, "relógio não anda com o convite aberto")
	convite._entrar.pressed.emit()
	await acomodar(12)
	verificar(s.trabalho["jornada"]["fase"] == "daily", "entra na daily")
	verificar(game.pausa_automatica(), "relógio parado durante a reunião")
	await create_timer(0.5).timeout
	verificar(s.minuto == minuto, "reunião não consome tempo real")
	game.rodando = false
	conferir_videochamada("daily")
	verificar(cena._videochamada.chamada().tile("terceiro") != null, "daily mostra o colega")
	await captura("03-daily")
	var saldo := int(s.trabalho["jornada"].get("saldo_acao", {}).get("minutos", 0))
	verificar(saldo > 0, "almoço interrompido guarda o saldo")
	cena._videochamada.respostas()[0].pressed.emit()
	await acomodar()
	verificar(s.trabalho["jornada"]["fase"] == "quadro", "daily volta ao quadro")
	verificar(s.minuto == minuto + Trabalho.DURACAO_DAILY + saldo, "daily custa 15 min e retoma o saldo da ação")
	verificar(not s.trabalho["jornada"].has("saldo_acao"), "saldo consumido depois da daily")
	verificar(not game.pausa_automatica(), "relógio volta depois da daily")
	# 3. XP e toast na área segura, sem cobrir HUD, indicadores nem botões.
	var toast = game.get_node("ToastProgresso")
	s.energia = 100
	game.acao_trabalho("tarefa", 1)
	await acomodar()
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	var xp := int(s.progressao["xp"])
	game.acao_trabalho("responder", int(d["correta"]))
	await acomodar(12)
	verificar(int(s.progressao["xp"]) > xp, "XP creditado")
	verificar(toast.visivel(), "toast de XP visível")
	var painel: Control = toast.painel()
	var tela := painel.get_viewport_rect()
	verificar(painel.get_global_rect().end.x <= tela.end.x and painel.get_global_rect().end.y <= tela.end.y, "toast dentro da tela")
	var segura: Rect2 = toast.area_segura()
	var escala := tela.size.x / 844.0
	var area := Rect2(segura.position * escala, segura.size * escala)
	verificar(area.grow(2).encloses(painel.get_global_rect()), "toast dentro da área segura")
	verificar(painel.mouse_filter == Control.MOUSE_FILTER_IGNORE, "toast não bloqueia toque")
	for b in botoes_visiveis(cena):
		verificar(not painel.get_global_rect().intersects(b.get_global_rect()), "toast não cobre botão: " + b.text.left(24))
	var indicadores := cena._computador._conteudo.get_node_or_null("Indicadores") as Control
	if indicadores != null:
		verificar(not painel.get_global_rect().intersects(indicadores.get_global_rect()), "toast não cobre indicadores")
	for rotulo in cena.find_children("*", "Label", true, false):
		if rotulo.is_visible_in_tree() and rotulo != toast._titulo and rotulo != toast._texto:
			verificar(not painel.get_global_rect().intersects(rotulo.get_global_rect()), "toast não cobre texto: " + str(rotulo.text).left(24))
	await captura("04-toast-xp")
	var faltam := Progressao.xp_limiar(Progressao.level(s) + 1) - int(s.progressao["xp"])
	game.conceder_xp(faltam, "teste:verificador-lote3")
	await create_timer(Engine.time_scale * 3.5).timeout
	await acomodar()
	verificar(toast.visivel() and toast._titulo.text.begins_with("Nível"), "toast de nível")
	await captura("05-toast-nivel")
	# 4. Não participar.
	s.trabalho["jornada"]["fase"] = "quadro"
	var a: Dictionary = s.trabalho["jornada"]["agenda_daily"]
	a["status"] = "convocada"
	a["alerta"] = true
	a["limite"] = s.minuto + 30
	convite._atualizar(s)
	await acomodar()
	convite._recusar.pressed.emit()
	await acomodar()
	verificar(a["status"] == "recusada", "Não participar registra")
	verificar(not convite._fundo.visible, "convite fecha")
	# 5. Distribuição inicial pendente bloqueia o expediente.
	cena.queue_free()
	await acomodar()
	game.state = Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	game.state.dia = 8
	game.state.emprego = {"candidatura": "c1", "empresa": "Firma da Daily Eterna", "stack": "back", "contrato": "PJ remoto", "inicio_dia": 1}
	game.state.minuto = 540
	game.chegada_pendente = false
	verificar(Progressao.gate_pendente(game.state), "distribuição pendente")
	verificar(not game.acao_trabalho("iniciar"), "expediente recusa iniciar")
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	current_scene = casa
	await acomodar(12)
	verificar(casa.em_gate(), "casa abre a distribuição inicial")
	verificar(not casa.em_introducao(), "save pendente não repete a chegada")
	# Com janela, a captura espera o toast da cena anterior sumir.
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		var restam := 0
		while toast.visivel() and restam < 20:
			await create_timer(0.25).timeout
			restam += 1
		verificar(not toast.visivel(), "toast some antes da captura da distribuição")
	await captura("06-distribuicao-pendente")
	casa.queue_free()
	settings.reduzir_movimento = reduzir_original
	print("Expediente V2 lote 3: %d falhas" % falhas)
	quit(0 if falhas == 0 else 1)
