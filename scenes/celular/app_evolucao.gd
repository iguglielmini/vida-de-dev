extends AppCelular
## App Evolução (ADR 0015, lote Evolução V1): página 2 do celular, painel à esquerda.
## Mostra level, XP da faixa atual, os dois saldos (técnicos e livres) e os oito atributos.
## Cada "+" pede confirmação; o ponto só vira permanente por Game.atribuir_ponto.
## Não existe "−", restaurar nem rascunho: o que foi confirmado não volta.
## Coordenadas do layout do pacote (layout.json → "evolucao"), locais ao painel 584×354.

const CABECALHO := Rect2(24, 18, 536, 44)
const SELETOR := Rect2(24, 66, 536, 28)
const GRUPO_HARD := Rect2(24, 100, 264, 182)
const GRUPO_PESSOAL := Rect2(296, 100, 264, 182)
const AVISO_RECT := Rect2(24, 283, 536, 19)
const RODAPE := Rect2(16, 304, 552, 34)
const LINHA_TOPO := 28.0
const LINHA_PASSO := 30.0
const LINHA_ALTURA := 28.0
const LARGURA_BARRA := 300.0

var _pool := Progressao.POOL_TECNICOS
var _level: Label
var _xp: Label
var _trilho: Panel
var _preenchimento: TextureRect
var _botao_tecnicos: Button
var _botao_livres: Button
var _linhas: Dictionary = {}
var _aviso: Label
var _voltar: Button
var _fechar: Button
var _mensagem := ""


func painel_cheio() -> bool:
	return true


func _ready() -> void:
	size = Vector2(584, 354)
	montar()


func titulo() -> String:
	return "EVOLUÇÃO"


func montar() -> void:
	var s := Game.state
	_pool = Progressao.POOL_TECNICOS if Progressao.saldo(s, Progressao.POOL_TECNICOS) > 0 or Progressao.saldo(s, Progressao.POOL_LIVRES) == 0 else Progressao.POOL_LIVRES
	_montar_cabecalho()
	_montar_seletor()
	_grupo("GrupoHard", GRUPO_HARD, "grupo_hard", "</>  Habilidades técnicas", TemaCelularV4.AZUL, Progressao.HARD)
	_grupo("GrupoPessoal", GRUPO_PESSOAL, "grupo_pessoal", "Atributos pessoais", TemaCelularV4.LILAS, Progressao.PESSOAIS)
	_aviso = TemaEvolucao.rotulo("", 16, TemaCelularV4.CREME)
	_aviso.name = "Aviso"
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.clip_text = true
	_por(_aviso, AVISO_RECT)
	_montar_rodape()
	atualizar()


func _por(no: Control, r: Rect2) -> void:
	no.position = r.position
	no.size = r.size
	add_child(no)


func _montar_cabecalho() -> void:
	var cab := HBoxContainer.new()
	cab.name = "Cabecalho"
	cab.add_theme_constant_override("separation", 8)
	_por(cab, CABECALHO)
	var marca := TextureRect.new()
	marca.texture = TemaEvolucao.icone("level_up")
	marca.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	marca.custom_minimum_size = Vector2(28, 28)
	marca.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	marca.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	marca.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(marca)
	cab.add_child(TemaEvolucao.rotulo("EVOLUÇÃO", 24, TemaCelularV4.OURO))
	cab.add_child(TemaEvolucao.rotulo("|", 24, TemaCelularV4.LILAS))
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 1)
	cab.add_child(col)
	var topo := HBoxContainer.new()
	col.add_child(topo)
	_level = TemaEvolucao.rotulo("", 19, TemaCelularV4.CREME)
	_level.name = "Level"
	_level.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(_level)
	_xp = TemaEvolucao.rotulo("", 17, TemaCelularV4.CREME)
	_xp.name = "XP"
	_xp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	topo.add_child(_xp)
	_trilho = Panel.new()
	_trilho.name = "BarraXP"
	_trilho.custom_minimum_size = Vector2(0, 14)
	_trilho.add_theme_stylebox_override("panel", TemaEvolucao.caixa("trilho_xp"))
	col.add_child(_trilho)
	_preenchimento = TextureRect.new()
	_preenchimento.name = "Preenchimento"
	_preenchimento.texture = load(TemaEvolucao.PASTA + "componentes/preenchimento_xp.png")
	_preenchimento.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_preenchimento.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preenchimento.stretch_mode = TextureRect.STRETCH_TILE
	_preenchimento.position = Vector2(3, 3)
	_preenchimento.size = Vector2(0, 8)
	_preenchimento.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trilho.add_child(_preenchimento)
	_trilho.resized.connect(_desenhar_barra)


func _montar_seletor() -> void:
	var linha := HBoxContainer.new()
	linha.name = "Seletor"
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 10)
	_por(linha, SELETOR)
	_botao_tecnicos = _botao_pool(Progressao.POOL_TECNICOS)
	linha.add_child(_botao_tecnicos)
	_botao_livres = _botao_pool(Progressao.POOL_LIVRES)
	linha.add_child(_botao_livres)
	_botao_tecnicos.focus_neighbor_right = _botao_tecnicos.get_path_to(_botao_livres)
	_botao_livres.focus_neighbor_left = _botao_livres.get_path_to(_botao_tecnicos)


func _botao_pool(pool: String) -> Button:
	var b := Button.new()
	b.name = "Pool_" + pool
	b.toggle_mode = true
	b.custom_minimum_size = Vector2(200, 28)
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(trocar_pool.bind(pool))
	return b


func _grupo(nome: String, r: Rect2, estilo: String, titulo_grupo: String, cor: Color, ids: Array) -> void:
	var caixa := Panel.new()
	caixa.name = nome
	caixa.add_theme_stylebox_override("panel", TemaEvolucao.caixa(estilo))
	_por(caixa, r)
	var t := TemaEvolucao.rotulo(titulo_grupo.to_upper(), 17, cor)
	t.position = Vector2(10, 4)
	t.size = Vector2(r.size.x - 20, 20)
	caixa.add_child(t)
	for i in ids.size():
		var l := LinhaAtributo.new(ids[i], LINHA_ALTURA)
		l.position = Vector2(8, LINHA_TOPO + i * LINHA_PASSO)
		l.size = Vector2(r.size.x - 16, LINHA_ALTURA)
		l.pedir.connect(_pedir)
		caixa.add_child(l)
		_linhas[ids[i]] = l


func _montar_rodape() -> void:
	var linha := HBoxContainer.new()
	linha.name = "Rodape"
	linha.add_theme_constant_override("separation", 12)
	_por(linha, RODAPE)
	_voltar = Button.new()
	_voltar.name = "Voltar"
	_voltar.text = "Voltar"
	_voltar.icon = load("res://assets/art/ui/celular_v4/glifos/voltar.png")
	_voltar.custom_minimum_size = Vector2(200, 34)
	_voltar.add_theme_font_size_override("font_size", 17)
	_voltar.add_theme_constant_override("icon_max_width", 18)
	TemaCelularV4.aplicar(_voltar)
	_voltar.pressed.connect(_fechar_painel)
	linha.add_child(_voltar)
	var espaco := Control.new()
	espaco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	espaco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(espaco)
	_fechar = Button.new()
	_fechar.name = "FecharPainel"
	_fechar.text = "Fechar painel"
	_fechar.custom_minimum_size = Vector2(220, 34)
	_fechar.add_theme_font_size_override("font_size", 17)
	TemaCelularV4.aplicar(_fechar)
	_fechar.pressed.connect(_fechar_painel)
	linha.add_child(_fechar)


func _fechar_painel() -> void:
	if celular:
		celular.fechar_painel()


# ---------- Estado ----------

## Tudo vem do domínio: level, faixa de XP, saldos, valores e se o "+" vale agora.
func atualizar() -> void:
	var s := Game.state
	var tecnicos := Progressao.saldo(s, Progressao.POOL_TECNICOS)
	var livres := Progressao.saldo(s, Progressao.POOL_LIVRES)
	_level.text = "LEVEL %d / %d" % [Progressao.level(s), Progressao.MAX_LEVEL]
	if Progressao.no_nivel_maximo(s):
		_xp.text = "Nível máximo"
	else:
		_xp.text = "%d / %d XP" % [Progressao.xp_da_faixa(s), Progressao.xp_da_proxima(s)]
	_desenhar_barra()
	_botao_tecnicos.text = "</>  Técnicos: %d" % tecnicos
	_botao_livres.text = "Livres: %d" % livres
	_botao_tecnicos.set_pressed_no_signal(_pool == Progressao.POOL_TECNICOS)
	_botao_livres.set_pressed_no_signal(_pool == Progressao.POOL_LIVRES)
	TemaCelularV4.aplicar(_botao_tecnicos, _pool == Progressao.POOL_TECNICOS)
	TemaCelularV4.aplicar(_botao_livres, _pool == Progressao.POOL_LIVRES)
	for id in _linhas:
		var pode := Progressao.pode_atribuir(s, id, _pool)
		var fora_do_pool := _pool == Progressao.POOL_TECNICOS and not Progressao.eh_hard(id)
		(_linhas[id] as LinhaAtributo).atualizar(Progressao.valor(s, id), pode, fora_do_pool)
	if _mensagem != "":
		_aviso.text = _mensagem
		_aviso.add_theme_color_override("font_color", TemaCelularV4.OURO)
	else:
		_aviso.text = _texto_aviso(tecnicos, livres)
		_aviso.add_theme_color_override("font_color", TemaCelularV4.CREME)


func _texto_aviso(tecnicos: int, livres: int) -> String:
	if tecnicos + livres == 0:
		return "Sem pontos agora. Cada level novo dá 1 técnico e 1 livre."
	if _pool == Progressao.POOL_TECNICOS:
		return "Pontos técnicos: apenas Hard Skills."
	return "Pontos livres: qualquer habilidade ou atributo."


## Barra da faixa atual: XP dentro do level sobre o XP da faixa, nunca o total.
func _desenhar_barra() -> void:
	if _preenchimento == null or _trilho == null:
		return
	var s := Game.state
	var util := maxf(0.0, _trilho.size.x - 6.0)
	var fracao := 1.0
	if not Progressao.no_nivel_maximo(s) and Progressao.xp_da_proxima(s) > 0:
		fracao = clampf(float(Progressao.xp_da_faixa(s)) / float(Progressao.xp_da_proxima(s)), 0.0, 1.0)
	_preenchimento.size = Vector2(roundf(util * fracao), 8)
	_preenchimento.visible = _preenchimento.size.x >= 1.0


func trocar_pool(pool: String) -> void:
	if pool != Progressao.POOL_TECNICOS and pool != Progressao.POOL_LIVRES:
		return
	_pool = pool
	_mensagem = ""
	atualizar()


func pool() -> String:
	return _pool


func atualizar_por_evento(nome: String) -> void:
	if nome == "level_up":
		_mensagem = "Subiu para o level %d. Novos pontos para distribuir." % Progressao.level(Game.state)
	if nome in ["progressao", "level_up"]:
		atualizar()


# ---------- Atribuição ----------

func _pedir(id: String) -> void:
	var s := Game.state
	if celular == null or not Progressao.pode_atribuir(s, id, _pool):
		return
	# ID fixado ao pedir: se outro toque já efetivou, este não debita de novo.
	var operacao := Progressao.proxima_operacao(s)
	var pool_pedido := _pool
	var nome := str(Progressao.NOMES[id])
	var valor := Progressao.valor(s, id)
	var origem_ponto := "técnico" if pool_pedido == Progressao.POOL_TECNICOS else "livre"
	celular.confirmar(
		"Atribuir 1 ponto %s em %s?" % [origem_ponto, nome],
		"%s vai de %d para %d. %s" % [nome, valor, valor + 1, TemaEvolucao.AVISO],
		_efetivar.bind(id, pool_pedido, operacao),
		"Atribuir")


func _efetivar(id: String, pool_pedido: String, operacao: String) -> void:
	var ok := Game.atribuir_ponto(id, pool_pedido, operacao)
	_mensagem = "" if ok else "Não deu para salvar. O ponto não foi atribuído."
	atualizar()
	var l: LinhaAtributo = _linhas.get(id)
	if l and not l.botao().disabled:
		l.botao().grab_focus()
	else:
		primeiro_foco().grab_focus()


func primeiro_foco() -> Control:
	for id in Progressao.TODOS:
		var b: Button = (_linhas[id] as LinhaAtributo).botao()
		if not b.disabled:
			return b
	return _botao_tecnicos if _pool == Progressao.POOL_TECNICOS else _botao_livres


func linha(id: String) -> LinhaAtributo:
	return _linhas.get(id)


func texto_level() -> String:
	return _level.text


func texto_xp() -> String:
	return _xp.text


func texto_aviso() -> String:
	return _aviso.text


func largura_preenchimento() -> float:
	return _preenchimento.size.x if _preenchimento.visible else 0.0


func botao_pool(pool_id: String) -> Button:
	return _botao_tecnicos if pool_id == Progressao.POOL_TECNICOS else _botao_livres
