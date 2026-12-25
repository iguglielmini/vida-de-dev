extends SceneTree
## Videochamada V3 (ADR 0025): reuniões do expediente na tela real do jogo, com entrada real
## (Input.parse_input_event: clique, toque e teclado), geometria contra referencia/videochamada_v3/
## layout.json, aparência real (Paper Doll) e fluxo do expediente (relógio, retorno ao quadro e ao
## desafio, encerramento com confirmação, clique duplo, nada clicável por trás).
##
##   godot --headless -s tests/verificar_videochamada_v3.gd
##   godot --resolution 844x390 -s tests/verificar_videochamada_v3.gd -- --capturas
##   godot --resolution 1688x780 -s tests/verificar_videochamada_v3.gd -- --capturas --gif
## Capturas em _arquivo_local/relatorios_validacao/videochamada_v3/<largura>x<altura>/.

const PASTA := "res://_arquivo_local/relatorios_validacao/videochamada_v3/"
const V3 := preload("res://ui/videochamada_v3/videochamada_v3.gd")

var falhas := 0
var checagens := 0
var game: Node
var settings: Node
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


func _f(n := 3) -> void:
	for i in n:
		await process_frame


func _assentar() -> void:
	await _f(4)
	if _janela():
		await create_timer(0.25).timeout


func _pasta() -> String:
	var tam := DisplayServer.window_get_size() if _janela() else Vector2i(844, 390)
	return PASTA + "%dx%d/" % [tam.x, tam.y]


func captura(nome: String) -> void:
	await _assentar()
	if not (_capturas and _janela()):
		return
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	var pasta := ProjectSettings.globalize_path(_pasta())
	DirAccess.make_dir_recursive_absolute(pasta)
	root.get_texture().get_image().save_png(pasta + nome + ".png")


func _ao_quadro() -> void:
	if not _gravando:
		return
	_contagem += 1
	if _contagem % 3 != 0:
		return
	var dir := ProjectSettings.globalize_path(_pasta() + "quadros")
	DirAccess.make_dir_recursive_absolute(dir)
	root.get_texture().get_image().save_png(dir.path_join("quadro_%04d.png" % _quadro))
	_quadro += 1


func _gravar(ligado: bool) -> void:
	_gravando = ligado and _gif and _capturas and _janela()


func _pausa_gif(segundos: float) -> void:
	if _gravando:
		await create_timer(segundos).timeout


# ---------- Entrada real ----------

func _na_janela(p: Vector2) -> Vector2:
	return root.get_final_transform() * p


func _mouse_movimento(p: Vector2) -> void:
	var m := InputEventMouseMotion.new()
	m.position = _na_janela(p)
	m.global_position = m.position
	Input.parse_input_event(m)
	await _f(2)


func _mouse_botao(p: Vector2, apertado: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = apertado
	e.position = _na_janela(p)
	e.global_position = e.position
	if apertado:
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(e)
	await _f(2)


func _clicar_em(p: Vector2) -> void:
	await _mouse_movimento(p)
	await _mouse_botao(p, true)
	await _pausa_gif(0.08)
	await _mouse_botao(p, false)
	await _assentar()


func _visivel(c: Control) -> Rect2:
	var r := c.get_global_rect()
	var pai := c.get_parent()
	while pai:
		if pai is ScrollContainer:
			r = r.intersection((pai as Control).get_global_rect())
		pai = pai.get_parent()
	return r


func _clicar(c: Control, rotulo := "") -> void:
	verificar(c != null and c.is_visible_in_tree(), "alvo visível para clicar: " + rotulo)
	if c != null:
		await _clicar_em(_visivel(c).get_center())


## Dois cliques seguidos no mesmo ponto, sem esperar a tela reagir.
func _clique_duplo(c: Control) -> void:
	var p := _visivel(c).get_center()
	await _mouse_movimento(p)
	for i in 2:
		await _mouse_botao(p, true)
		await _mouse_botao(p, false)
	await _assentar()


func _tocar(c: Control, rotulo := "") -> void:
	verificar(c != null and c.is_visible_in_tree(), "alvo visível para tocar: " + rotulo)
	if c == null:
		return
	var p := _na_janela(_visivel(c).get_center())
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
	await _pausa_gif(0.15)


func _roda(c: Control, passos: int) -> void:
	var p := _visivel(c).get_center()
	await _mouse_movimento(p)
	for i in passos:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_DOWN
		e.pressed = true
		e.factor = 1.0
		e.position = _na_janela(p)
		e.global_position = e.position
		Input.parse_input_event(e)
		var s := e.duplicate()
		s.pressed = false
		Input.parse_input_event(s)
		await _f(1)
	await _assentar()


# ---------- Montagem ----------

const PERSONAGEM := {"nome": "Ana", "sexo": "m", "corpo": "medio", "altura": "medio", "pele": "c08552",
	"cabelo": "cacheado", "cor_cabelo": "3b2418", "barba": true, "barba_estilo": "longa",
	"peca": "camiseta", "cor_roupa": "2a2a35", "cor_calca": "34508a"}


func preparar(chefe: String, colega: int, personagem: Dictionary = PERSONAGEM) -> GameState:
	if cena != null and is_instance_valid(cena):
		cena.queue_free()
		await _f(2)
	var conv = game.get_node_or_null("ConviteDaily")
	if conv != null:
		conv._fundo.hide()
	game.limpar_pausas()
	game.state = Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	var s: GameState = game.state
	s.dia = 8
	s.personagem = personagem.duplicate()
	s.candidaturas = [{"id": "c1", "vaga": "v-teste", "empresa": "VendeEx", "cargo": "Dev Back-end Pleno", "stack": "back", "nivel": "pleno", "etapa": "contratada", "dia_resultado": 1}]
	s.emprego = {"candidatura": "c1", "empresa": "VendeEx", "stack": "back", "contrato": "PJ remoto", "inicio_dia": 1, "chefe": chefe}
	s.minuto = 540
	s.energia = 100
	Trabalho.agir(s, "iniciar")
	s.trabalho["jornada"]["colega"] = colega
	return s


func abrir_cena() -> void:
	cena = load("res://scenes/trabalho/trabalho.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await _assentar()
	game.rodando = false


func video():
	return cena._videochamada


func chamada() -> VideochamadaV3:
	return cena._videochamada.chamada()


func sala() -> Control:
	return chamada().get_node("Sala") as Control


## Retângulo no palco lógico 844×390 (o palco fica centralizado em telas mais largas).
func local(c: Control) -> Rect2:
	var r := c.get_global_rect()
	r.position -= chamada().get_global_rect().position
	return r


func perto(r: Rect2, esperado: Rect2, folga := 1.0) -> bool:
	return absf(r.position.x - esperado.position.x) <= folga and absf(r.position.y - esperado.position.y) <= folga \
		and absf(r.size.x - esperado.size.x) <= folga and absf(r.size.y - esperado.size.y) <= folga


func modulacao(c: CanvasItem) -> Color:
	var m := Color.WHITE
	var no: Node = c
	while no != null:
		if no is CanvasItem:
			m *= (no as CanvasItem).modulate
			if no == c:
				m *= c.self_modulate
		no = no.get_parent()
	return m


# ---------- Conferências ----------

func conferir_layout(nome: String) -> void:
	var v := chamada()
	verificar(video().visible and v.is_visible_in_tree(), "videochamada visível: " + nome)
	verificar(perto(local(sala()), Rect2(0, 0, 844, 390)), "sala ocupa o palco: " + nome)
	verificar(perto(local(sala().get_node("Titulo")), V3.R_TITULO), "título no retângulo: " + nome)
	verificar(perto(local(sala().get_node("Horario")), V3.R_HORARIO), "horário no retângulo: " + nome)
	verificar(perto(local(sala().get_node("Fala")), V3.R_FALA), "fala no retângulo: " + nome)
	verificar(perto(local(sala().get_node("Respostas")), V3.R_RESPOSTAS), "respostas no retângulo: " + nome)
	for par in [["Microfone", V3.R_MICROFONE], ["Camera", V3.R_CAMERA], ["Encerrar", V3.R_ENCERRAR], ["Instrucao", V3.R_INSTRUCAO]]:
		var c := sala().get_node(str(par[0])) as Control
		verificar(perto(local(c), par[1]), "%s no rodapé: %s" % [par[0], nome])
		verificar(local(c).position.y > V3.DIVISOR_RODAPE_Y and local(c).end.y <= 390, "%s dentro do rodapé: %s" % [par[0], nome])
	var respostas := local(sala().get_node("Respostas"))
	verificar(respostas.end.y <= V3.DIVISOR_RODAPE_Y, "respostas não invadem o rodapé: " + nome)
	verificar(not local(sala().get_node("Fala")).intersects(respostas), "fala não cobre respostas: " + nome)
	# Um único cabeçalho: nada do expediente aparece junto da reunião.
	verificar(not cena._titulo.visible and not cena._hud.visible, "sem título e HUD do expediente: " + nome)
	verificar(not cena._rodape.visible, "sem rodapé global: " + nome)
	for b in cena.find_children("*", "Button", true, false):
		if (b as Control).is_visible_in_tree():
			verificar(v.is_ancestor_of(b), "nenhum botão do expediente por trás: " + str(b.name) + " " + nome)
	# Rótulos de linha única no cabeçalho.
	for n in ["Titulo", "Horario", "AoVivo", "Falante", "Instrucao"]:
		var l := sala().get_node(n) as Label
		verificar(l.autowrap_mode == TextServer.AUTOWRAP_OFF and l.get_line_count() <= 1, "%s sem quebra: %s" % [n, nome])
	conferir_quadros(nome)
	conferir_alternativas(nome)


func conferir_quadros(nome: String, com_figuras := true) -> void:
	var v := chamada()
	var ids := v.ids()
	verificar(ids.size() >= 2 and ids.size() <= 3, "2 ou 3 câmeras: " + nome)
	var rects: Array[Rect2] = []
	for id in ids:
		var t := v.tile(id)
		var r := local(t)
		verificar(r.position.x >= 18 and r.end.x <= 350 and r.position.y >= 57 and r.end.y <= 331, "câmera %s na coluna esquerda: %s" % [id, nome])
		for outro in rects:
			verificar(not outro.intersects(r), "câmeras não se sobrepõem: %s %s" % [id, nome])
		rects.append(r)
		verificar(t.clip_contents and v.slot_camera(id).clip_contents, "câmera %s recorta o retrato: %s" % [id, nome])
		var l := v.legenda(id)
		var lr := local(l)
		verificar(absf(lr.size.y - V3.LEGENDA_ALTURA) <= 0.5, "legenda %s com 22 px: %s" % [id, nome])
		verificar(absf(lr.size.x - (r.size.x - 2 * V3.LEGENDA_MARGEM)) <= 0.5 and r.encloses(lr), "legenda %s com largura do quadro: %s" % [id, nome])
		verificar(absf(lr.end.y - (r.end.y - 1)) <= 1.0, "legenda %s no rodapé do quadro: %s" % [id, nome])
		verificar(l.autowrap_mode == TextServer.AUTOWRAP_OFF and l.get_line_count() <= 1, "legenda %s em uma linha: %s" % [id, nome])
		verificar(l.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT and l.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS, "legenda %s à esquerda com reticências: %s" % [id, nome])
		if not com_figuras:
			continue
		var fig: FiguraPersonagem = video().figura(id)
		verificar(fig != null, "figura no quadro %s: %s" % [id, nome])
		if fig == null:
			continue
		var vazio := true
		for f in v.slot_camera(id).find_children("Figura", "FiguraPersonagem", true, false):
			vazio = false
		verificar(not vazio, "quadro %s sem tile vazio: %s" % [id, nome])
		verificar(modulacao(fig) == Color.WHITE, "figura %s sem tinta escura (%s): %s" % [id, str(modulacao(fig)), nome])
		if (v.slot_camera(id) as Control).visible:
			conferir_rosto(id, fig, nome)
	if ids.size() == 2:
		verificar(perto(local(v.tile(ids[1])), V3.R_SECUNDARIA_DUAS), "duas câmeras: a segunda usa a largura toda: " + nome)


## Âncora de rosto da Entrevista V2: escala inteira uniforme, olhos centrados no quadro e na
## faixa superior-média, ombros acima da legenda; nunca o BonecoDev numa aparência completa.
func conferir_rosto(id: String, fig: FiguraPersonagem, nome: String) -> void:
	var a := fig.aparencia
	if CatalogoPaper.combinacao_pronta(a):
		verificar(fig.usa_paper(), "%s usa Paper Doll (%s): %s" % [id, str(a.get("cabelo")), nome])
	if not fig.usa_paper():
		return
	var busto := fig.get_parent() as Control
	verificar(busto.scale.x == busto.scale.y and busto.scale.x == floorf(busto.scale.x), "%s escala inteira uniforme: %s" % [id, nome])
	if id == "principal":
		verificar(busto.scale.x == 2.0, "%s principal em 2×: %s" % [id, nome])
	else:
		verificar(busto.scale.x == 1.0, "%s secundária na escala atual: %s" % [id, nome])
	var k := busto.scale.x
	var pontos := ContratoPersonagem.ancoras(str(a.get("sexo", "m")), str(a.get("corpo", "medio")), "medio")
	var dy := CatalogoPaper.deslocamento_cabeca(str(a.get("altura", "medio")))
	var olho_x := ((pontos["olho_esquerdo"] as Vector2i).x + (pontos["olho_direito"] as Vector2i).x) * 0.5
	var olho_y := float((pontos["olho_esquerdo"] as Vector2i).y + dy)
	var ombro_y := float((pontos["ombro_esquerdo"] as Vector2i).y + dy)
	var area := chamada().area_retrato(id)
	var cx := (fig.position.x + olho_x) * k
	var oy := (fig.position.y + olho_y) * k
	var sy := (fig.position.y + ombro_y) * k
	verificar(absf(cx - area.x * 0.5) <= k + 1, "%s centro do rosto no quadro (%.1f/%.1f): %s" % [id, cx, area.x * 0.5, nome])
	verificar(oy >= area.y * 0.3 and oy <= area.y * 0.5, "%s olhos na faixa superior-média (%.1f de %.1f): %s" % [id, oy, area.y, nome])
	verificar(sy <= area.y, "%s ombros acima da legenda (%.1f de %.1f): %s" % [id, sy, area.y, nome])


func conferir_alternativas(nome: String) -> void:
	var r := local(sala().get_node("Respostas"))
	var largura_min := r.size.x - V3.RESERVA_ROLAGEM - 1
	for b in chamada().respostas():
		verificar(b.size.y >= V3.RESPOSTA_MIN, "alternativa com 42 px: " + nome)
		verificar(b.size.y + 0.5 >= b.get_combined_minimum_size().y, "alternativa cresce com o texto: " + nome)
		verificar(b.size.x >= largura_min - 12, "alternativa com largura total (%.0f): %s" % [b.size.x, nome])
		verificar(b.autowrap_mode != TextServer.AUTOWRAP_OFF and not b.clip_text, "alternativa quebra linha sem cortar: " + nome)
		verificar(b.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING, "alternativa sem reticências: " + nome)


# ---------- Roteiro ----------

func rodar() -> void:
	create_timer(420).timeout.connect(func(): printerr("tempo esgotado"); quit(1))
	var args := OS.get_cmdline_user_args()
	_capturas = args.has("--capturas")
	_gif = args.has("--gif")
	process_frame.connect(_ao_quadro)
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	settings = root.get_node("Settings")
	var reduzir_original: bool = settings.reduzir_movimento
	settings.reduzir_movimento = true
	game = root.get_node("Game")
	await onboarding_e_daily()
	await daily_interrompe_desafio()
	await conversa_um_a_um()
	await call_do_colega()
	await onboarding_encerrar()
	await textos_longos()
	await personalizacoes()
	await tito_no_paper_doll()
	await movimento_ligado()
	settings.reduzir_movimento = reduzir_original
	if cena != null and is_instance_valid(cena):
		cena.queue_free()
	print("Videochamada V3: %d checagens, %d falhas" % [checagens, falhas])
	quit(0 if falhas == 0 else 1)


func onboarding_e_daily() -> void:
	var s := await preparar("iris", 1)
	await abrir_cena()
	verificar(s.trabalho["jornada"]["fase"] == "onboarding", "começa no onboarding")
	conferir_layout("onboarding")
	verificar(chamada().ids().size() == 2, "onboarding com duas câmeras")
	verificar(not game.relogio_anda(), "relógio parado no onboarding")
	verificar(game.tem_motivo(game.MOTIVO_REUNIAO), "motivo reunião ativo no onboarding")
	await captura("01-onboarding")
	# Resposta por clique real.
	await _clicar(chamada().respostas()[0], "onboarding 0")
	verificar(s.trabalho["jornada"]["fase"] == "quadro", "onboarding respondido volta ao quadro")
	verificar(not video().visible, "videochamada fecha")
	verificar(cena._rodape.visible, "rodapé restaurado")
	verificar(cena._computador.visible, "quadro de volta")
	verificar(not cena._titulo.visible and not cena._hud.visible, "kanban sem título e HUD duplicados")
	verificar(not game.tem_motivo(game.MOTIVO_REUNIAO), "motivo reunião liberado")
	await captura("02-retorno-ao-quadro")
	# Almoço para na chamada da daily (regra do lote 3) e abre o convite.
	var hora := int(s.trabalho["jornada"]["agenda_daily"]["hora"])
	game.acao_trabalho("almoco")
	await _assentar()
	verificar(s.minuto == hora, "almoço para na chamada da daily")
	var convite = game.get_node("ConviteDaily")
	verificar(convite._fundo.visible, "convite aberto")
	await _clicar(convite._entrar, "entrar na daily")
	verificar(s.trabalho["jornada"]["fase"] == "daily", "entra na daily pelo convite")
	var minuto := s.minuto
	var confianca := int(s.trabalho["confianca"])
	var saldo := int(s.trabalho["jornada"].get("saldo_acao", {}).get("minutos", 0))
	game.rodando = true
	await create_timer(0.4).timeout
	verificar(s.minuto == minuto, "relógio parado durante a daily")
	game.rodando = false
	conferir_layout("daily")
	var v := chamada()
	verificar(str(v.ids()) == str(["principal", "voce", "terceiro"]), "daily: Íris, você e o colega")
	verificar(v.legenda("principal").text == "Íris • Head de Engenharia", "legenda da Íris com cargo: " + v.legenda("principal").text)
	verificar(v.legenda("voce").text == "Você", "legenda do jogador")
	verificar(v.legenda("terceiro").text.begins_with("Beto"), "legenda do Beto: " + v.legenda("terceiro").text)
	verificar(video().figura("terceiro").usa_paper(), "Beto no Paper Doll, não no BonecoDev")
	verificar(video().figura("principal").usa_paper(), "Íris no Paper Doll")
	verificar(v.destacado() == "principal", "quem fala em destaque")
	verificar((sala().get_node("Titulo") as Label).text == "DAILY • VENDEEX", "título da daily")
	verificar((sala().get_node("Falante") as Label).text == "Íris • Sua vez", "quem fala")
	await captura("03-daily")
	# Teclado: foco visível e a lista segue o foco.
	verificar(v.respostas()[0].has_focus(), "foco na primeira alternativa")
	_gravar(true)
	await _tecla(KEY_DOWN)
	await _tecla(KEY_DOWN)
	verificar(v.respostas()[2].has_focus(), "seta para baixo chega à terceira alternativa")
	verificar(_visivel(v.respostas()[2]).size.y >= v.respostas()[2].size.y - 1, "alternativa focada inteira na rolagem")
	await captura("04-foco-teclado")
	await _tecla(KEY_UP)
	await _tecla(KEY_UP)
	_gravar(false)
	# Microfone e câmera simulados.
	await _clicar(sala().get_node("Microfone"), "microfone")
	verificar(not v.microfone_ligado() and (v.tile("voce").get_node("Mudo") as Control).visible, "microfone desligado mostra o ícone")
	await _clicar(sala().get_node("Camera"), "câmera")
	verificar(not v.camera_ligada() and (v.tile("voce").get_node("CameraDesligada") as Control).visible, "câmera desligada mostra o ícone")
	verificar(not v.slot_camera("voce").visible, "câmera desligada esconde o retrato, sem escurecer")
	await captura("05-microfone-camera")
	await _clicar(sala().get_node("Microfone"), "microfone de novo")
	await _clicar(sala().get_node("Camera"), "câmera de novo")
	verificar(v.microfone_ligado() and v.camera_ligada() and v.slot_camera("voce").visible, "microfone e câmera religados")
	verificar(s.trabalho["jornada"]["fase"] == "daily" and int(s.trabalho["confianca"]) == confianca, "microfone e câmera não mexem na regra")
	# Clique onde ficavam os botões globais: nada acontece por trás.
	var cena_antes := current_scene
	var origem := chamada().get_global_rect().position
	# Onde ficavam "Celular", "Pausar" e "Salvar e menu", a sala do dev e o vão entre colunas.
	for p in [Vector2(316, 360), Vector2(524, 360), Vector2(732, 360), Vector2(100, 150), Vector2(358, 300)]:
		await _clicar_em(origem + p)
	verificar(current_scene == cena_antes and cena.get_node("Palco").get_node_or_null("Celular") == null, "clique por trás não abre celular nem troca de cena")
	verificar(s.trabalho["jornada"]["fase"] == "daily" and s.minuto == minuto, "clique por trás não age no expediente")
	# Encerrar: a daily é obrigatória; o botão fica desligado e o motivo aparece.
	var encerrar := sala().get_node("Encerrar") as Button
	verificar(encerrar.disabled and not v.encerrar_livre(), "daily desliga o encerrar")
	verificar((sala().get_node("Instrucao") as Label).text.contains("obrigatória"), "daily informa o motivo")
	await _clicar(encerrar, "encerrar desligado")
	verificar(not v.confirmacao_aberta(), "encerrar desligado não abre confirmação")
	await captura("06-encerrar-daily")
	await _tecla(KEY_ESCAPE)
	verificar(not v.confirmacao_aberta() and s.trabalho["jornada"]["fase"] == "daily", "Esc na daily não encerra")
	# Clique duplo: um efeito só.
	await _clique_duplo(v.respostas()[0])
	verificar(s.trabalho["jornada"]["fase"] == "quadro", "daily volta ao quadro")
	verificar(s.minuto == minuto + Trabalho.DURACAO_DAILY + saldo, "daily custa 15 min uma vez e retoma o saldo (%d)" % s.minuto)
	verificar(int(s.trabalho["confianca"]) == confianca + 2, "confiança aplicada uma vez")
	verificar(str(s.trabalho["jornada"]["agenda_daily"]["status"]) == "concluida", "daily concluída")
	verificar(cena._computador.visible and cena._rodape.visible, "volta ao quadro com o rodapé")
	await captura("07-daily-retorno-ao-quadro")


func daily_interrompe_desafio() -> void:
	var s := await preparar("iris", 1)
	Trabalho.agir(s, "onboarding", 0)
	await abrir_cena()
	# Como em test_daily_no_meio_do_minigame_preserva_o_desafio: abre o bloco longe da daily e
	# depois traz a chamada para dentro do minigame.
	var a: Dictionary = s.trabalho["jornada"]["agenda_daily"]
	s.minuto = 600
	a["hora"] = 700
	a["proxima"] = 700
	a["limite"] = 730
	var tarefas: Array = s.trabalho["sprint"]["tarefas"]
	var indice := -1
	for i in tarefas.size():
		if tarefas[i]["etapa"] != "concluida":
			indice = i
			break
	game.acao_trabalho("tarefa", indice)
	await _assentar()
	verificar(s.trabalho["jornada"]["fase"] == "desafio", "desafio aberto")
	var desafio: Dictionary = s.trabalho["jornada"]["desafio"].duplicate(true)
	await captura("08-desafio-antes")
	s.minuto = 610
	a["hora"] = 610
	a["proxima"] = 610
	a["limite"] = 640
	var eventos: Array[String] = []
	eventos.append_array(Trabalho.atualizar(s))
	eventos.append("trabalho_atualizado")
	game._emitir(eventos)
	# Celular aberto por cima do desafio quando a daily chama.
	cena._abrir_celular()
	await _assentar()
	var celular := cena.get_node("Palco/Celular") as Control
	verificar(celular != null and celular.visible, "celular aberto antes da daily")
	var convite = game.get_node("ConviteDaily")
	convite._atualizar(s)
	await _assentar()
	verificar(convite._fundo.visible, "daily chama durante o desafio")
	await _clicar(convite._entrar, "entrar na daily durante o desafio")
	verificar(s.trabalho["jornada"]["fase"] == "daily", "daily interrompe o desafio")
	verificar(video().visible and not cena._computador.visible, "desafio fica por trás da reunião")
	verificar(not celular.visible and celular.process_mode == Node.PROCESS_MODE_DISABLED, "celular escondido e inativo na reunião")
	for camada in celular.find_children("*", "CanvasLayer", false, false):
		verificar(not (camada as CanvasLayer).visible, "camada do celular escondida na reunião")
	verificar(cena.get_node("Palco").get_child(-1) == video(), "reunião por cima do celular")
	await _tecla(KEY_ESCAPE)
	verificar(not chamada().confirmacao_aberta() and is_instance_valid(celular), "Esc na daily obrigatória não abre o celular")
	verificar(s.trabalho["jornada"]["fase"] == "daily", "Esc não encerra a daily")
	await _tocar(chamada().respostas()[1], "pedir ajuda por toque")
	verificar(s.trabalho["jornada"]["fase"] == "desafio", "volta ao mesmo desafio")
	var depois: Dictionary = s.trabalho["jornada"].get("desafio", {})
	verificar(str(depois.get("pergunta", "")) == str(desafio.get("pergunta", "")), "mesma pergunta do desafio")
	if desafio.has("prazo"):
		verificar(int(depois["prazo"]) == int(desafio["prazo"]) + Trabalho.DURACAO_DAILY, "prazo deslocado pelos 15 min")
	verificar(cena._computador.visible and not video().visible, "desafio de volta na tela")
	verificar(celular.visible and celular.process_mode == Node.PROCESS_MODE_INHERIT, "celular volta como estava")
	for camada in celular.find_children("*", "CanvasLayer", false, false):
		verificar((camada as CanvasLayer).visible, "camada do celular volta")
	celular.fechar()
	await _assentar()
	await captura("09-retorno-ao-desafio")


func conversa_um_a_um() -> void:
	var s := await preparar("iris", 0)
	Trabalho.agir(s, "onboarding", 0)
	s.trabalho["daily_pendente"] = true
	s.trabalho["daily_falta_dia"] = s.dia - 1
	s.trabalho["jornada"]["fase"] = "justificativa"
	await abrir_cena()
	conferir_layout("conversa 1:1")
	verificar(chamada().ids().size() == 2, "1:1 com duas câmeras")
	verificar((sala().get_node("Titulo") as Label).text == "CONVERSA • VENDEEX", "título da conversa")
	await captura("10-conversa-1a1")
	verificar((sala().get_node("Encerrar") as Button).disabled, "conversa obrigatória desliga encerrar")
	verificar((sala().get_node("Instrucao") as Label).text.contains("obrigatória"), "conversa informa o motivo")
	await _clicar(sala().get_node("Encerrar"), "encerrar a conversa")
	verificar(not chamada().confirmacao_aberta(), "conversa não abre confirmação de saída")
	var confianca := int(s.trabalho["confianca"])
	await _tocar(chamada().respostas()[0], "assumir por toque")
	verificar(s.trabalho["jornada"]["fase"] == "quadro", "conversa resolvida volta ao quadro")
	verificar(int(s.trabalho["confianca"]) == confianca + 2, "conversa aplica a regra uma vez")


func call_do_colega() -> void:
	var s := await preparar("nara", 2)
	Trabalho.agir(s, "onboarding", 0)
	s.trabalho["jornada"]["fase"] = "interrupcao"
	await abrir_cena()
	conferir_layout("call do colega")
	var v := chamada()
	verificar((v.tile("terceiro").get_node("CameraDesligada") as Control).visible, "gestor com câmera desligada")
	verificar(v.legenda("principal").text.begins_with("Lia"), "colega chama")
	await captura("11a-call-do-colega")
	await _clicar(sala().get_node("Encerrar"), "encerrar call")
	verificar(v.confirmacao_aberta(), "call pede confirmação")
	var sair := v.get_node("Confirmacao/Caixa").find_child("Sair", true, false) as Button
	verificar(sair.visible, "call tem saída: fingir que caiu")
	await captura("11-call-confirmar-saida")
	await _clicar(v.get_node("Confirmacao/Caixa").find_child("Voltar", true, false), "continuar na call")
	verificar(s.trabalho["jornada"]["fase"] == "interrupcao", "cancelar mantém a call")
	var confianca := int(s.trabalho["confianca"])
	var minuto := s.minuto
	await _clicar(sala().get_node("Encerrar"), "encerrar call de novo")
	await _clicar(v.get_node("Confirmacao/Caixa").find_child("Sair", true, false), "sair da call")
	verificar(s.trabalho["jornada"]["fase"] == "quadro", "sair aplica a resposta existente")
	verificar(int(s.trabalho["confianca"]) == confianca - 3 and s.minuto == minuto, "sair = fingir que caiu (−3, 0 min)")
	await captura("12-call-encerrada-quadro")


func onboarding_encerrar() -> void:
	var s := await preparar("beto", 3)
	await abrir_cena()
	var confianca := int(s.trabalho["confianca"])
	var minuto := s.minuto
	await _tecla(KEY_ESCAPE)
	verificar(chamada().confirmacao_aberta(), "Esc no onboarding pede confirmação")
	await _clicar(chamada().get_node("Confirmacao/Caixa").find_child("Sair", true, false), "sair do onboarding")
	verificar(s.trabalho["jornada"]["fase"] == "quadro" and not bool(s.trabalho["manual"]), "sair = pular o manual")
	verificar(int(s.trabalho["confianca"]) == confianca - 3 and s.minuto == minuto + 5, "pular custa 5 min e −3")


func textos_longos() -> void:
	await preparar("iris", 1)
	await abrir_cena()
	var v := chamada()
	v.configurar("Reunião de alinhamento estratégico", "Consultoria Sinérgica de Transformação Digital", "09:45", 15, [
		{"id": "principal", "nome": "Maria Aparecida dos Santos Albuquerque", "cargo": "Diretora Executiva de Engenharia de Plataforma", "cenario": "escritorio"},
		{"id": "voce", "nome": "Você", "cenario": "quitinete"},
		{"id": "terceiro", "nome": "Bartolomeu", "cargo": "Especialista Sênior em Observabilidade Distribuída", "cenario": "escritorio"}])
	var longa := "Antes de começar, preciso que você explique em detalhes o que fez ontem, o que pretende fazer hoje, quais dependências externas podem atrasar a entrega e como pretende comunicar os riscos para o time de produto, para o comercial e para a diretoria, sem esquecer do jurídico."
	var opcoes := []
	for i in 4:
		opcoes.append({"id": str(i), "texto": "Alternativa %d: responder com calma, explicando o contexto completo do impedimento, a dependência do outro time, o plano de contingência e o prazo realista, sem prometer o que não depende de você nem esconder o risco." % (i + 1)})
	v.mostrar_turno("Maria Aparecida dos Santos Albuquerque", longa, opcoes, "Bartolomeu: E se a gente fizesse uma reunião para decidir quando fazer a reunião de decisão?")
	await _assentar()
	# configurar() direto troca os quadros sem o adaptador: aqui só a geometria dos rótulos.
	conferir_quadros("texto longo", false)
	conferir_alternativas("texto longo")
	verificar(v.respostas().size() == 4, "quatro alternativas")
	var principal := v.legenda("principal")
	verificar(not principal.text.contains("Diretora"), "cargo longo não entra quando não cabe")
	verificar(principal.text == "Maria Aparecida dos Santos Albuquerque", "nome inteiro preservado")
	verificar(str(principal.tooltip_text).contains("Diretora Executiva"), "cargo fica na informação acessível")
	verificar(v.legenda("terceiro").text == "Bartolomeu", "cargo do colega longo some, nome fica")
	for b in v.respostas():
		verificar(b.text.ends_with("nem esconder o risco."), "alternativa inteira, sem truncar")
	var rolagem := sala().get_node("Respostas") as ScrollContainer
	verificar(rolagem.get_v_scroll_bar().visible, "lista longa rola")
	verificar(local(rolagem).end.y <= V3.DIVISOR_RODAPE_Y, "rodapé continua livre")
	var fala := sala().get_node("FalaScroll") as ScrollContainer
	verificar(fala.get_v_scroll_bar().visible, "fala longa rola")
	verificar(fala.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED and rolagem.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED, "sem rolagem horizontal")
	await captura("13-texto-longo-inicio")
	await _roda(fala, 3)
	verificar(fala.scroll_vertical > 0, "roda do mouse rola a fala")
	v.focar_primeira()
	await _f(2)
	for i in 3:
		await _tecla(KEY_DOWN)
	verificar(v.respostas()[3].has_focus(), "teclado chega à última alternativa")
	await _assentar()
	var ultimo := v.respostas()[3]
	verificar(rolagem.get_global_rect().grow(1).encloses(ultimo.get_global_rect()), "rolagem segue o foco até a última")
	await captura("14-texto-longo-fim")
	await _tecla(KEY_DOWN)
	verificar((sala().get_node("Microfone") as Button).has_focus(), "teclado sai da lista para o rodapé")


const APARENCIAS := [
	{"sexo": "f", "corpo": "magro", "altura": "alto", "pele": "5a3a24", "cabelo": "longo", "cor_cabelo": "1a1423", "oculos": true, "peca": "camisa", "cor_roupa": "8e5bd6"},
	{"sexo": "m", "corpo": "gordo", "altura": "baixo", "pele": "f2d0b0", "cabelo": "cacheado", "cor_cabelo": "c0652a", "barba": true, "barba_estilo": "longa", "peca": "camiseta", "cor_roupa": "3fa060"},
	{"sexo": "m", "corpo": "musculoso", "altura": "medio", "pele": "e9a070", "cabelo": "raspado", "barba": true, "barba_estilo": "bigode", "oculos": true, "peca": "moletom", "cor_roupa": "e0475a"},
	{"sexo": "f", "corpo": "medio", "altura": "baixo", "pele": "8a5a3a", "cabelo": "cacheado", "cor_cabelo": "1a1423", "peca": "camiseta", "cor_roupa": "f2c14e"},
	{"sexo": "m", "corpo": "magro", "altura": "alto", "pele": "c08552", "cabelo": "longo", "cor_cabelo": "3b2418", "barba": true, "barba_estilo": "curta", "peca": "camisa", "cor_roupa": "2a9d8f"},
]


func personalizacoes() -> void:
	for i in APARENCIAS.size():
		var aparencia: Dictionary = APARENCIAS[i]
		var s := await preparar(["iris", "nara", "beto", "iris", "nara"][i], i % Trabalho.COLEGAS.size(), aparencia)
		Trabalho.agir(s, "onboarding", 0)
		s.minuto = int(s.trabalho["jornada"]["agenda_daily"]["hora"])
		Trabalho.atualizar(s)
		Trabalho.agir(s, "entrar_daily")
		await abrir_cena()
		verificar(s.trabalho["jornada"]["fase"] == "daily", "daily para a aparência %d" % i)
		var pronta := CatalogoPaper.combinacao_pronta(Aparencia.normalizar(aparencia))
		verificar(pronta, "aparência %d tem arte: %s" % [i, str(CatalogoPaper.faltas_da_combinacao(Aparencia.normalizar(aparencia)))])
		conferir_quadros("aparência %d" % i)
		var fig: FiguraPersonagem = video().figura("voce")
		verificar(fig != null and fig.aparencia.get("pele") == aparencia["pele"] and fig.aparencia.get("cabelo") == aparencia["cabelo"], "aparência %d preservada no quadro" % i)
		await captura("15-personagem-%d" % i)


func tito_no_paper_doll() -> void:
	var s := await preparar("tito", 0)
	Trabalho.agir(s, "onboarding", 0)
	s.minuto = int(s.trabalho["jornada"]["agenda_daily"]["hora"])
	Trabalho.atualizar(s)
	Trabalho.agir(s, "entrar_daily")
	await abrir_cena()
	verificar(s.trabalho["jornada"]["fase"] == "daily", "daily com Tito")
	var fig: FiguraPersonagem = video().figura("principal")
	verificar(fig != null and fig.usa_paper(), "Tito no Paper Doll, não no BonecoDev")
	verificar(fig != null and str(fig.aparencia.get("cabelo", "")) == "curto", "Tito com corte curto do catálogo")
	verificar(fig != null and str(fig.aparencia.get("pele", "")) == "e9a070", "pele do Tito preservada")
	conferir_quadros("tito")
	await captura("17-tito")


## Movimento ligado: a figura fala e pisca; a reunião continua igual.
func movimento_ligado() -> void:
	settings.reduzir_movimento = false
	await preparar("iris", 1)
	await abrir_cena()
	_gravar(true)
	await create_timer(1.6 if _janela() else 0.1).timeout
	_gravar(false)
	conferir_layout("movimento ligado")
	await captura("16-movimento-ligado")
	settings.reduzir_movimento = true
