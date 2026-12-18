extends Control
## Pequeno cenário pixelado original: mesa em casa, escritório e deslocamento.
var _dev: FiguraPersonagem
var _posto: PostoTrabalho
var mostra_posto := false
var _colega: BonecoDev
var _janela: Control
var _npc: FiguraPersonagem
var _npc_base := Vector2.ZERO
var _tempo := 0.0
var _ultimo := -1

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dev = FiguraPersonagem.new()
	add_child(_dev)
	_dev.definir(Game.state.personagem, true)
	_posto = PostoTrabalho.new()
	_posto.visible = false
	_posto.position = Vector2(0, 18)
	add_child(_posto)
	_colega = BonecoDev.new()
	_colega.escala = 1
	add_child(_colega)
	_janela = Control.new()
	_janela.clip_contents = true
	_janela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_janela.visible = false
	add_child(_janela)
	_npc = FiguraPersonagem.new()
	_janela.add_child(_npc)
	atualizar()

func atualizar() -> void:
	var j: Dictionary = Game.state.trabalho.get("jornada", {})
	var viagem: bool = j.get("fase", "") == "trajeto"
	_dev.definir(Game.state.personagem, true)
	_dev.definir_base(Expressoes.do_jogador(Game.state))
	var casa: bool = j.get("local", "casa") == "casa"
	var fase := str(j.get("fase", ""))
	var conversa_posto := fase in ["daily", "justificativa", "onboarding", "interrupcao"]
	mostra_posto = not viagem and not conversa_posto and PostoV1.preset_de(Game.state.personagem) != ""
	_posto.visible = mostra_posto
	_dev.visible = not viagem and not mostra_posto
	if mostra_posto:
		size = Vector2(240, 274)
		_posto.definir(Game.state.personagem, fase in ["quadro", "desafio"])
	else:
		size = Vector2(236, 274)
	var gestor := fase in ["daily", "justificativa", "onboarding"]
	var mostra_npc := not viagem and (not casa or fase in ["daily", "justificativa", "onboarding", "interrupcao"])
	var aparencia_npc: Dictionary = Catalogo.chefe(str(Game.state.emprego.get("chefe", "")))["aparencia"] if gestor else Trabalho.colega(Game.state)["aparencia"]
	var conversa := fase in ["daily", "justificativa", "onboarding", "interrupcao"]
	var paper_npc := conversa and CatalogoPaper.combinacao_pronta(aparencia_npc)
	_janela.visible = mostra_npc and paper_npc
	_colega.visible = mostra_npc and not paper_npc
	_colega.escala = 1
	_colega.aparencia = aparencia_npc
	if _janela.visible:
		_npc.definir(aparencia_npc)
		_npc.definir_base(Expressoes.do_npc(Expressoes.contexto_da_fase(fase), gestor, str(aparencia_npc.get("expressao", ""))))
		_janela.size = Vector2(72, 84) if casa else Vector2(88, 120)
		_npc.position = _npc.posicao_do_rosto(_janela.size)
		_npc_base = Vector2(150, 86) if casa else Vector2(136, 64)
	if conversa and _janela.visible and not _dev.esta_falando():
		if not _npc.esta_falando():
			_npc.comecar_fala()
	elif _npc.esta_falando():
		_npc.parar_fala()
	if mostra_posto:
		_janela.visible = false
		_colega.visible = false
		if _npc.esta_falando():
			_npc.parar_fala()
	if casa and _colega.visible:
		var retrato := AtlasTexture.new()
		retrato.atlas = _colega.texture
		retrato.region = Rect2(BonecoDev.regiao_rosto(_colega.aparencia))
		_colega.texture = retrato
		_colega.custom_minimum_size = Vector2(46, 54)
		_colega.size = Vector2(46, 54)
	queue_redraw()

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_tempo += delta
	var passo := 0 if Settings.reduzir_movimento else int(_tempo * 6)
	# O paper doll só tem a pose em pé. Não inventa o sentar: fica parado no escritório.
	if mostra_posto:
		_posto.position = Vector2(0, 18)
	elif _dev.usa_paper():
		_dev.position = Vector2(20, 12)
	else:
		_dev.position = Vector2(6, 98 + (0 if Settings.reduzir_movimento else roundi(sin(_tempo * 2))))
	var em_casa: bool = Game.state.trabalho.get("jornada", {}).get("local", "casa") == "casa"
	var balanco := 0.0 if Settings.reduzir_movimento else float(roundi(sin(_tempo * 2 + 1)))
	_colega.position = Vector2(154 if em_casa else 136, (93 if em_casa else 72) + balanco)
	_janela.position = _npc_base + Vector2(0, balanco)
	if passo != _ultimo:
		_ultimo = passo
		queue_redraw()

func caixa(x: float, y: float, w: float, h: float, cor: Color) -> void:
	draw_rect(Rect2(x, y, w, h), cor)

func _draw() -> void:
	if Game.state == null:
		return
	var j: Dictionary = Game.state.trabalho.get("jornada", {})
	caixa(0, 0, size.x, size.y, Paleta.AZUL_NOITE)
	if mostra_posto:
		return
	if j.get("fase", "") == "trajeto":
		caixa(0, 0, 236, 125, Paleta.AZUL_FOCO)
		for i in 5:
			var x := float(posmod(i * 60 - _ultimo * 4, 300) - 60)
			caixa(x, 35 + (i % 2) * 20, 40, 110, Paleta.LILAS)
			caixa(x + 8, 50 + (i % 2) * 20, 8, 12, Paleta.AMARELO)
		caixa(0, 145, 236, 129, Paleta.TEXTO_DESATIVADO)
		for i in 4:
			caixa(posmod(i * 80 - _ultimo * 8, 320) - 60, 238, 38, 4, Paleta.PAPEL)
		var modo := str(j.get("transporte_volta" if j.get("volta", false) else "transporte", "onibus"))
		if modo == "pe":
			caixa(110, 160, 18, 28, Paleta.ROSA)
			caixa(112, 144, 14, 14, Paleta.PAPEL)
			var passo := 0 if Settings.reduzir_movimento else posmod(_ultimo, 2) * 8
			draw_line(Vector2(115, 188), Vector2(106 - passo, 216), Paleta.AZUL_NOITE, 6)
			draw_line(Vector2(124, 188), Vector2(136 + passo, 216), Paleta.AZUL_NOITE, 6)
		elif modo in ["bicicleta", "moto"]:
			draw_circle(Vector2(80, 216), 14, Paleta.TINTA)
			draw_circle(Vector2(156, 216), 14, Paleta.TINTA)
			draw_line(Vector2(80, 216), Vector2(126, 186), Paleta.AMARELO, 4)
			draw_line(Vector2(126, 186), Vector2(156, 216), Paleta.AMARELO, 4)
			caixa(108, 155, 16, 36, Paleta.ROSA)
			caixa(112, 141, 14, 14, Paleta.PAPEL)
		else:
			caixa(48, 160, 148, 52, Paleta.AMARELO if modo == "onibus" else Paleta.VERDE)
			for i in (4 if modo == "onibus" else 2):
				caixa(60 + i * 30, 169, 23, 18, Paleta.AZUL_NOITE)
			draw_circle(Vector2(76, 215), 12, Paleta.TINTA)
			draw_circle(Vector2(168, 215), 12, Paleta.TINTA)
		return
	var casa: bool = j.get("local", "casa") == "casa"
	caixa(8, 12, 108, 76, Paleta.TINTA)
	caixa(12, 16, 100, 68, Paleta.AZUL_FOCO)
	caixa(60, 16, 4, 68, Paleta.PAPEL)
	caixa(12, 48, 100, 4, Paleta.PAPEL)
	caixa(0, 232, 236, 42, Paleta.DESATIVADO if casa else Paleta.LILAS)
	# Cadeira com encosto, assento, coluna e rodízios.
	caixa(24, 146, 16, 65, Paleta.TINTA)
	caixa(28, 150, 12, 56, Paleta.AZUL)
	caixa(32, 206, 65, 10, Paleta.TINTA)
	caixa(36, 206, 56, 6, Paleta.AZUL)
	caixa(57, 216, 6, 29, Paleta.TINTA)
	caixa(36, 244, 48, 5, Paleta.TINTA)
	caixa(34, 249, 10, 5, Paleta.TINTA)
	caixa(78, 249, 10, 5, Paleta.TINTA)
	# Mesa, monitor com moldura/pedestal, teclado, mouse e gabinete.
	caixa(106, 177, 122, 10, Paleta.AMARELO_ESCURO)
	caixa(112, 187, 7, 57, Paleta.TINTA)
	caixa(216, 187, 7, 57, Paleta.TINTA)
	caixa(129, 85, 94, 72, Paleta.TINTA)
	caixa(133, 89, 86, 60, Paleta.FUNDO_TERMINAL)
	caixa(174, 157, 8, 12, Paleta.LILAS)
	caixa(157, 168, 42, 5, Paleta.TINTA)
	caixa(212, 152, 3, 3, Paleta.VERDE)
	caixa(117, 170, 35, 5, Paleta.CINZA_CLARO)
	for i in 7:
		caixa(119 + i * 4, 171, 2, 2, Paleta.TINTA)
	caixa(205, 169, 8, 6, Paleta.PAPEL)
	caixa(172, 195, 35, 49, Paleta.TINTA)
	caixa(176, 199, 27, 41, Paleta.LILAS)
	caixa(180, 203, 19, 3, Paleta.TINTA)
	caixa(180, 211, 4, 4, Paleta.VERDE)
	for i in 4:
		caixa(180, 222 + i * 4, 19, 2, Paleta.TEXTO_DESATIVADO)
	if j.get("fase", "") not in ["daily", "justificativa", "onboarding", "interrupcao"]:
		caixa(141, 103, 26 + posmod(_ultimo, 4) * 6, 3, Paleta.VERDE)
		caixa(141, 115, 54, 3, Paleta.AZUL_FOCO)
		caixa(141, 127, 36, 3, Paleta.ROSA)


func reagir_jogador(id: String) -> void:
	_dev.tocar_expressao(id, 4.0)
	_npc.parar_fala()
	_dev.comecar_fala(2.4)


func reagir_npc(id: String) -> void:
	_npc.tocar_expressao(id, 4.0)
	if not _janela.visible:
		return
	_npc.position = _npc.posicao_do_rosto(_janela.size)
