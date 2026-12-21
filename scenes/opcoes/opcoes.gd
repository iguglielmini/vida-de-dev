extends Control
## Tela de opções. É uma camada por cima da cena atual: serve no menu e na pausa.
## Emite "fechada" e se remove ao voltar.

signal fechada

const DICAS := {
	"ReduzirMovimento": "Para as animações e a rolagem do fundo no jogo todo.",
	"CaminhadaCasa": "Liga a circulação candidata do personagem na quitinete.",
	"Musica": "Volume da trilha.",
	"Efeitos": "Volume dos sons de clique, moedas e notificações.",
	"TelaCheia": "Ocupa o monitor inteiro. No celular o jogo já é tela cheia.",
	"ApagarSave": "Apaga a partida salva neste aparelho. Não dá para desfazer.",
	"Voltar": "",
}

@onready var _reduzir: CheckButton = %ReduzirMovimento
@onready var _caminhada: CheckButton = %CaminhadaCasa
@onready var _musica: HSlider = %Musica
@onready var _musica_valor: Label = %MusicaValor
@onready var _efeitos: HSlider = %Efeitos
@onready var _efeitos_valor: Label = %EfeitosValor
@onready var _tela_cheia: CheckButton = %TelaCheia
@onready var _apagar: Button = %ApagarSave
@onready var _voltar: Button = %Voltar
@onready var _dica: Label = %Dica

var _confirmando_apagar := false


func _ready() -> void:
	_reduzir.button_pressed = Settings.reduzir_movimento
	_caminhada.button_pressed = Settings.caminhada_casa
	_musica.value = Settings.volume_musica * 100.0
	_efeitos.value = Settings.volume_efeitos * 100.0
	_tela_cheia.button_pressed = Settings.tela_cheia
	_apagar.disabled = not SaveSystem.tem_save()
	for no in [%RotuloTelaCheia, _tela_cheia]:
		no.visible = Settings.pode_tela_cheia()
	_atualizar_porcentagens()

	_reduzir.toggled.connect(Settings.set_reduzir_movimento)
	_caminhada.toggled.connect(Settings.set_caminhada_casa)
	_musica.value_changed.connect(func(v: float) -> void:
		Settings.set_volume_musica(v / 100.0)
		_atualizar_porcentagens())
	_efeitos.value_changed.connect(func(v: float) -> void:
		Settings.set_volume_efeitos(v / 100.0)
		_atualizar_porcentagens())
	_tela_cheia.toggled.connect(Settings.set_tela_cheia)
	_apagar.pressed.connect(_on_apagar)
	_voltar.pressed.connect(fechar)

	for no: Control in [_reduzir, _caminhada, _musica, _efeitos, _tela_cheia, _apagar, _voltar]:
		no.focus_entered.connect(_mostrar_dica.bind(no.name))
		no.mouse_entered.connect(_mostrar_dica.bind(no.name))
	_reduzir.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		fechar()
		get_viewport().set_input_as_handled()


func fechar() -> void:
	fechada.emit()
	queue_free()


func _mostrar_dica(nome: String) -> void:
	_dica.text = DICAS.get(nome, "")


func _atualizar_porcentagens() -> void:
	_musica_valor.text = "%d%%" % roundi(_musica.value)
	_efeitos_valor.text = "%d%%" % roundi(_efeitos.value)


func _on_apagar() -> void:
	if not _confirmando_apagar:
		_confirmando_apagar = true
		_apagar.text = "Tem certeza?"
		_dica.text = "Toque de novo para apagar o save."
		await get_tree().create_timer(3.0).timeout
		if is_instance_valid(_apagar) and _confirmando_apagar:
			_confirmando_apagar = false
			_apagar.text = "Apagar save"
		return
	_confirmando_apagar = false
	SaveSystem.apagar()
	_apagar.text = "Save apagado"
	_apagar.disabled = true
	_voltar.grab_focus()
