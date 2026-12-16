extends Control
## Novo jogo em 5 etapas: Personagem, Pet, Origem, Região e Confirmar.
## As etapas gravam num dicionário só ("escolhas"); a partida é criada no fim.

const CENA_MENU := "res://scenes/menu/tela_inicial.tscn"
const CENA_MUDANCA := "res://scenes/mudanca/mudanca.tscn"
const ETAPAS := [
	["Personagem", preload("res://scenes/novo_jogo/etapa_personagem.gd")],
	["Pet", preload("res://scenes/novo_jogo/etapa_pet.gd")],
	["Origem", preload("res://scenes/novo_jogo/etapa_origem.gd")],
	["Região", preload("res://scenes/novo_jogo/etapa_regiao.gd")],
	["Confirmar", preload("res://scenes/novo_jogo/etapa_confirmar.gd")],
]

@onready var _passos: HBoxContainer = %Passos
@onready var _conteudo: Control = %Conteudo
@onready var _voltar: Button = %Voltar
@onready var _proximo: Button = %Proximo

var escolhas := {
	"personagem": Catalogo.personagem_padrao(),
	"pet": {"tipo": "cachorro", "raca": "caramelo", "nome": ""},
	"origem": "bootcamp",
	"regiao_grupo": "brasil",
	"regiao_lugar": "Paraíba",
}
var _indice := 0
var _etapa: EtapaNovoJogo


func _ready() -> void:
	# A combinação média com cabelo curto e camiseta já tem PNG. O padrão antigo
	# (bagunçado e moletom) continua no save de partidas anteriores.
	escolhas["personagem"]["cabelo"] = "curto"
	escolhas["personagem"]["peca"] = "camiseta"
	escolhas["personagem"]["barba_estilo"] = "nenhuma"
	escolhas["personagem"]["cores_personalizadas"] = []
	_voltar.pressed.connect(_anterior)
	_proximo.pressed.connect(_seguinte)
	_mostrar(0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_anterior()
		get_viewport().set_input_as_handled()


func _mostrar(indice: int) -> void:
	_indice = indice
	if _etapa:
		_etapa.queue_free()
	_etapa = ETAPAS[indice][1].new()
	_etapa.escolhas = escolhas
	_conteudo.add_child(_etapa)
	_proximo.text = "Começar carreira ▶" if indice == ETAPAS.size() - 1 else "Próximo ▶"
	_montar_passos()
	var foco := _etapa.primeiro_foco()
	(foco if foco else _proximo).grab_focus()


## Faixa do topo: etapas feitas em verde, a atual em amarelo, as próximas em azul.
func _montar_passos() -> void:
	for filho in _passos.get_children():
		if filho.name != "Titulo":
			filho.queue_free()
	for i in ETAPAS.size():
		var chip := Label.new()
		var fundo := StyleBoxFlat.new()
		fundo.border_color = Paleta.TINTA
		fundo.set_border_width_all(2)
		fundo.content_margin_left = 10
		fundo.content_margin_right = 10
		if i < _indice:
			fundo.bg_color = Color("2b9a68")
			chip.text = "✓ " + ETAPAS[i][0]
		elif i == _indice:
			fundo.bg_color = Paleta.AMARELO
			chip.text = "%d %s" % [i + 1, ETAPAS[i][0]]
			chip.add_theme_color_override("font_color", Paleta.TINTA)
		else:
			fundo.bg_color = Color("2b3c80")
			chip.text = "%d %s" % [i + 1, ETAPAS[i][0]]
			chip.add_theme_color_override("font_color", Paleta.CINZA_CLARO)
		chip.add_theme_stylebox_override("normal", fundo)
		chip.add_theme_font_size_override("font_size", 19)
		_passos.add_child(chip)


func _anterior() -> void:
	if _indice == 0:
		Transicao.ir_para(CENA_MENU)
	else:
		_mostrar(_indice - 1)


func _seguinte() -> void:
	if _indice < ETAPAS.size() - 1:
		_mostrar(_indice + 1)
		return
	Game.comecar_partida(escolhas)
	Transicao.ir_para(CENA_MUDANCA)
