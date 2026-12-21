extends Control
## Laboratório isolado das moradias V1. Não entra no fluxo do jogador.
## O piloto ilustrado é só referência. O personagem jogável continua FiguraPersonagem.

const ACOES_PILOTO: Array[String] = ["ociosidade", "andar_frente", "andar_direita", "andar_esquerda", "andar_costas"]

var _compositor: CompositorMoradia
var _moradores: Moradores
var _piloto: TextureRect
var _status: Label
var _controles: Control
var _moradia := "quitinete"
var _layout: Dictionary = {}
var _grupo := "brasil"
var _lugar := "Paraíba"
var _minuto := 12 * 60
var _pet := "pug"
var _mostrar_piloto := false
var _acao_piloto := "ociosidade"
var _quadro_piloto := 0
var _tempo_piloto := 0.0
var _ancoras := false
var _circulacao := false
var _reduzir := false
var _aparencia: Dictionary = {}


func _ready() -> void:
	_layout = CatalogoMoradiasV1.layout_inicial()
	_aparencia = Catalogo.personagem_padrao()
	if Game.state != null:
		_aparencia = Game.state.personagem
		_grupo = Game.state.regiao_grupo
		_lugar = Game.state.regiao_lugar
		_minuto = Game.state.minuto
	var palco := $Palco
	_compositor = CompositorMoradia.new()
	_compositor.name = "Compositor"
	palco.add_child(_compositor)
	_moradores = Moradores.new()
	_moradores.name = "Moradores"
	_moradores.size = CatalogoMoradiasV1.PALCO
	palco.add_child(_moradores)
	_piloto = TextureRect.new()
	_piloto.name = "Piloto"
	_piloto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_piloto.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_piloto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_piloto.stretch_mode = TextureRect.STRETCH_KEEP
	_piloto.visible = false
	palco.add_child(_piloto)
	_montar_controles()
	_aplicar()


func _process(delta: float) -> void:
	if not _mostrar_piloto or _reduzir:
		return
	_tempo_piloto += delta
	if _tempo_piloto < 0.18:
		return
	_tempo_piloto = 0.0
	_quadro_piloto = (_quadro_piloto + 1) % 4
	_mostrar_quadro_piloto()


func _montar_controles() -> void:
	_controles = PanelContainer.new()
	_controles.name = "Controles"
	_controles.position = Vector2(8, 248)
	_controles.size = Vector2(828, 134)
	$Palco.add_child(_controles)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 4)
	_controles.add_child(coluna)
	_status = Label.new()
	_status.theme_type_variation = "Sub"
	coluna.add_child(_status)
	coluna.add_child(_linha([
		["Quitinete", func(): _trocar_moradia("quitinete")],
		["Apartamento", func(): _trocar_moradia("apartamento")],
		["Casa", func(): _trocar_moradia("casa")],
		["Inicial", func(): _layout = CatalogoMoradiasV1.layout_inicial(); _aplicar()],
		["Melhorada", func(): _layout = CatalogoMoradiasV1.layout_melhorado(); _aplicar()],
	]))
	coluna.add_child(_linha([
		["Cama+", func(): _somar("cama", 4)],
		["PC+", func(): _somar("computador", 4)],
		["Gelad.+", func(): _somar("geladeira", 4)],
		["Cadeira+", func(): _somar("cadeira", 4)],
		["Mesa+", func(): _somar("mesa", 2)],
		["Sofá+", func(): _somar("sofa", 2)],
	]))
	coluna.add_child(_linha([
		["Paraíba", func(): _trocar_regiao("brasil", "Paraíba")],
		["São Paulo", func(): _trocar_regiao("brasil", "São Paulo")],
		["Amazonas", func(): _trocar_regiao("brasil", "Amazonas")],
		["Rio", func(): _trocar_regiao("brasil", "Rio de Janeiro")],
		["Manhã", func(): _minuto = 7 * 60 + 30; _aplicar()],
		["Dia", func(): _minuto = 12 * 60; _aplicar()],
		["Tarde", func(): _minuto = 17 * 60 + 30; _aplicar()],
		["Noite", func(): _minuto = 21 * 60; _aplicar()],
	]))
	coluna.add_child(_linha([
		["Sem pet", func(): _pet = ""; _aplicar()],
		["Pug", func(): _pet = "pug"; _aplicar()],
		["Laranja", func(): _pet = "laranja"; _aplicar()],
		["Peixe", func(): _pet = "peixe"; _aplicar()],
		["Piloto", func(): _mostrar_piloto = not _mostrar_piloto; _aplicar()],
		["Âncoras", func(): _ancoras = not _ancoras; _aplicar()],
		["Circulação", func(): _circulacao = not _circulacao; _aplicar()],
		["Reduzir", func(): _reduzir = not _reduzir; _aplicar()],
		["Porta", func(): _layout["porta"] = (int(_layout.get("porta", 0)) + 1) % 3; _aplicar()],
	]))


func _linha(itens: Array) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 4)
	for item in itens:
		var botao := Button.new()
		botao.text = str(item[0])
		botao.pressed.connect(item[1])
		linha.add_child(botao)
	return linha


func _trocar_moradia(id: String) -> void:
	_moradia = id
	_aplicar()


func _trocar_regiao(grupo: String, lugar: String) -> void:
	_grupo = grupo
	_lugar = lugar
	_aplicar()


func _somar(chave: String, maximo: int) -> void:
	_layout[chave] = int(_layout.get(chave, 1)) % maximo + 1
	_aplicar()


func _aplicar() -> void:
	_compositor.configurar(_moradia, _layout, _grupo, _lugar, _minuto)
	_compositor.definir_ancoras(_ancoras)
	_compositor.definir_circulacao(_circulacao)
	_compositor.modulate = Color.WHITE
	var pe := CatalogoMoradiasV1.pe_personagem(_moradia)
	_moradores.pe_personagem = pe
	_moradores.area_passeio = CatalogoMoradiasV1.area_passeio(_moradia)
	_moradores.motor_ativo = not _reduzir
	_moradores.modulate = CatalogoMoradiasV1.cor_periodo(CatalogoMoradiasV1.periodo_de(_minuto))
	var pet := {}
	if _pet == "pug":
		pet = {"tipo": "cachorro", "raca": "pug", "nome": "Pug"}
		_moradores.canto_pet = CatalogoMoradiasV1.pe_pet(_moradia)
	elif _pet == "laranja":
		pet = {"tipo": "gato", "raca": "laranja", "nome": "Laranja"}
		_moradores.canto_pet = CatalogoMoradiasV1.pe_pet(_moradia)
	elif _pet == "peixe":
		pet = {"tipo": "peixe", "raca": "peixe", "nome": "Peixe"}
		_moradores.canto_pet = CatalogoMoradiasV1.pe_peixe(_moradia)
	_moradores.mostrar(_aparencia, pet)
	_moradores.visible = not _mostrar_piloto
	_piloto.visible = _mostrar_piloto
	if _mostrar_piloto:
		_mostrar_quadro_piloto()
	var periodo := CatalogoMoradiasV1.periodo_de(_minuto)
	var regiao := CatalogoMoradiasV1.id_regiao(_grupo, _lugar)
	var vista := regiao if regiao != "" else "vista neutra"
	_status.text = "Lab candidato · %s · %s · %s · %s · piloto=%s" % [
		_moradia, _lugar, periodo, vista, "sim" if _mostrar_piloto else "não",
	]


func _mostrar_quadro_piloto() -> void:
	var caminho := ProjectSettings.globalize_path("res://" + CatalogoMoradiasV1.caminho_piloto(_acao_piloto, _quadro_piloto))
	var img := Image.load_from_file(caminho)
	if img == null:
		return
	_piloto.texture = ImageTexture.create_from_image(img)
	_piloto.size = Vector2(128, 256)
	var pe := CatalogoMoradiasV1.pe_personagem(_moradia)
	_piloto.position = pe - Vector2(64, 244)
	_piloto.modulate = CatalogoMoradiasV1.cor_periodo(CatalogoMoradiasV1.periodo_de(_minuto))


func ocultar_controles() -> void:
	if _controles != null:
		_controles.visible = false


func mostrar_controles() -> void:
	if _controles != null:
		_controles.visible = true
