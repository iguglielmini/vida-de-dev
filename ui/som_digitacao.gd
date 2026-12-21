class_name SomDigitacao
extends Node
## Cliques da digitação do terminal. Um player por voz, no barramento Efeitos.
## As fatias saem da gravação de teclado autorizada. Espaço usa o WAV mais grave.
## `visible_ratio` do Label define quantos caracteres já saíram.

const CAMINHOS_TECLA := [
	"res://assets/audio/digitacao/tecla_1.wav",
	"res://assets/audio/digitacao/tecla_2.wav",
	"res://assets/audio/digitacao/tecla_3.wav",
	"res://assets/audio/digitacao/tecla_4.wav",
]
const CAMINHO_ESPACO := "res://assets/audio/digitacao/espaco.wav"
const VOZES := 6
const BARRAMENTO := "Efeitos"

var _teclas: Array[AudioStream] = []
var _espaco: AudioStream
var _players: Array[AudioStreamPlayer] = []
var _proxima_voz := 0
var _proximo_clique := 0
var _rng := RandomNumberGenerator.new()
var _rotulos: Array[Label] = []
var _vistos: Array[int] = []
var _ativo := false
var _disparos := 0


func _ready() -> void:
	preparar()


func preparar() -> void:
	if pronto():
		return
	_rng.randomize()
	_carregar()
	_montar_players()


func _process(_delta: float) -> void:
	if not _ativo:
		return
	for i in _rotulos.size():
		var rotulo := _rotulos[i]
		if not is_instance_valid(rotulo):
			continue
		var agora := caracteres_visiveis(rotulo)
		if agora > _vistos[i]:
			digitar_trecho(rotulo.text, _vistos[i], agora)
			_vistos[i] = agora


## Liga o acompanhamento dos rótulos. Sem animação, o texto já nasce inteiro e não clica.
func acompanhar(rotulos: Array[Label]) -> void:
	_rotulos = rotulos
	_vistos.clear()
	for rotulo in _rotulos:
		_vistos.append(caracteres_visiveis(rotulo) if rotulo != null else 0)
	_ativo = true
	set_process(true)


func parar() -> void:
	_ativo = false
	set_process(false)
	for player in _players:
		if player.playing:
			player.stop()


func pronto() -> bool:
	return _teclas.size() == CAMINHOS_TECLA.size() and _espaco != null and _players.size() == VOZES


func tocando() -> bool:
	for player in _players:
		if player.playing:
			return true
	return false


func disparos() -> int:
	return _disparos


func digitar_trecho(texto: String, de: int, ate: int) -> void:
	var inicio := clampi(de, 0, texto.length())
	var fim := clampi(ate, 0, texto.length())
	for i in range(inicio, fim):
		tocar_caractere(texto.substr(i, 1))


func tocar_caractere(caractere: String) -> void:
	if caractere.is_empty() or caractere == "\n" or caractere == "\t":
		return
	if _players.is_empty():
		return
	var player := _players[_proxima_voz]
	_proxima_voz = (_proxima_voz + 1) % _players.size()
	if caractere == " ":
		player.stream = _espaco
		player.pitch_scale = 1.0
	else:
		player.stream = _teclas[_proximo_clique % _teclas.size()]
		_proximo_clique += 1
		player.pitch_scale = _rng.randf_range(0.94, 1.06)
	_aplicar_barramento(player)
	if player.is_inside_tree():
		player.play()
	_disparos += 1


static func caracteres_visiveis(rotulo: Label) -> int:
	if rotulo == null:
		return 0
	return int(round(rotulo.visible_ratio * float(rotulo.text.length())))


func _carregar() -> void:
	_teclas.clear()
	for caminho in CAMINHOS_TECLA:
		var stream := load(caminho) as AudioStream
		if stream != null:
			_teclas.append(stream)
	_espaco = load(CAMINHO_ESPACO) as AudioStream


func _montar_players() -> void:
	_players.clear()
	for i in VOZES:
		var player := AudioStreamPlayer.new()
		_aplicar_barramento(player)
		player.name = "Voz%d" % i
		add_child(player)
		_players.append(player)


func _aplicar_barramento(player: AudioStreamPlayer) -> void:
	if AudioServer.get_bus_index(BARRAMENTO) != -1:
		player.bus = BARRAMENTO
	else:
		player.bus = "Master"
