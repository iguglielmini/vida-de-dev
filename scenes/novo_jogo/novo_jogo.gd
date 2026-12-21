extends Control
## Novo jogo em 5 etapas: Personagem, Pet, Origem, Região e Confirmar.
## As etapas gravam num dicionário só ("escolhas"); a partida é criada no fim.
## ValidacaoNovoJogo decide o bloqueio. PopupNotificacao só apresenta o erro.

const CENA_MENU := "res://scenes/menu/tela_inicial.tscn"
## Rollback: a cena antiga da mudança (arte `quitinete_vazia.png`) fica no projeto,
## fora do fluxo. A introdução agora acontece na própria quitinete jogável.
const CENA_MUDANCA := "res://scenes/mudanca/mudanca.tscn"
const CENA_CASA := "res://scenes/casa/casa.tscn"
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
@onready var _fundo: TextureRect = %FundoArte

var escolhas := {
	"personagem": Catalogo.personagem_padrao(),
	"pet": {"tipo": "cachorro", "raca": "caramelo", "nome": ""},
	"origem": "bootcamp",
	"regiao_grupo": "brasil",
	"regiao_lugar": "Paraíba",
}
var _indice := 0
var _etapa: EtapaNovoJogo
var _chips: Array[Button] = []
var _popup: PopupNotificacao


func _ready() -> void:
	TemaNovoJogoV2.aplicar(self)
	_fundo.texture = CatalogoNovoJogoV2.fundo()
	escolhas["personagem"]["cabelo"] = "curto"
	escolhas["personagem"]["peca"] = "camiseta"
	escolhas["personagem"]["barba_estilo"] = "nenhuma"
	escolhas["personagem"]["cores_personalizadas"] = []
	escolhas["personagem"]["nome"] = ""
	_voltar.pressed.connect(_anterior)
	_proximo.pressed.connect(_seguinte)
	var camada := CanvasLayer.new()
	camada.name = "CamadaPopup"
	camada.layer = 30
	add_child(camada)
	_popup = PopupNotificacao.new()
	_popup.name = "PopupNotificacao"
	camada.add_child(_popup)
	_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	TemaNovoJogoV2.aplicar(_popup)
	_popup.fechado.connect(_ao_fechar_popup)
	_mostrar(0)


func _unhandled_input(event: InputEvent) -> void:
	if _popup != null and _popup.aberto():
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
			_popup.fechar()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		_anterior()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") and _indice == ETAPAS.size() - 1:
		_seguinte()
		get_viewport().set_input_as_handled()


func _mostrar(indice: int) -> void:
	_indice = indice
	if _etapa:
		if _etapa.has_method("encerrar"):
			_etapa.encerrar()
		_etapa.queue_free()
	_etapa = ETAPAS[indice][1].new()
	_etapa.escolhas = escolhas
	_conteudo.add_child(_etapa)
	_proximo.text = "Começar carreira ▶" if indice == ETAPAS.size() - 1 else "Próximo ▶"
	_montar_passos()
	var foco := _etapa.primeiro_foco()
	(foco if foco else _proximo).grab_focus()


func _montar_passos() -> void:
	for filho in _passos.get_children():
		if filho.name != "Titulo":
			filho.queue_free()
	_chips.clear()
	for i in ETAPAS.size():
		var chip := Button.new()
		chip.toggle_mode = false
		if i < _indice and ValidacaoNovoJogo.pode_avancar(escolhas, i):
			chip.theme_type_variation = "EtapaFeita"
			chip.text = "✓ %d %s" % [i + 1, ETAPAS[i][0]]
		elif i == _indice:
			chip.theme_type_variation = "EtapaAtual"
			chip.text = "%d %s" % [i + 1, ETAPAS[i][0]]
		else:
			chip.theme_type_variation = "EtapaPendente"
			chip.text = "%d %s" % [i + 1, ETAPAS[i][0]]
		chip.custom_minimum_size = Vector2(118, 28)
		chip.pressed.connect(_ir_para_etapa.bind(i))
		_passos.add_child(chip)
		_chips.append(chip)


func _ir_para_etapa(indice: int) -> void:
	if _popup != null and _popup.aberto():
		return
	if indice == _indice:
		return
	if indice > _indice and not _validar_ate(_indice):
		return
	if indice > 0 and not ValidacaoNovoJogo.nome_dev_valido(str(escolhas["personagem"].get("nome", ""))):
		_mostrar(0)
		_apresentar_erros(ValidacaoNovoJogo.erros(escolhas), 0)
		return
	if indice > 1 and not ValidacaoNovoJogo.nome_pet_valido(escolhas.get("pet", {})):
		_mostrar(1)
		_apresentar_erros(ValidacaoNovoJogo.erros(escolhas), 1)
		return
	if indice > 2 and not ValidacaoNovoJogo.origem_valida(str(escolhas.get("origem", ""))):
		_mostrar(2)
		_apresentar_erros(ValidacaoNovoJogo.erros(escolhas), 2)
		return
	if indice > 3 and not ValidacaoNovoJogo.regiao_valida(str(escolhas.get("regiao_grupo", "")), str(escolhas.get("regiao_lugar", ""))):
		_mostrar(3)
		_apresentar_erros(ValidacaoNovoJogo.erros(escolhas), 3)
		return
	_mostrar(indice)


func _anterior() -> void:
	if _popup != null and _popup.aberto():
		_popup.fechar()
		return
	if _indice == 0:
		Transicao.ir_para(CENA_MENU)
	else:
		_mostrar(_indice - 1)


func _seguinte() -> void:
	if _popup != null and _popup.aberto():
		return
	if not _validar_ate(_indice):
		return
	if _indice < ETAPAS.size() - 1:
		_mostrar(_indice + 1)
		return
	if not ValidacaoNovoJogo.pode_comecar(escolhas):
		_ir_para_erro()
		return
	Game.comecar_partida(escolhas)
	Transicao.ir_para(CENA_CASA)


func _validar_ate(etapa: int) -> bool:
	var erros := ValidacaoNovoJogo.erros(escolhas)
	var bloqueia := false
	for erro in erros:
		if int(erro["etapa"]) <= etapa:
			bloqueia = true
	if not bloqueia:
		return true
	_apresentar_erros(erros, etapa)
	return false


func _ir_para_erro() -> void:
	var erros := ValidacaoNovoJogo.erros(escolhas)
	if erros.is_empty():
		return
	_mostrar(int(erros[0]["etapa"]))
	_apresentar_erros(erros, int(erros[0]["etapa"]))


func _apresentar_erros(erros: Array, etapa: int) -> void:
	_etapa.mostrar_erros(erros)
	var erro := ValidacaoNovoJogo.primeiro_erro_ate(escolhas, etapa)
	if erro.is_empty() and not erros.is_empty():
		erro = erros[0]
	if erro.is_empty():
		return
	_popup.mostrar_erro(erro, _etapa.campo_invalido())


func _ao_fechar_popup() -> void:
	var campo := _popup.campo_retorno()
	if campo == null and _etapa:
		campo = _etapa.campo_invalido()
	if campo:
		campo.grab_focus()
