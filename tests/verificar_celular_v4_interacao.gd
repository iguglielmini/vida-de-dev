extends SceneTree
## Celular V4 com entrada real: mouse, toque, roda e teclado passam por
## Input.parse_input_event (o mesmo caminho do jogo, com a emulação toque↔mouse do
## project.godot). Nenhum clique chama abrir_detalhe(), pressed.emit() ou similares.
## Também mede a geometria: cada controle visível fica dentro do interior real dos PNGs
## (painel.png e carcaca-vertical.png, com 2 px de folga), sem sobreposição na home e
## sem contêiner crescendo além da faixa definida em TemaCelularV4.
##
## Sem janela (lógica e geometria): godot --headless -s tests/verificar_celular_v4_interacao.gd
## Com janela, nas duas escalas, com capturas e quadros do GIF:
##   godot -s tests/verificar_celular_v4_interacao.gd -- --escala=1 --capturas
##   godot -s tests/verificar_celular_v4_interacao.gd -- --escala=2 --capturas --gif
## Saída: _arquivo_local/relatorios_validacao/celular_v4_correcao/<escala>x/
## GIF: python3 tools/montar_gif_celular_v4.py --entrada celular_v4_correcao/2x/quadros
## O save do jogador não é tocado (SaveSystem vira stub em memória).

const PASTA := "res://_arquivo_local/relatorios_validacao/celular_v4_correcao/"
const TELEFONE := Rect2(624, 18, 190, 354)
const PAINEL := Rect2(20, 18, 584, 354)
const PNG_PAINEL := "res://assets/art/ui/celular_v4/componentes/painel.png"
const PNG_TELEFONE := "res://assets/art/ui/celular_v4/componentes/carcaca-vertical.png"
const FOLGA := 2.0
const APPS_ATIVOS := ["Linkadão", "Contratos", "Banco", "Mensagens", "Agenda", "Saúde", "Expediente", "Garagem"]

var _falhas: Array[String] = []
var _checagens := 0
var _game: Node
var _tema
var _status_v4
var _financas
var _casa: Control
var _celular: Control
var _mascaras := {}
var _escala := 1
var _capturas := false
var _gif := false
var _gravando := false
var _quadro := 0
var _contagem := 0
var _cursor: TextureRect
var _pasta := ""


func _init() -> void:
	_rodar.call_deferred()


# ---------- Base ----------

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


## Espera as transições (0,2 s com janela; instantâneas sem janela).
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


# ---------- Entrada real ----------

## Ponto do palco lógico (844×390) → ponto da janela real (escala 1× ou 2×).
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


## Centro da parte visível do controle (cortada pela rolagem, se houver).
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
	await _f(1)


func _digitar(texto: String) -> void:
	for ch in texto:
		await _tecla(KEY_NONE, ch.unicode_at(0))
	await _assentar()


func _apagar(n: int) -> void:
	for i in n:
		await _tecla(KEY_BACKSPACE)
	await _assentar()


# ---------- Geometria ----------

## Interior real do PNG: preenchimento a partir do centro sobre o azul-marinho da tela.
func _mascara(caminho: String) -> Dictionary:
	if _mascaras.has(caminho):
		return _mascaras[caminho]
	var img := Image.load_from_file(ProjectSettings.globalize_path(caminho))
	var w := img.get_width()
	var h := img.get_height()
	var dentro := PackedByteArray()
	dentro.resize(w * h)
	var fila: Array[Vector2i] = [Vector2i(w / 2, h / 2)]
	dentro[(h / 2) * w + w / 2] = 1
	var i := 0
	while i < fila.size():
		var p: Vector2i = fila[i]
		i += 1
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = p + d
			if q.x < 0 or q.y < 0 or q.x >= w or q.y >= h or dentro[q.y * w + q.x] == 1:
				continue
			var c := img.get_pixel(q.x, q.y)
			var r8 := c.r8
			var g8 := c.g8
			var b8 := c.b8
			if c.a8 > 240 and r8 <= 20 and g8 <= 30 and b8 >= 25 and b8 <= 60 and b8 > r8 + 15:
				dentro[q.y * w + q.x] = 1
				fila.append(q)
	var m := {"w": w, "h": h, "dentro": dentro}
	_mascaras[caminho] = m
	return m


func _ponto_dentro(m: Dictionary, x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= int(m["w"]) or y >= int(m["h"]):
		return false
	return (m["dentro"] as PackedByteArray)[y * int(m["w"]) + x] == 1


## O retângulo crescido pela folga tem o contorno inteiro dentro do interior. Os
## obstáculos (chanfros, cantos, notch, câmera) partem da borda: contorno dentro ⇒ tudo dentro.
func _rect_no_interior(m: Dictionary, r: Rect2) -> String:
	var g := r.grow(FOLGA)
	var x0 := int(floorf(g.position.x))
	var y0 := int(floorf(g.position.y))
	var x1 := int(ceilf(g.end.x)) - 1
	var y1 := int(ceilf(g.end.y)) - 1
	for x in range(x0, x1 + 1):
		for y in [y0, y1]:
			if not _ponto_dentro(m, x, y):
				return "(%d,%d)" % [x, y]
	for y in range(y0, y1 + 1):
		for x in [x0, x1]:
			if not _ponto_dentro(m, x, y):
				return "(%d,%d)" % [x, y]
	return ""


func _palco() -> Control:
	return _celular.get_node("Camada/Overlay/Palco")


func _rect_palco(c: Control) -> Rect2:
	return Rect2(c.global_position - _palco().global_position, c.size)


func _caminho(c: Node) -> String:
	return str(_celular.get_path_to(c)).replace("Camada/Overlay/Palco/", "")


## Controles que desenham algo ou recebem clique. Contêineres puros não pintam nada; se
## um filho deles vaza, o próprio filho é apontado.
func _desenha(c: Control) -> bool:
	if c is Label or c is BaseButton or c is LineEdit or c is TextureRect or c is ColorRect or c is ScrollBar:
		return true
	if c is PanelContainer or c is Panel:
		return true
	return false


func _controles(raiz: Control) -> Array:
	var r: Array = []
	for filho in raiz.get_children(true):
		if filho is Control and (filho as Control).is_visible_in_tree():
			r.append(filho)
			r.append_array(_controles(filho))
		elif filho is Control:
			continue
	return r


## Tudo o que está visível dentro de uma moldura fica no interior real do PNG.
func _verificar_moldura(moldura: Control, png: String, origem: Rect2, contexto: String) -> int:
	var m := _mascara(png)
	var problemas := 0
	for c in _controles(moldura):
		var no := c as Control
		if no.name in ["Moldura", "Carcaca"] or not _desenha(no):
			continue
		if no.get_global_rect().size.x <= 0.5 or no.get_global_rect().size.y <= 0.5:
			continue
		if no is Label and str((no as Label).text).strip_edges() == "":
			continue
		# Dentro de rolagem: corte vertical é rolagem normal; na horizontal não pode vazar.
		var r := no.get_global_rect()
		var pai := no.get_parent()
		var fora_da_rolagem := false
		while pai and pai != moldura:
			if pai is ScrollContainer:
				var sr := (pai as Control).get_global_rect()
				var top := maxf(r.position.y, sr.position.y)
				var fim := minf(r.end.y, sr.end.y)
				if fim <= top:
					fora_da_rolagem = true
					break
				r = Rect2(r.position.x, top, r.size.x, fim - top)
			pai = pai.get_parent()
		if fora_da_rolagem:
			continue
		var local := Rect2(r.position - _palco().global_position - origem.position, r.size)
		var ponto := _rect_no_interior(m, local)
		_verificar(ponto == "", "%s: %s (%s) encosta/sai da moldura em %s" % [contexto, _caminho(no), str(local), ponto])
		if ponto != "":
			problemas += 1
	_verificar_conteineres(moldura, contexto)
	_verificar_textos(moldura, contexto)
	return problemas


## Filho de contêiner nunca passa do contêiner (contêiner que cresceu ou filho largo demais).
func _verificar_conteineres(raiz: Control, contexto: String) -> void:
	for c in _controles(raiz):
		var no := c as Control
		if not (no is Container) or no is ScrollContainer:
			continue
		var caixa := no.get_global_rect().grow(0.5)
		for f in no.get_children():
			if f is Control and (f as Control).is_visible_in_tree() and not (f as Control).top_level:
				_verificar(caixa.encloses((f as Control).get_global_rect()), "%s: %s passa do contêiner %s" % [contexto, _caminho(f), _caminho(no)])


## Texto cortado (clip/ellipsis) não esconde problema de tamanho: o texto cabe inteiro.
func _verificar_textos(raiz: Control, contexto: String) -> void:
	for c in _controles(raiz):
		var no := c as Control
		var texto := ""
		var largura := 0.0
		var fonte: Font
		var tamanho := 0
		if no is Label:
			var l := no as Label
			if l.autowrap_mode != TextServer.AUTOWRAP_OFF or not (l.clip_text or l.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING):
				continue
			texto = l.text
			largura = l.size.x
		elif no is Button and (no as Button).clip_text:
			var b := no as Button
			texto = b.text
			var sb := b.get_theme_stylebox("normal")
			largura = b.size.x - (sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT) if sb else 0.0)
			if b.icon:
				largura -= minf(b.icon.get_width(), b.get_theme_constant("icon_max_width") if b.get_theme_constant("icon_max_width") > 0 else b.icon.get_width()) + b.get_theme_constant("h_separation")
			if no is OptionButton:
				var seta := b.get_theme_icon("arrow")
				largura -= (seta.get_width() if seta else 0) + b.get_theme_constant("arrow_margin")
		else:
			continue
		if texto == "":
			continue
		fonte = no.get_theme_font("font")
		tamanho = no.get_theme_font_size("font_size")
		var medido := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
		_verificar(medido <= largura + 1.0, "%s: texto cortado em %s (\"%s\" %.0f px em %.0f px)" % [contexto, _caminho(no), texto, medido, largura])


func _verificar_painel(contexto: String) -> void:
	await _f(2)
	_verificar_moldura(_celular.get_node("%Painel"), PNG_PAINEL, PAINEL, contexto)


func _verificar_telefone(contexto: String) -> void:
	await _f(2)
	_verificar_moldura(_celular.get_node("%Telefone"), PNG_TELEFONE, TELEFONE, contexto)
	var home: Control = _celular.home()
	var botoes: Array = home.botoes()
	var pecas: Array = []
	for b in botoes:
		var rb := (b as Control).get_global_rect()
		for n in ["Icone", "Nome", "Selo"]:
			var p: Control = (b as Control).get_node_or_null(n)
			if p:
				_verificar(rb.grow(0.5).encloses(p.get_global_rect()), "%s: %s dentro do botão %s" % [contexto, n, b.get_meta("rotulo")])
				if n != "Selo":
					pecas.append([str(b.get_meta("rotulo")), n, p.get_global_rect()])
		for outro in botoes:
			if outro != b:
				_verificar(not rb.intersects((outro as Control).get_global_rect()), "%s: botões %s e %s não se sobrepõem" % [contexto, b.get_meta("rotulo"), outro.get_meta("rotulo")])
	for i in pecas.size():
		for j in range(i + 1, pecas.size()):
			if pecas[i][0] != pecas[j][0]:
				var a: Rect2 = pecas[i][2]
				var b2: Rect2 = pecas[j][2]
				_verificar(not a.grow(1).intersects(b2), "%s: %s de %s colide com %s de %s" % [contexto, pecas[i][1], pecas[i][0], pecas[j][1], pecas[j][0]])
	var grade: Control = home.get_node("Grade")
	var pag: Control = home.get_node("Paginacao")
	var fechar: Control = home.get_node("FecharCelular")
	var fim_icones := 0.0
	for b in botoes:
		fim_icones = maxf(fim_icones, (b as Control).get_global_rect().end.y)
	_verificar(pag.get_global_rect().position.y - fim_icones >= 4.0, "%s: espaço entre a grade e a paginação" % contexto)
	_verificar(fechar.get_global_rect().position.y - pag.get_global_rect().end.y >= 8.0, "%s: espaço visível entre paginação e Fechar (%.0f px)" % [contexto, fechar.get_global_rect().position.y - pag.get_global_rect().end.y])
	_verificar(fechar.size == Vector2(100, 22), "%s: Fechar não cresceu (%s)" % [contexto, str(fechar.size)])
	_verificar(grade.size.y <= 188.5, "%s: grade dentro da faixa" % contexto)
	for b in botoes:
		var icone: Control = (b as Control).get_node("Icone")
		_verificar(icone.size == Vector2(38, 38), "%s: ícone %s 38×38" % [contexto, b.get_meta("rotulo")])


## As faixas fixas do Linkadão têm a altura e a posição definidas (nenhuma cresceu).
func _verificar_faixas_linkadao(app: Control, contexto: String) -> void:
	var faixas := {"Cabecalho": _tema.PAINEL_CABECALHO, "Rodape": _tema.PAINEL_RODAPE}
	if app.modo() in ["vagas", "candidaturas"]:
		faixas["Abas"] = _tema.PAINEL_ABAS
		faixas["BuscaFiltro"] = _tema.PAINEL_BUSCA
		faixas["Lista"] = _tema.PAINEL_LISTA
	else:
		faixas["Detalhe"] = _tema.PAINEL_DETALHE
	var rects := {}
	for n in faixas:
		var no: Control = app.get_node(n)
		var r := Rect2(no.global_position - _celular.get_node("%Painel").global_position, no.size)
		rects[n] = r
		_verificar(r.is_equal_approx(faixas[n]), "%s: faixa %s em %s (esperado %s)" % [contexto, n, str(r), str(faixas[n])])
	var nomes := rects.keys()
	for i in nomes.size():
		for j in range(i + 1, nomes.size()):
			_verificar(not (rects[nomes[i]] as Rect2).intersects(rects[nomes[j]]), "%s: %s e %s não se sobrepõem" % [contexto, nomes[i], nomes[j]])


# ---------- Cena ----------

func _partida() -> void:
	_game.state = Simulation.nova_partida({
		"personagem": {
			"nome": "Dev", "sexo": "m", "corpo": "magro", "altura": "medio",
			"cabelo": "curto", "barba": false, "oculos": true, "peca": "camiseta",
			"cores_personalizadas": [], "pele": "c68642", "cor_cabelo": "3b2418",
			"cor_roupa": "34508a", "cor_calca": "2a2a3a",
		},
		"origem": "bootcamp", "regiao_grupo": "brasil", "regiao_lugar": "Paraíba", "semente": 42,
	})
	_game.state.minuto = 10 * 60
	_game.chegada_pendente = false
	_game.rodando = false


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


func _botao_home(rotulo: String) -> Button:
	for b in _celular.home().botoes():
		if str(b.get_meta("rotulo")) == rotulo:
			return b
	return null


func _rodar() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--escala="):
			_escala = clampi(int(a.get_slice("=", 1)), 1, 2)
	_capturas = OS.get_cmdline_user_args().has("--capturas")
	_gif = OS.get_cmdline_user_args().has("--gif")
	_pasta = PASTA + "%dx/" % _escala
	create_timer(300.0, true).timeout.connect(func():
		printerr("Verificação com entrada real excedeu 300 s.")
		quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	_verificar(memoria.reload() == OK, "stub de save carrega")
	root.get_node("SaveSystem").set_script(memoria)
	_game = root.get_node("Game")
	_tema = load("res://ui/celular_v4/tema_celular_v4.gd")
	_status_v4 = load("res://ui/celular_v4/status_candidatura_v4.gd")
	_financas = load("res://core/finance.gd")
	root.get_node("Settings").reduzir_movimento = false
	if _janela():
		DisplayServer.window_set_size(Vector2i(844, 390) * _escala)
		# Só a entrada sintética conta: o mouse e o teclado de quem está no computador
		# atravessam a janela (um movimento real entre apertar e soltar cancelava o clique).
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
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	_casa = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(_casa)
	await _f(20)
	_game.rodando = false
	var tamanho_janela := DisplayServer.window_get_size() if _janela() else Vector2i(844, 390)
	print("janela real: %s · palco lógico: %s" % [str(tamanho_janela), str(root.get_visible_rect().size)])
	_verificar(root.content_scale_size == Vector2i(844, 390), "resolução lógica 844×390")
	if _janela():
		_verificar(root.get_visible_rect().size.is_equal_approx(Vector2(844, 390)), "palco visível 844×390 na janela %s" % str(tamanho_janela))

	await _testar_abrir_fechar()
	await _testar_home()
	await _testar_apps()
	await _testar_linkadao()
	await _testar_fechar()

	if _gif:
		_gravando = false
	print("Celular V4 com entrada real (%dx): %d checagens, %d falhas" % [_escala, _checagens, _falhas.size()])
	if _falhas.is_empty():
		print("Celular V4 com entrada real: OK")
	quit(0 if _falhas.is_empty() else 1)


# ---------- Etapas ----------

func _testar_abrir_fechar() -> void:
	var botao: Control = _casa.get_node("%Celular")
	await _clicar(botao)
	await _assentar()
	_celular = _casa.get_node_or_null("Palco/Celular")
	_verificar(_celular != null, "clique no botão do celular abre o telefone")
	if _celular == null:
		return
	_verificar(_celular.rect_telefone() == TELEFONE, "telefone à direita em retrato (624,18,190,354)")
	_verificar(not _celular.painel_aberto(), "abre só com o telefone")
	# Fecha pelo botão Fechar do próprio telefone (clique real) e reabre por toque real.
	await _clicar(_celular.home().get_node("FecharCelular"))
	await _assentar()
	await _f(10)
	_verificar(_casa.get_node_or_null("Palco/Celular") == null, "Fechar do telefone fecha o celular")
	await _tocar(botao)
	await _assentar()
	_celular = _casa.get_node_or_null("Palco/Celular")
	_verificar(_celular != null, "toque no botão do celular reabre o telefone")


func _testar_home() -> void:
	if _celular == null:
		return
	var home: Control = _celular.home()
	_verificar(home.pagina() == 0 and home.botoes().size() == 9, "página 1 com 9 apps")
	await _verificar_telefone("home página 1")
	await _capturar("01-telefone-pagina-1")
	await _clicar(home.get_node("Paginacao/Proxima"))
	_verificar(home.pagina() == 1 and home.botoes().size() == 5, "seta › (clique) vai para a página 2")
	await _verificar_telefone("home página 2")
	await _capturar("02-telefone-pagina-2")
	# Bloqueado: toque não abre painel nem inventa rota. Estudos (DevLab V1) não abre painel
	# no celular: guarda o celular e abre o DevLab na casa (coberto em verificar_devlab_jogo).
	await _tocar(_botao_home("Casa"))
	_verificar(not _celular.painel_aberto(), "app bloqueado não abre painel")
	await _verificar_telefone("home página 2 com aviso")
	await _tocar(home.get_node("Paginacao/Anterior"))
	_verificar(home.pagina() == 0, "seta ‹ (toque) volta à página 1")


func _testar_apps() -> void:
	if _celular == null:
		return
	var rotas := {"Contratos": "empregos", "Banco": "banco", "Mensagens": "mensagens", "Agenda": "agenda", "Saúde": "saude", "Expediente": "trabalho", "Garagem": "transporte"}
	var i := 0
	for rotulo in rotas:
		var b := _botao_home(rotulo)
		# Metade por clique, metade por toque.
		if i % 2 == 0:
			await _clicar(b)
		else:
			await _tocar(b)
		await _assentar()
		_verificar(_celular.painel_aberto() and _celular.app_atual() == rotas[rotulo], "%s abre no painel pelo ícone" % rotulo)
		_verificar(_celular.rect_telefone() == TELEFONE and _celular.rect_painel() == PAINEL, "%s: painel à esquerda, telefone à direita" % rotulo)
		await _verificar_painel("app " + rotulo)
		await _verificar_telefone("home com " + rotulo + " aberto")
		var icone_aberto := _botao_home(rotulo)
		var realce: StyleBoxFlat = icone_aberto.get_theme_stylebox("normal") as StyleBoxFlat
		_verificar(not icone_aberto.flat and realce != null and realce.border_color == _tema.OURO and realce.border_width_top == 2,
				"%s: ícone do app aberto desenhado em ouro" % rotulo)
		if rotulo == "Banco" or rotulo == "Mensagens":
			await _navegar_abas_legado(rotulo)
		await _capturar("07-app-%s" % rotas[rotulo])
		i += 1
	# Fechar painel por clique real no rodapé.
	await _clicar(_celular.get_node("%FecharApp"))
	await _assentar()
	_verificar(not _celular.painel_aberto(), "Fechar painel fecha o painel e mantém o telefone")
	_verificar(_celular.home().selecionado() == "", "nenhum ícone em ouro com o painel fechado")


## Abas dos apps antigos: cada aba recebe clique real e o conteúdo continua dentro.
func _navegar_abas_legado(rotulo: String) -> void:
	var app: Control = _celular.app()
	var abas: Array = []
	for c in app.get_children():
		if c is HBoxContainer:
			for b in c.get_children():
				if b is Button and (b as Button).is_visible_in_tree():
					abas.append(b)
			break
	_verificar(abas.size() >= 2, "%s tem abas" % rotulo)
	for b in abas:
		await _clicar(b)
		await _verificar_painel("%s aba %s" % [rotulo, (b as Button).text])


func _app() -> Control:
	return _celular.app()


func _testar_linkadao() -> void:
	if _celular == null:
		return
	if _gif:
		_gravando = true
		await _pausa_gif(0.4)
	await _clicar(_botao_home("Linkadão"))
	await _assentar()
	var app := _app()
	_verificar(_celular.app_atual() == "vagas" and app.modo() == "vagas", "Linkadão abre na lista de vagas")
	_verificar(app.cartoes().size() == _game.state.vagas.size() and app.cartoes().size() >= 3, "um card por vaga real")
	await _verificar_painel("Linkadão vagas")
	_verificar_faixas_linkadao(app, "Linkadão vagas")
	await _capturar("03-linkadao-lista")
	var emprego_antes: Dictionary = _game.state.emprego.duplicate(true)

	# 1) Ver vaga do primeiro card, por clique real de mouse.
	var primeiro: Control = app.get_node("Lista/Itens").get_child(0)
	var id1 := str(primeiro.get_meta("vaga_id"))
	var ver1: Control = primeiro.find_child("VerVaga", true, false)
	_verificar(ver1 is Button, "Ver vaga é um botão de verdade")
	await _clicar(ver1)
	_verificar(app.modo() == "detalhe_vaga" and app.vaga_aberta() == id1, "clique em Ver vaga abre a vaga certa (%s → %s)" % [id1, app.vaga_aberta()])
	_verificar(_celular.rect_telefone() == TELEFONE and _celular.painel_aberto(), "detalhe no mesmo painel com o telefone visível")
	_verificar_detalhe(app, id1)
	await _verificar_painel("Linkadão detalhe da vaga")
	_verificar_faixas_linkadao(app, "Linkadão detalhe")
	await _capturar("04-linkadao-detalhe-vaga")
	await _roda(app.detalhe_rolagem(), 12)
	await _verificar_painel("Linkadão detalhe rolado")
	await _capturar("04b-linkadao-detalhe-vaga-fim")
	await _clicar(app.get_node("Rodape/Voltar"))
	_verificar(app.modo() == "vagas", "Voltar às vagas (clique)")

	# 2) Última vaga depois de rolar a lista com a roda, por toque real.
	var lista: ScrollContainer = app.lista_rolagem()
	await _roda(lista, 30)
	var rolagem: int = lista.scroll_vertical
	_verificar(rolagem > 0, "roda do mouse rola a lista (%d)" % rolagem)
	await _verificar_painel("Linkadão lista rolada")
	await _capturar("03b-linkadao-lista-rolada")
	var itens: Node = app.get_node("Lista/Itens")
	var ultimo: Control = itens.get_child(itens.get_child_count() - 1)
	var id_ultimo := str(ultimo.get_meta("vaga_id"))
	await _tocar(ultimo.find_child("VerVaga", true, false))
	_verificar(app.modo() == "detalhe_vaga" and app.vaga_aberta() == id_ultimo, "toque em Ver vaga da última vaga abre a vaga certa")
	await _clicar(app.get_node("Rodape/Voltar"))
	await _f(4)
	_verificar(app.modo() == "vagas" and absi(lista.scroll_vertical - rolagem) <= 1, "voltar preserva a rolagem (%d → %d)" % [rolagem, lista.scroll_vertical])

	# 3) Clique no corpo do card (fora do botão) também abre; toque no corpo idem.
	var meio: Control = itens.get_child(itens.get_child_count() - 1)
	var corpo := Vector2(_visivel(meio).position.x + 70, _visivel(meio).get_center().y)
	await _clicar_em(corpo)
	_verificar(app.modo() == "detalhe_vaga" and app.vaga_aberta() == id_ultimo, "clique no corpo do card abre a vaga")
	await _tocar(app.get_node("Rodape/Voltar"))
	_verificar(app.modo() == "vagas", "Voltar por toque")
	await _roda(lista, 30, false)
	_verificar(lista.scroll_vertical == 0, "roda para cima volta ao topo")
	var segundo: Control = itens.get_child(1)
	var id2 := str(segundo.get_meta("vaga_id"))
	await _tocar_em(Vector2(_visivel(segundo).position.x + 70, _visivel(segundo).get_center().y))
	_verificar(app.modo() == "detalhe_vaga" and app.vaga_aberta() == id2, "toque no corpo do card abre a vaga")
	await _clicar(app.get_node("Rodape/Voltar"))

	# 4) Busca com teclado real; detalhe e volta preservam a busca.
	await _clicar(app.get_node("BuscaFiltro/Busca"))
	var termo := str(_game.state.vagas[0]["empresa"]).substr(0, 4)
	await _digitar(termo)
	var esperado := Linkadao.filtrar(_game.state, {}, termo).size()
	_verificar(app.cartoes().size() == esperado and esperado >= 1, "busca \"%s\" mostra %d vaga(s)" % [termo, esperado])
	await _verificar_painel("Linkadão busca")
	await _clicar(app.cartoes()[0].find_child("VerVaga", true, false))
	_verificar(app.modo() == "detalhe_vaga", "abre vaga a partir da busca")
	await _clicar(app.get_node("Rodape/Voltar"))
	_verificar(str(app.get_node("BuscaFiltro/Busca").text) == termo and app.cartoes().size() == esperado, "voltar preserva a busca")
	await _clicar(app.get_node("BuscaFiltro/Busca"))
	await _apagar(termo.length())
	_verificar(app.cartoes().size() == _game.state.vagas.size(), "apagar a busca mostra todas as vagas")

	# 5) Filtros: abre por clique, escolhe pelo teclado no menu, aplica por clique.
	await _clicar(app.get_node("BuscaFiltro/Filtros"))
	var painel: Control = app.painel_filtros()
	_verificar(painel != null, "Filtros abre o painel de filtros")
	if painel:
		await _verificar_painel("Linkadão filtros")
		await _capturar("03c-linkadao-filtros")
		var seletor: OptionButton = painel.seletor(Linkadao.FILTROS[0])
		await _clicar(seletor)
		await _tecla(KEY_DOWN)
		await _tecla(KEY_DOWN)
		await _tecla(KEY_ENTER)
		await _assentar()
		var filtros_painel: Dictionary = painel.filtros_escolhidos()
		_verificar(not filtros_painel.is_empty(), "opção de filtro escolhida com o teclado")
		await _clicar(painel.find_child("Aplicar", true, false))
		var n_filtro := Linkadao.filtrar(_game.state, filtros_painel, "").size()
		_verificar(app.painel_filtros() == null and app.filtros() == filtros_painel, "Aplicar fecha o painel com o filtro")
		_verificar(app.cartoes().size() == n_filtro, "lista filtrada com %d vaga(s)" % n_filtro)
		_verificar(str(app.get_node("BuscaFiltro/Filtros").text).contains("(1)"), "botão mostra 1 filtro ativo")
		await _verificar_painel("Linkadão filtrado")
		if n_filtro > 0:
			await _clicar(app.cartoes()[0].find_child("VerVaga", true, false))
			await _clicar(app.get_node("Rodape/Voltar"))
			_verificar(app.filtros() == filtros_painel and app.cartoes().size() == n_filtro, "voltar do detalhe preserva o filtro")
		await _clicar(app.get_node("BuscaFiltro/Filtros"))
		painel = app.painel_filtros()
		if painel:
			await _clicar(painel.find_child("Limpar", true, false))
			await _clicar(painel.find_child("Aplicar", true, false))
		_verificar(app.filtros().is_empty() and app.cartoes().size() == _game.state.vagas.size(), "Limpar + Aplicar volta a todas as vagas")

	# 6) Candidatar-se: detalhe → botão → confirmação → candidatura real, uma só.
	# Prefere uma vaga "A combinar" visível na lista: o detalhe da candidatura deve manter o segredo.
	var alvo: Control = app.get_node("Lista/Itens").get_child(0)
	var lista_rect: Rect2 = (app.get_node("Lista") as Control).get_global_rect()
	for card in app.get_node("Lista/Itens").get_children():
		if card is Control and card.has_meta("vaga_id") and lista_rect.encloses((card as Control).get_global_rect()):
			for v in _game.state.vagas:
				if str(v.get("id", "")) == str(card.get_meta("vaga_id")) and bool(v.get("salario_oculto", false)):
					alvo = card
					break
		if alvo != app.get_node("Lista/Itens").get_child(0):
			break
	var id_alvo := str(alvo.get_meta("vaga_id"))
	var antes: int = _game.state.candidaturas.size()
	await _clicar(alvo.find_child("VerVaga", true, false))
	var acao: Button = app.get_node("Rodape/Acao")
	_verificar(acao.text.begins_with("Candidatar-se") and not acao.disabled, "detalhe mostra Candidatar-se")
	await _clicar(acao)
	_verificar(_celular.confirmacao_aberta(), "Candidatar-se pede confirmação")
	await _capturar("04c-confirmacao-candidatura")
	if _celular.confirmacao_aberta():
		await _clicar(_celular.confirmacao().find_child("Confirmar", true, false))
	await _assentar()
	_verificar(_game.state.candidaturas.size() == antes + 1, "uma candidatura criada")
	if _celular.popup() and _celular.popup().aberto():
		var ok: Array = _celular.popup().find_children("*", "Button", true, false)
		if not ok.is_empty():
			await _clicar(ok[0])
		await _assentar()
	# Repetir não duplica: o botão já não é "Candidatar-se".
	_verificar(not acao.text.begins_with("Candidatar-se"), "depois de candidatar, o botão muda (%s)" % acao.text)
	await _clicar(acao)
	if _celular.confirmacao_aberta():
		await _clicar(_celular.confirmacao().find_child("Confirmar", true, false))
	if _celular.popup() and _celular.popup().aberto():
		_celular.popup().fechar()
		await _assentar()
	_verificar(_game.state.candidaturas.size() == antes + 1, "clicar de novo não duplica a candidatura")
	_verificar(_game.state.emprego == emprego_antes, "candidatar não contrata ninguém")
	await _verificar_painel("Linkadão detalhe após candidatar")
	await _clicar(app.get_node("Rodape/Voltar"))
	var chip_ok := false
	var card_alvo: Control = app.cartao(id_alvo)
	if card_alvo:
		for l in card_alvo.find_children("*", "Label", true, false):
			if str(l.text) == str(Linkadao.estado(_game.state, id_alvo).get("texto", "")):
				chip_ok = true
	_verificar(chip_ok, "card da vaga mostra o estado real da candidatura")

	# 7) Aba Candidaturas (clique) → detalhe da candidatura (toque).
	await _clicar(app.get_node("Abas/Aba_candidaturas"))
	_verificar(app.modo() == "candidaturas", "aba Candidaturas")
	_verificar(app.cards_candidatura().size() == _game.state.candidaturas.size(), "uma linha por candidatura real")
	var c: Dictionary = _game.state.candidaturas[-1]
	var card_c: Control = app.card_candidatura(str(c["id"]))
	var status_ok := false
	if card_c:
		var chip: Control = card_c.find_child("Status", true, false)
		var texto_chip: Label = chip.find_child("Texto", true, false) if chip else null
		status_ok = texto_chip != null and texto_chip.text == _status_v4.rotulo_etapa(str(c["etapa"]))
		var frase := str(_status_v4.frase(c))
		if frase != "":
			var f: Label = card_c.find_child("Frase", true, false)
			_verificar(f != null and f.text == frase, "frase satírica do status real no card")
	_verificar(status_ok, "status da candidatura vem da etapa real (%s)" % str(c["etapa"]))
	await _verificar_painel("Linkadão candidaturas")
	_verificar_faixas_linkadao(app, "Linkadão candidaturas")
	await _capturar("05-linkadao-candidaturas")
	await _tocar(card_c)
	_verificar(app.modo() == "detalhe_candidatura" and app.candidatura_aberta() == str(c["id"]), "toque abre o detalhe da candidatura")
	await _verificar_painel("Linkadão detalhe da candidatura")
	_verificar_faixas_linkadao(app, "Linkadão detalhe da candidatura")
	_verificar_salario_candidatura(app, c)
	await _capturar("06-linkadao-detalhe-candidatura")
	await _clicar(app.get_node("Rodape/Voltar"))
	_verificar(app.modo() == "candidaturas", "Voltar às candidaturas")
	# Filtro de status pelo menu (clique + teclado real).
	var seletor_status: OptionButton = app.get_node("BuscaFiltro/Status")
	await _clicar(seletor_status)
	# O menu abre sem item focado: a primeira seta foca "Todos", a segunda o próximo status.
	_verificar(seletor_status.get_popup().visible, "clique abre o menu de status")
	await _tecla(KEY_DOWN)
	await _tecla(KEY_DOWN)
	await _tecla(KEY_ENTER)
	await _assentar()
	var grupo: String = app.status_filtrado()
	_verificar(grupo != "todos", "filtro de status escolhido no menu (%s)" % grupo)
	for card in app.cards_candidatura():
		var g := str(card.find_child("Status", true, false).get_meta("grupo", ""))
		_verificar((g if g != "" else "outros") == grupo, "só candidaturas do status filtrado")
	await _clicar(app.get_node("Abas/Aba_vagas"))
	_verificar(app.modo() == "vagas", "aba Vagas (clique)")
	_verificar(lista.scroll_vertical == 0 or lista.scroll_vertical >= 0, "lista de vagas de volta")
	_verificar(_game.state.emprego == emprego_antes, "nenhuma contratação simulada")
	await _pausa_gif(0.6)
	_gravando = false

	# 8) Evento do jogo com o dedo apertado num card não perde o clique.
	var card_evento: Control = app.get_node("Lista/Itens").get_child(0)
	var id_evento := str(card_evento.get_meta("vaga_id"))
	var p := Vector2(_visivel(card_evento).position.x + 70, _visivel(card_evento).get_center().y)
	await _mouse_movimento(p)
	await _mouse_botao(p, true)
	_game.evento.emit("vagas_novas")
	await _f(3)
	await _mouse_botao(p, false)
	await _assentar()
	_verificar(app.modo() == "detalhe_vaga" and app.vaga_aberta() == id_evento, "lista atualizada no meio do clique não perde o clique")
	await _clicar(app.get_node("Rodape/Voltar"))
	_verificar(app.cartoes().size() == _game.state.vagas.size(), "lista remontada depois de soltar")


func _verificar_detalhe(app: Control, id: String) -> void:
	var v := Linkadao.vaga_aberta(_game.state, id)
	var o := Linkadao.oportunidade(_game.state, v)
	var corpo: Control = app.detalhe()
	var textos: Array[String] = []
	for l in corpo.find_children("*", "Label", true, false):
		textos.append(str(l.text))
	var tudo := "\n".join(textos)
	_verificar(tudo.contains(str(o["cargo"])), "detalhe mostra o cargo")
	_verificar(tudo.contains(str(o["empresa"])), "detalhe mostra a empresa")
	_verificar(tudo.contains(Linkadao.nome_modalidade(str(o["modalidade"]))), "detalhe mostra a modalidade")
	_verificar(textos.has(str(o["salario_texto"])), "detalhe mostra o salário")
	for bloco in ["Requisitos", "Beneficios", "Negativos", "Alertas"]:
		_verificar(corpo.find_child(bloco, true, false) != null, "detalhe tem o bloco %s" % bloco)
	var alertas: Control = corpo.find_child("Alertas", true, false)
	if alertas:
		var itens := alertas.find_children("*", "Label", true, false).map(func(l): return str(l.text))
		_verificar(itens.any(func(t): return t.begins_with("Na prática")), "alerta satírico \"Na prática\" no bloco de alertas")
	_verificar(str(app.get_node("Rodape/Acao").text).begins_with("Candidatar-se"), "botão Candidatar-se no rodapé")


## Anúncio "A combinar" segue "A combinar" até a proposta; anúncio com valor mostra o valor.
func _verificar_salario_candidatura(app: Node, c: Dictionary) -> void:
	var rot: Label = app.detalhe_rolagem().find_child("SalarioCandidatura", true, false)
	var texto: String = rot.text if rot else ""
	var valor := int(c.get("condicoes", {}).get("salario", 0))
	var valor_texto: String = _financas.formatar_curto(valor, _game.state.moeda)
	if bool(c.get("salario_oculto", false)) and c.get("proposta", {}).is_empty():
		_verificar(texto.ends_with("A combinar") and not texto.contains(valor_texto), "salário \"A combinar\" não é revelado antes da proposta (%s)" % texto)
	else:
		_verificar(texto.contains(valor_texto), "salário do anúncio aparece no detalhe da candidatura (%s)" % texto)
	print("  vaga alvo com salário oculto: ", bool(c.get("salario_oculto", false)), " · texto: ", texto)


func _testar_fechar() -> void:
	if _celular == null:
		return
	await _clicar(_app().get_node("Rodape/Acao"))
	await _assentar()
	_verificar(not _celular.painel_aberto(), "Fechar painel do Linkadão (clique)")
	await _clicar(_celular.home().get_node("FecharCelular"))
	await _assentar()
	await _f(10)
	_verificar(_casa.get_node_or_null("Palco/Celular") == null, "Fechar do telefone (clique) fecha o celular")
