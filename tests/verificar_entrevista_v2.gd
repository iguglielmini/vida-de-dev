extends SceneTree
## Entrevista V2 (ADR 0023) com entrada real: mouse, toque, roda e teclado passam por
## Input.parse_input_event. Nenhuma resposta é escolhida chamando _responder() ou
## pressed.emit(). Fluxo real: casa → celular → Linkadão → Candidaturas → detalhe →
## "Entrar na chamada" → entrevista → diálogos → resultado → Voltar ao Linkadão (aba
## Candidaturas) → próxima entrevista (desligada antes do fim, com confirmação).
## Mede a geometria: cada região na posição do layout.json (nenhuma cresceu), tudo dentro
## da tela do notebook, alternativas como Button real ≥ 42 px, rolagem própria.
##
## Sem janela (lógica e geometria): godot --headless -s tests/verificar_entrevista_v2.gd
## Com janela, capturas e quadros do GIF:
##   godot -s tests/verificar_entrevista_v2.gd -- --escala=1 --capturas
##   godot -s tests/verificar_entrevista_v2.gd -- --escala=2 --capturas --gif
## Saída: _arquivo_local/relatorios_validacao/entrevista_v2/<escala>x/
## GIF: python3 tools/montar_gif_celular_v4.py --entrada entrevista_v2/2x/quadros \
##      --saida entrevista_v2/fluxo_entrevista_v2.gif --ms 33 --reduzir 2
## O save do jogador não é tocado (SaveSystem vira stub em memória).

const PASTA := "res://_arquivo_local/relatorios_validacao/entrevista_v2/"
const CENA := "res://scenes/entrevista/entrevista.tscn"
const CASA := "res://scenes/casa/casa.tscn"
const REGIOES := {
	"introducao": {"entrevistador": "Entrevistador", "jogador": "Jogador", "indicadores": "Indicadores", "dialogo": "Dialogo"},
	"conversa": {"entrevistador": "Entrevistador", "jogador": "Jogador", "indicadores": "Indicadores", "fala": "Fala", "respostas": "Respostas"},
	"encerramento": {"entrevistador": "Entrevistador", "jogador": "Jogador", "indicadores": "Indicadores", "status": "Status", "dialogo": "Dialogo"},
}
const COMUNS := {"microfone": "Microfone", "camera": "Camera", "encerrar": "Encerrar", "acao": "Acao"}

var _falhas: Array[String] = []
var _checagens := 0
var _game: Node
var _tema
var _status_v4
var _escala := 1
var _capturas := false
var _gif := false
var _gravando := false
var _quadro := 0
var _contagem := 0
var _cursor: TextureRect
var _pasta := ""
var _entrevista: Control


func _init() -> void:
	_rodar.call_deferred()


# ---------- Base (mesmo padrão do verificar_celular_v4_interacao) ----------

func _verificar(condicao: bool, mensagem: String) -> void:
	_checagens += 1
	if not condicao:
		_falhas.append(mensagem)
		printerr("FALHA: " + mensagem)


func _janela() -> bool:
	return DisplayServer.get_name() != "headless"


func _f(n := 3) -> void:
	for i in n:
		await process_frame


func _assentar() -> void:
	await _f(3)
	if _janela():
		await create_timer(0.4).timeout


func _capturar(nome: String) -> void:
	if not (_capturas and _janela()):
		return
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_pasta))
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(_pasta + nome + ".png"))


func _ao_quadro() -> void:
	if not _gravando:
		return
	_contagem += 1
	if _contagem % 2 != 0:
		return
	var dir := ProjectSettings.globalize_path(_pasta + "quadros")
	DirAccess.make_dir_recursive_absolute(dir)
	root.get_texture().get_image().save_png(dir.path_join("quadro_%04d.png" % _quadro))
	_quadro += 1


func _pausa_gif(segundos: float) -> void:
	if _gravando:
		await create_timer(segundos).timeout


func _na_janela(p: Vector2) -> Vector2:
	return root.get_final_transform() * p


func _mover_cursor(p: Vector2) -> void:
	if _cursor:
		_cursor.position = p - Vector2(1, 1)


func _mouse_movimento(p: Vector2) -> void:
	var m := InputEventMouseMotion.new()
	m.position = _na_janela(p)
	m.global_position = m.position
	Input.parse_input_event(m)
	_mover_cursor(p)
	await _f(2)


func _mouse_botao(p: Vector2, apertado: bool, botao := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = botao
	e.pressed = apertado
	e.position = _na_janela(p)
	e.global_position = e.position
	if apertado:
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if botao == MOUSE_BUTTON_LEFT else 0
	Input.parse_input_event(e)
	await _f(2)


func _clicar_em(p: Vector2) -> void:
	await _mouse_movimento(p)
	await _mouse_botao(p, true)
	await _pausa_gif(0.08)
	await _mouse_botao(p, false)
	await _assentar()


func _tocar_em(p: Vector2) -> void:
	_mover_cursor(p)
	var t := InputEventScreenTouch.new()
	t.index = 0
	t.position = _na_janela(p)
	t.pressed = true
	Input.parse_input_event(t)
	await _f(2)
	var s := InputEventScreenTouch.new()
	s.index = 0
	s.position = _na_janela(p)
	s.pressed = false
	Input.parse_input_event(s)
	await _assentar()


func _centro(c: Control) -> Vector2:
	return _visivel(c).get_center()


func _visivel(c: Control) -> Rect2:
	var r := c.get_global_rect()
	var pai := c.get_parent()
	while pai:
		if pai is ScrollContainer:
			r = r.intersection((pai as Control).get_global_rect())
		pai = pai.get_parent()
	return r


func _clicar(c: Control) -> void:
	_verificar(c != null and c.is_visible_in_tree(), "alvo visível para clicar: %s" % (str(c.name) if c else "nulo"))
	if c == null:
		return
	await _clicar_em(_centro(c))


func _tocar(c: Control) -> void:
	_verificar(c != null and c.is_visible_in_tree(), "alvo visível para tocar: %s" % (str(c.name) if c else "nulo"))
	if c == null:
		return
	await _tocar_em(_centro(c))


func _roda(c: Control, passos: int, para_baixo := true) -> void:
	var p := _centro(c)
	await _mouse_movimento(p)
	var botao := MOUSE_BUTTON_WHEEL_DOWN if para_baixo else MOUSE_BUTTON_WHEEL_UP
	for i in passos:
		var e := InputEventMouseButton.new()
		e.button_index = botao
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


func _tecla(codigo: Key, unicode := 0) -> void:
	var e := InputEventKey.new()
	e.keycode = codigo
	e.physical_keycode = codigo
	e.unicode = unicode
	e.pressed = true
	Input.parse_input_event(e)
	await _f(1)
	var s := e.duplicate()
	s.pressed = false
	Input.parse_input_event(s)
	await _f(2)


func _criar_cursor() -> void:
	if not (_gif and _janela()):
		return
	var img := Image.create(9, 9, false, Image.FORMAT_RGBA8)
	for x in 9:
		for y in 9:
			var d := Vector2(x - 4, y - 4).length()
			if d <= 4.4 and d >= 2.6:
				img.set_pixel(x, y, Color("#FFD166"))
			elif d < 2.6:
				img.set_pixel(x, y, Color(0.1, 0.1, 0.2, 0.8))
	var camada := CanvasLayer.new()
	camada.layer = 120
	root.add_child(camada)
	_cursor = TextureRect.new()
	_cursor.texture = ImageTexture.create_from_image(img)
	_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.position = Vector2(-20, -20)
	camada.add_child(_cursor)


# ---------- Partida ----------

func _aparencia(variacao: int) -> Dictionary:
	var a := [
		{"nome": "Dev", "sexo": "m", "corpo": "magro", "altura": "medio", "cabelo": "curto", "barba": false,
			"oculos": true, "peca": "camiseta", "cores_personalizadas": [], "pele": "c68642",
			"cor_cabelo": "3b2418", "cor_roupa": "34508a", "cor_calca": "2a2a3a"},
		{"nome": "Ana", "sexo": "f", "corpo": "medio", "altura": "alto", "cabelo": "longo", "barba": false,
			"oculos": false, "peca": "camiseta", "cores_personalizadas": [], "pele": "8d5524",
			"cor_cabelo": "1b1b1b", "cor_roupa": "c0392b", "cor_calca": "2a2a3a"},
		{"nome": "Rui", "sexo": "m", "corpo": "musculoso", "altura": "baixo", "cabelo": "raspado", "barba": true, "barba_estilo": "barba",
			"oculos": false, "peca": "camiseta", "cores_personalizadas": [], "pele": "f1c27d",
			"cor_cabelo": "6b4423", "cor_roupa": "2e8b57", "cor_calca": "3a3a4a"},
	]
	return a[variacao % a.size()]


func _partida() -> void:
	_game.state = Simulation.nova_partida({
		"personagem": _aparencia(0),
		"origem": "bootcamp", "regiao_grupo": "brasil", "regiao_lugar": "Paraíba", "semente": 42,
	})
	_game.state.minuto = 10 * 60
	_game.chegada_pendente = false
	_game.rodando = false
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)


## Mesmo caminho do domínio (test_dialogo_entrevista): candidatura real até a entrevista.
func _ate_entrevista(vaga_id: String) -> Dictionary:
	var s: GameState = _game.state
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	ProcessoSeletivo.candidatar(s, Catalogo.vaga(vaga_id), rng)
	var c := ProcessoSeletivo.situacao(s, vaga_id)
	c["teste_em"] = ProcessoSeletivo.agora(s)
	c["sem_resposta"] = false
	ProcessoSeletivo.registrar_resultado(s, c["id"], 10)
	c["etapa"] = "entrevista"
	c["entrevista_em"] = ProcessoSeletivo.agora(s)
	if not c.has("recrutador"):
		c["recrutador"] = ProcessoSeletivo.sortear_recrutador(s, c)
	return c


func _esperar_cena(caminho: String) -> Node:
	for i in 300:
		if current_scene and current_scene.scene_file_path == caminho and current_scene.is_node_ready():
			break
		await _f(1)
	# A cortina do fade segura os toques até sumir (como para quem joga).
	var cortina: Control = root.get_node("Transicao").get_child(0)
	for i in 120:
		if cortina.mouse_filter == Control.MOUSE_FILTER_IGNORE:
			break
		await _f(1)
	await _assentar()
	_game.rodando = false
	_verificar(current_scene != null and current_scene.scene_file_path == caminho, "cena %s abriu" % caminho)
	return current_scene


func _esperar_fase(f: String) -> void:
	for i in 400:
		if _entrevista.fase() == f:
			break
		await _f(1)
	await _f(2)


## Legenda digitada até o fim (ou nada, com "Reduzir movimento").
func _esperar_fala() -> void:
	for i in 400:
		var pronto := true
		for nome in ["Fala", "Dialogo"]:
			var caixa: Control = _entrevista.get_node("Palco/" + nome)
			var l: Label = caixa.find_child("Texto" if nome == "Fala" else "Legenda", true, false)
			if l and l.is_visible_in_tree() and l.visible_ratio < 1.0:
				pronto = false
		if pronto:
			break
		await _f(1)
	await _f(2)


# ---------- Geometria ----------

func _palco() -> Control:
	return _entrevista.get_node("Palco")


func _rect_palco(c: Control) -> Rect2:
	return Rect2(c.global_position - _palco().global_position, c.size)


func _caminho(c: Node) -> String:
	return str(_palco().get_path_to(c))


func _controles(raiz: Control, recortar := true) -> Array:
	var r: Array = []
	for filho in raiz.get_children():
		if filho is Control and (filho as Control).is_visible_in_tree():
			r.append(filho)
			# Dentro de quadro com recorte ou rolagem, o pai é quem limita.
			if recortar and ((filho as Control).clip_contents or filho is ScrollContainer):
				continue
			r.append_array(_controles(filho, recortar))
	return r


func _verificar_fase(contexto: String) -> void:
	await _f(2)
	var tema = _tema
	var f: String = _entrevista.fase()
	var regioes: Dictionary = REGIOES[f].duplicate()
	if f == "conversa" and _entrevista.aguardando() == "reacao":
		regioes["respostas"] = "RespostaDada"
	for chave in regioes:
		var no: Control = _palco().get_node(regioes[chave])
		var esperado: Rect2 = tema.rect(f, chave)
		var r := _rect_palco(no)
		_verificar(no.is_visible_in_tree(), "%s: %s visível" % [contexto, regioes[chave]])
		_verificar(r.is_equal_approx(esperado), "%s: %s em %s (layout.json %s; cresceu = conteúdo não cabe)" % [contexto, regioes[chave], str(r), str(esperado)])
		if r.size.y > esperado.size.y + 0.5:
			for filho in no.find_children("*", "Control", true, false):
				print("  %s %s min %s" % [_caminho(filho), str((filho as Control).size), str((filho as Control).get_combined_minimum_size())])
	for chave in COMUNS:
		var no: Control = _palco().get_node(COMUNS[chave])
		if not no.visible:
			continue
		var r := _rect_palco(no)
		_verificar(r.is_equal_approx(tema.rect("comum", chave)), "%s: %s em %s (layout.json %s)" % [contexto, COMUNS[chave], str(r), str(tema.rect("comum", chave))])
	# Nada fora da tela do notebook; regiões principais sem sobreposição.
	var tela: Rect2 = tema.TELA
	for c in _controles(_palco()):
		var no := c as Control
		if no.name in ["Notebook", "Tela", "Confirmacao"] or _palco().get_node("Confirmacao").is_ancestor_of(no):
			continue
		_verificar(tela.grow(0.5).encloses(_rect_palco(no)), "%s: %s dentro da tela do notebook (%s)" % [contexto, _caminho(no), str(_rect_palco(no))])
	var nomes: Array = regioes.values()
	for i in nomes.size():
		for j in range(i + 1, nomes.size()):
			var a := _rect_palco(_palco().get_node(nomes[i]))
			var b := _rect_palco(_palco().get_node(nomes[j]))
			_verificar(not a.intersects(b), "%s: %s e %s não se sobrepõem" % [contexto, nomes[i], nomes[j]])
	_verificar_conteineres(contexto)
	_verificar_textos(contexto)
	_verificar_bustos(contexto)
	_verificar(not _texto_total().contains("Contratad"), "%s: nenhuma tela diz \"Contratado\"" % contexto)


func _verificar_conteineres(contexto: String) -> void:
	for c in _controles(_palco(), false):
		var no := c as Control
		if not (no is Container) or no is ScrollContainer:
			continue
		var caixa := no.get_global_rect().grow(0.5)
		for f in no.get_children():
			if f is Control and (f as Control).is_visible_in_tree():
				_verificar(caixa.encloses((f as Control).get_global_rect()), "%s: %s passa do contêiner %s" % [contexto, _caminho(f), _caminho(no)])


## Rótulo sem quebra: o texto cabe inteiro na largura real.
func _verificar_textos(contexto: String) -> void:
	for c in _controles(_palco(), false):
		var no := c as Control
		if not (no is Label) or (no as Label).autowrap_mode != TextServer.AUTOWRAP_OFF:
			continue
		var l := no as Label
		if l.text == "":
			continue
		var medido := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
		_verificar(medido <= l.size.x + 1.0, "%s: texto cortado em %s (\"%s\" %.0f px em %.0f px)" % [contexto, _caminho(l), l.text, medido, l.size.x])


## Busto por âncoras: escala inteira, olhos no centro e a 42% da altura, Paper Doll real.
func _verificar_bustos(contexto: String) -> void:
	for nome in ["Entrevistador", "Jogador"]:
		var quadro: Control = _palco().get_node(nome)
		var busto: Control = quadro.get_node("Busto")
		var figura = busto.get_node("Figura")
		if not busto.visible:
			continue
		var k: int = int(busto.scale.x)
		_verificar(busto.scale == Vector2(k, k) and k >= 1, "%s: %s em escala inteira (%s)" % [contexto, nome, str(busto.scale)])
		_verificar(figura.usa_paper(), "%s: %s usa o Paper Doll" % [contexto, nome])
		var esperado: Vector2 = figura.posicao_do_rosto(quadro.size / float(k)).floor()
		_verificar(figura.position == esperado, "%s: %s enquadrado pelas âncoras (%s, esperado %s)" % [contexto, nome, str(figura.position), str(esperado)])
		# O corpo chega à base do quadro: o busto não flutua.
		var base: float = (figura.position.y + figura.size.y) * k
		_verificar(base >= quadro.size.y, "%s: %s sem busto flutuando (base %.0f, quadro %.0f)" % [contexto, nome, base, quadro.size.y])


func _texto_total() -> String:
	var t := ""
	for c in _controles(_palco(), false):
		if c is Label:
			t += (c as Label).text + "\n"
		elif c is Button:
			t += (c as Button).text + "\n"
	return t


## As alternativas: Button real, idênticas, ≥ 42 px, texto quebrável, dentro da rolagem.
func _verificar_alternativas(contexto: String) -> void:
	var botoes: Array[Button] = _entrevista.botoes_resposta()
	_verificar(botoes.size() >= 2 and botoes.size() <= 4, "%s: 2 a 4 alternativas (%d)" % [contexto, botoes.size()])
	var rolagem: ScrollContainer = _palco().get_node("Respostas")
	var largura := -1.0
	for b in botoes:
		_verificar(b is Button and b.focus_mode != Control.FOCUS_NONE and not b.disabled, "%s: %s é Button clicável e focável" % [contexto, b.name])
		_verificar(b.size.y >= 42.0, "%s: %s com %.0f px de altura" % [contexto, b.name, b.size.y])
		_verificar(b.autowrap_mode != TextServer.AUTOWRAP_OFF, "%s: %s quebra o texto" % [contexto, b.name])
		_verificar(b.theme_type_variation == "RespostaV2" and not b.has_theme_stylebox_override("normal") and not b.has_theme_color_override("font_color"), "%s: %s com o mesmo estilo das outras" % [contexto, b.name])
		_verificar(b.get_combined_minimum_size().y <= b.size.y + 0.5, "%s: texto de %s cabe no botão" % [contexto, b.name])
		if largura < 0:
			largura = b.size.x
		_verificar(is_equal_approx(b.size.x, largura), "%s: alternativas com a mesma largura" % contexto)
		_verificar(b.size.x <= rolagem.size.x + 0.5, "%s: %s sem rolagem horizontal" % [contexto, b.name])


func _ordem() -> Array:
	var r: Array = []
	for b in _entrevista.botoes_resposta():
		r.append(str(b.get_meta("opcao")))
	return r


func _barra(nome: String) -> Range:
	return _palco().find_child(nome, true, false).get_node("Valor")


# ---------- Etapas ----------

func _abrir_entrevista_pelo_linkadao(c: Dictionary, contexto: String) -> void:
	var casa: Control = await _esperar_cena(CASA)
	var celular: Control = casa.get_node_or_null("Palco/Celular")
	if celular == null:
		await _clicar(casa.get_node("%Celular"))
		await _assentar()
		celular = casa.get_node_or_null("Palco/Celular")
		var linkadao: Button = null
		for b in celular.home().botoes():
			if str(b.get_meta("rotulo")) == "Linkadão":
				linkadao = b
		await _tocar(linkadao)
	var app: Control = celular.app()
	if app.modo() != "candidaturas":
		await _clicar(app.get_node("Abas/Aba_candidaturas"))
	_verificar(app.modo() == "candidaturas", "%s: aba Candidaturas" % contexto)
	c["entrevista_em"] = ProcessoSeletivo.agora(_game.state)
	app.trocar_aba("candidaturas") # redesenha com o horário da chamada já aberto
	await _f(3)
	var card_alvo: Control = app.card_candidatura(str(c["id"]))
	await _tocar(card_alvo)
	_verificar(app.modo() == "detalhe_candidatura", "%s: detalhe da candidatura" % contexto)
	var acao: Button = app.get_node("Rodape/Acao")
	_verificar(str(acao.get_meta("acao", "")) == "entrevista", "%s: botão da chamada no detalhe (%s; etapa %s)" % [contexto, acao.text, str(c["etapa"])])
	await _clicar(acao)
	_entrevista = await _esperar_cena(CENA)


func _testar_entrevista_completa(c: Dictionary) -> void:
	var tema = _tema
	await _abrir_entrevista_pelo_linkadao(c, "entrevista 1")
	if _entrevista == null:
		return
	_verificar(_entrevista.fase() == "conectando", "conecta antes de apresentar (movimento ligado)")
	await _esperar_fase("introducao")
	await _esperar_fala()
	var sessao: Dictionary = _entrevista.sessao()
	_verificar(sessao["candidatura"] == c["id"] and int(sessao["total"]) == 7, "sessão da candidatura real com 7 respostas")
	await _verificar_fase("introdução")
	var aba: Label = _palco().get_node("Cabecalho/Aba/Texto")
	_verificar(aba.text.contains(str(c["empresa"]).to_upper()), "empresa vem dos dados (%s)" % aba.text)
	var placa: Label = _palco().get_node("Entrevistador/Placa")
	if placa.visible:
		_verificar(Rect2(Vector2.ZERO, _palco().get_node("Entrevistador").size).encloses(Rect2(placa.position, placa.size)), "placa da empresa dentro do vídeo")
	var etiqueta: Label = _palco().get_node("Entrevistador/Etiqueta/Texto")
	var r: Dictionary = Catalogo.recrutador(str(c["recrutador"]))
	_verificar(etiqueta.text == "%s • %s" % [r["nome"], r["cargo"]], "nome e cargo do recrutador vêm dos dados")
	_verificar(int(_barra("BarraImpressao").value) == int(sessao["impressao"]) and int(_barra("BarraNervoso").value) == int(sessao["nervoso"]), "barras ligadas ao valor real")
	await _capturar("01-apresentacao")

	# Desligar pede confirmação; Esc e "Continuar na chamada" fecham sem mudar nada.
	await _clicar(_palco().get_node("Encerrar"))
	_verificar(_entrevista.confirmacao_aberta(), "desligar abre a confirmação")
	await _capturar("01b-confirmar-desligar")
	await _tecla(KEY_ESCAPE)
	_verificar(not _entrevista.confirmacao_aberta() and _entrevista.fase() == "introducao", "Esc fecha a confirmação e segue na chamada")
	await _tecla(KEY_ESCAPE)
	_verificar(_entrevista.confirmacao_aberta(), "Esc na chamada pede para desligar")
	await _tocar(_palco().get_node("Confirmacao/Painel").find_child("Ficar", true, false))
	_verificar(not _entrevista.confirmacao_aberta() and c["etapa"] == "entrevista", "Continuar na chamada não registra nada")

	# Microfone e câmera: só na tela.
	await _clicar(_palco().get_node("Camera"))
	_verificar(_palco().get_node("Jogador/CameraDesligada").visible, "câmera desligada mostra o quadro escuro")
	await _clicar(_palco().get_node("Microfone"))
	_verificar(_palco().get_node("Jogador/Mudo").visible, "microfone mudo mostra o ícone")
	await _capturar("01c-camera-microfone-desligados")
	await _clicar(_palco().get_node("Camera"))
	await _clicar(_palco().get_node("Microfone"))
	_verificar(not _palco().get_node("Jogador/CameraDesligada").visible and not _palco().get_node("Jogador/Mudo").visible, "câmera e microfone voltam")

	# Começar (clique) → conversa.
	await _clicar(_entrevista.acao())
	_verificar(_entrevista.fase() == "conversa" and _entrevista.aguardando() == "pergunta", "Começar entrevista abre a conversa")
	await _esperar_fala()
	await _verificar_fase("conversa pergunta 1")
	_verificar_alternativas("pergunta 1")
	var ordem := _ordem()
	var impressao := int(sessao["impressao"])
	# Hover e foco não revelam nada.
	var textos_antes := _texto_total()
	for b in _entrevista.botoes_resposta():
		await _mouse_movimento(_centro(b))
	await _tecla(KEY_DOWN)
	await _tecla(KEY_DOWN)
	_verificar(_texto_total() == textos_antes and int(sessao["impressao"]) == impressao, "hover e foco não revelam resposta nem mudam números")
	await _mouse_movimento(Vector2(5, 5))
	await _capturar("02-conversa-pergunta")
	# Rolagem independente pela roda, se houver o que rolar.
	var rolagem: ScrollContainer = _palco().get_node("Respostas")
	var excesso: float = rolagem.get_v_scroll_bar().max_value - rolagem.size.y
	if excesso > 1.0:
		await _roda(rolagem, 6)
		_verificar(rolagem.scroll_vertical > 0, "roda rola só as respostas")
		_verificar(_rect_palco(_palco().get_node("Fala")).is_equal_approx(tema.rect("conversa", "fala")), "pergunta fica fixa durante a rolagem")
		await _roda(rolagem, 6, false)
	# Troca de resolução não embaralha de novo.
	if _janela():
		DisplayServer.window_set_size(Vector2i(1000, 520))
		await create_timer(0.4).timeout
		DisplayServer.window_set_size(Vector2i(844, 390) * _escala)
		await create_timer(0.4).timeout
	_entrevista.notification(Control.NOTIFICATION_RESIZED)
	await _f(3)
	_verificar(_ordem() == ordem, "ordem das alternativas igual depois de mudar a janela")
	await _verificar_fase("conversa depois de mudar a janela")
	# Pausado: nenhuma tecla responde.
	paused = true
	await _tecla(KEY_1)
	_verificar(DialogoEntrevista.respondidas(sessao) == 0, "pausado não responde")
	paused = false
	await _f(2)

	# Ramo A: primeira alternativa com clique duplo rápido (conta uma vez só).
	var primeira: Button = _entrevista.botoes_resposta()[0]
	var p := _centro(primeira)
	var id_a := str(primeira.get_meta("opcao"))
	await _mouse_movimento(p)
	await _mouse_botao(p, true)
	await _mouse_botao(p, false)
	await _mouse_botao(p, true)
	await _mouse_botao(p, false)
	await _tecla(KEY_1)
	await _assentar()
	_verificar(DialogoEntrevista.respondidas(sessao) == 1, "clique duplo + tecla contam uma resposta só (%d)" % DialogoEntrevista.respondidas(sessao))
	_verificar(sessao["respostas"][0]["opcao"] == id_a, "a resposta é o id do botão clicado")
	_verificar(_entrevista.aguardando() == "reacao", "mostra a reação")
	await _esperar_fala()
	await _f(30)
	_verificar(int(_barra("BarraImpressao").value) == int(sessao["impressao"]), "barra de impressão chega ao valor real")
	var numero: Label = _palco().get_node("Indicadores").find_child("Numero", true, false)
	_verificar(numero.text == str(int(sessao["impressao"])), "numeral igual ao valor da barra")
	await _verificar_fase("conversa reação A")
	await _capturar("03-conversa-resposta-ramo-a")

	# Continuar pelo teclado (Enter no botão focado).
	await _tecla(KEY_ENTER)
	_verificar(_entrevista.aguardando() == "pergunta" and DialogoEntrevista.respondidas(sessao) == 1, "Enter continua para a próxima pergunta")
	await _esperar_fala()
	_verificar(_entrevista.get_viewport().gui_get_focus_owner() == _entrevista.botoes_resposta()[0], "com teclado, o foco vai para a primeira alternativa")
	_verificar_alternativas("pergunta 2")
	# Ramo B: última alternativa pela tecla do número.
	var ultima: Button = _entrevista.botoes_resposta()[-1]
	var id_b := str(ultima.get_meta("opcao"))
	await _tecla((KEY_1 + _entrevista.botoes_resposta().size() - 1) as Key)
	_verificar(DialogoEntrevista.respondidas(sessao) == 2 and sessao["respostas"][1]["opcao"] == id_b, "tecla do número escolhe a última alternativa")
	await _esperar_fala()
	await _f(30)
	await _verificar_fase("conversa reação B")
	await _capturar("04-conversa-resposta-ramo-b")

	# O resto por toque: continua e toca a última visível (rolando se precisar).
	var guarda := 0
	while not bool(sessao["finalizada"]) and guarda < 12:
		guarda += 1
		await _tocar(_entrevista.acao())
		await _esperar_fala()
		_verificar_alternativas("pergunta %d" % (DialogoEntrevista.respondidas(sessao) + 1))
		var alvo: Button = _entrevista.botoes_resposta()[-1]
		if _visivel(alvo).size.y < alvo.size.y - 1:
			await _roda(rolagem, 8)
		await _tocar(alvo)
		_verificar(DialogoEntrevista.respondidas(sessao) == guarda + 2, "toque responde uma vez (%d)" % (guarda + 2))
	_verificar(bool(sessao["finalizada"]) and DialogoEntrevista.respondidas(sessao) == 7, "7 respostas até o fim")
	_verificar(_entrevista.acao().text.begins_with("Ver resultado"), "última reação oferece Ver resultado")
	var minuto_antes: int = ProcessoSeletivo.agora(_game.state)
	await _clicar(_entrevista.acao())
	await _esperar_fase("encerramento")
	await _esperar_fala()
	await _f(20)
	_verificar(bool(sessao["registrada"]), "resultado registrado no processo seletivo")
	_verificar(ProcessoSeletivo.agora(_game.state) == minuto_antes + 60, "a chamada gastou 1 hora")
	_verificar(c["etapa"] in ["proposta", "reprovada"] and c["etapa"] != "contratada", "etapa real depois da entrevista: %s" % c["etapa"])
	_verificar(_entrevista.estado_final() == c["etapa"], "status da tela = etapa do domínio")
	_verificar(int(c["nota_entrevista"]) == DialogoEntrevista.nota(sessao) and int(_barra("BarraImpressao").value) == int(c["nota_entrevista"]), "impressão final = nota registrada")
	var titulo: Label = _palco().get_node("Status").find_child("Titulo", true, false)
	_verificar(titulo.text == ("Aprovado na entrevista" if c["etapa"] == "proposta" else "Não seguiu no processo"), "título do status pelo domínio (%s)" % titulo.text)
	var traducao: Label = _palco().find_child("Traducao", true, false)
	_verificar(traducao.text.begins_with("Tradução:"), "tradução satírica separada do status")
	await _verificar_fase("encerramento")
	await _capturar("05-encerramento")
	await _clicar(_entrevista.acao())
	var casa: Control = await _esperar_cena(CASA)
	var celular: Control = casa.get_node_or_null("Palco/Celular")
	_verificar(celular != null and celular.app_atual() == "vagas", "volta para o Linkadão")
	if celular:
		var app: Control = celular.app()
		_verificar(app.modo() == "candidaturas", "volta na aba Candidaturas")
		var card: Control = app.card_candidatura(str(c["id"]))
		var chip: Control = card.find_child("Status", true, false) if card else null
		var texto_chip: Label = chip.find_child("Texto", true, false) if chip else null
		_verificar(texto_chip != null and texto_chip.text == _status_v4.rotulo_etapa(str(c["etapa"])), "card mostra a etapa real (%s)" % str(c["etapa"]))
	await _capturar("06-retorno-candidaturas")


## Segunda entrevista: movimento reduzido, desliga cedo com confirmação (Esc + toque).
func _testar_desligar_cedo(c: Dictionary) -> void:
	root.get_node("Settings").reduzir_movimento = true
	await _abrir_entrevista_pelo_linkadao(c, "entrevista 2")
	if _entrevista == null:
		return
	_verificar(_entrevista.fase() == "introducao", "sem animação de conexão com movimento reduzido")
	var legenda: Label = _palco().find_child("Legenda", true, false)
	_verificar(legenda.visible_ratio >= 1.0, "legenda inteira de uma vez com movimento reduzido")
	var sessao: Dictionary = _entrevista.sessao()
	await _tecla(KEY_ENTER)
	_verificar(_entrevista.fase() == "conversa", "Enter começa a entrevista")
	await _tecla(KEY_2)
	_verificar(DialogoEntrevista.respondidas(sessao) == 1, "tecla 2 responde")
	await _f(3)
	_verificar(int(_barra("BarraImpressao").value) == int(sessao["impressao"]), "barra sem animação com movimento reduzido")
	await _tecla(KEY_ESCAPE)
	_verificar(_entrevista.confirmacao_aberta(), "Esc pede confirmação")
	var impressao := int(sessao["impressao"])
	await _tocar(_palco().get_node("Confirmacao/Painel").find_child("Desligar", true, false))
	_verificar(_entrevista.fase() == "encerramento" and bool(sessao["encerrada_antes"]), "Desligar encerra antes do fim")
	_verificar(int(c["nota_entrevista"]) == ProcessoSeletivo.nota_final_entrevista(impressao, int(sessao["nervoso"])), "registra com a impressão atual (regra vigente)")
	_verificar(_entrevista.estado_final() == c["etapa"], "status do desligamento = etapa real (%s)" % c["etapa"])
	_verificar(_palco().find_child("Traducao", true, false).text.begins_with("Tradução:"), "tradução de quem desligou")
	await _verificar_fase("encerramento desligado")
	await _capturar("07-desligou-antes")
	await _tecla(KEY_ESCAPE)
	var casa: Control = await _esperar_cena(CASA)
	_verificar(casa.get_node_or_null("Palco/Celular") != null, "Esc no resultado volta ao Linkadão")
	root.get_node("Settings").reduzir_movimento = false


## Modo de treino com personalizações diferentes e texto longo nas alternativas.
func _testar_personalizacoes() -> void:
	var dados := DialogoEntrevista.carregar()
	var longo := ""
	var fala_longa := ""
	for e in dados["entrevistas"]:
		for n in e["nos"]:
			if str(n["fala"]).length() > fala_longa.length():
				fala_longa = str(n["fala"])
			for o in n["opcoes"]:
				if str(o["texto"]).length() > longo.length():
					longo = str(o["texto"])
	for i in 3:
		_game.state.personagem = _aparencia(i)
		_game.entrevista_candidatura = ""
		change_scene_to_file(CENA)
		_entrevista = await _esperar_cena(CENA)
		root.get_node("Settings").reduzir_movimento = true
		await _esperar_fase("introducao")
		await _esperar_fala()
		await _verificar_fase("treino %d" % i)
		await _clicar(_entrevista.acao())
		await _esperar_fala()
		if i == 0:
			# Texto mais longo do catálogo em todas as alternativas e na pergunta.
			for b in _entrevista.botoes_resposta():
				b.text = "%s  %s" % [b.text.get_slice(" ", 0), longo]
			(_palco().get_node("Fala/Texto") as Label).text = "Fulano: " + fala_longa
			_entrevista._recolocar() # o mesmo ajuste que a cena faz a cada fala
			await _f(4)
			_verificar_alternativas("texto longo (%d letras)" % longo.length())
			await _verificar_fase("texto longo")
			await _capturar("08-texto-longo")
		else:
			await _capturar("09-personalizacao-%d" % i)
		await _tecla(KEY_1)
		await _tecla(KEY_ESCAPE)
		await _tocar(_palco().get_node("Confirmacao/Painel").find_child("Desligar", true, false))
		_verificar(_entrevista.estado_final() == "exemplo", "treino não registra nada")
		root.get_node("Settings").reduzir_movimento = false
	# Cada recrutador abre como Paper Doll com o cabelo que tem arte.
	for r in Catalogo.RECRUTADORES:
		var f := FiguraPersonagem.new()
		f.definir(r["aparencia"])
		_verificar(f.usa_paper(), "recrutador %s usa o Paper Doll" % r["id"])
		f.free()


func _rodar() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--escala="):
			_escala = clampi(int(a.get_slice("=", 1)), 1, 2)
	_capturas = OS.get_cmdline_user_args().has("--capturas")
	_gif = OS.get_cmdline_user_args().has("--gif")
	_pasta = PASTA + "%dx/" % _escala
	create_timer(300.0, true).timeout.connect(func():
		printerr("Verificação da Entrevista V2 excedeu 300 s.")
		quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	_verificar(memoria.reload() == OK, "stub de save carrega")
	root.get_node("SaveSystem").set_script(memoria)
	_game = root.get_node("Game")
	_tema = load("res://ui/tema_entrevista_v2.gd")
	_status_v4 = load("res://ui/celular_v4/status_candidatura_v4.gd")
	root.get_node("Settings").reduzir_movimento = false
	if _janela():
		DisplayServer.window_set_size(Vector2i(844, 390) * _escala)
		DisplayServer.window_set_mouse_passthrough(PackedVector2Array([Vector2(-20, -20), Vector2(-10, -20), Vector2(-10, -10)]))
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
		await create_timer(0.5).timeout
	if _gif and _janela():
		var dir := ProjectSettings.globalize_path(_pasta + "quadros")
		if DirAccess.dir_exists_absolute(dir):
			for f in DirAccess.get_files_at(dir):
				DirAccess.remove_absolute(dir.path_join(f))
		RenderingServer.frame_post_draw.connect(_ao_quadro)
	_criar_cursor()
	_partida()
	var c1 := _ate_entrevista("kaboom_jr")
	var c2 := _ate_entrevista("technorte_jr")
	c2["entrevista_em"] = ProcessoSeletivo.agora(_game.state) + 300 # marcada para mais tarde
	_verificar(c1["etapa"] == "entrevista" and c2["etapa"] == "entrevista", "duas candidaturas reais na etapa de entrevista")
	var tamanho_janela := DisplayServer.window_get_size() if _janela() else Vector2i(844, 390)
	print("janela real: %s · palco lógico: %s" % [str(tamanho_janela), str(root.get_visible_rect().size)])
	_verificar(root.content_scale_size == Vector2i(844, 390), "resolução lógica 844×390")
	change_scene_to_file(CASA)
	_gravando = _gif and _janela()
	await _testar_entrevista_completa(c1)
	_gravando = false
	await _testar_desligar_cedo(c2)
	await _testar_personalizacoes()
	print("Entrevista V2 com entrada real (%dx): %d checagens, %d falhas" % [_escala, _checagens, _falhas.size()])
	if _falhas.is_empty():
		print("Entrevista V2 com entrada real: OK")
	quit(0 if _falhas.is_empty() else 1)
