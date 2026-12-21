extends Node
## Música e efeitos. Volumes vêm de Settings. Nada disso entra no save.

const TITULO := "res://assets/audio/musica/titulo.wav"
const ESCRITORIO := "res://assets/audio/trabalho/escritorio.wav"
const CLIQUE := "res://assets/audio/ui/clique.wav"
const ERRO := "res://assets/audio/ui/erro.wav"
const VIBRACAO := "res://assets/audio/celular/vibracao.wav"
const BUG := "res://assets/audio/trabalho/bug.wav"
const VOZES := 4
const BARRAMENTO_MUSICA := "Musica"
const BARRAMENTO_EFEITOS := "Efeitos"

var _musica: AudioStreamPlayer
var _ambiente: AudioStreamPlayer
var _vozes: Array[AudioStreamPlayer] = []
var _proxima_voz := 0
var _faixa := ""
var _botoes: Dictionary = {}


func _ready() -> void:
	_musica = _criar_player(BARRAMENTO_MUSICA)
	_ambiente = _criar_player(BARRAMENTO_MUSICA)
	_ambiente.volume_db = -10.0
	for i in VOZES:
		_vozes.append(_criar_player(BARRAMENTO_EFEITOS))
	get_tree().node_added.connect(_ao_entrar_no)
	call_deferred("_ligar_jogo")
	call_deferred("_varrer_botoes", get_tree().root)


func tocar_titulo() -> void:
	_ambiente.stop()
	_tocar_loop(_musica, TITULO, "titulo")


func parar_musica() -> void:
	_musica.stop()
	if _faixa == "titulo":
		_faixa = ""


func tocar_escritorio() -> void:
	_musica.stop()
	_tocar_loop(_ambiente, ESCRITORIO, "escritorio")


func parar_escritorio() -> void:
	_ambiente.stop()
	if _faixa == "escritorio":
		_faixa = ""


func clique() -> void:
	_tocar(CLIQUE)


func erro() -> void:
	_tocar(ERRO)


func vibrar() -> void:
	_tocar(VIBRACAO)


func bug() -> void:
	_tocar(BUG)


func faixa_atual() -> String:
	return _faixa


func _ligar_jogo() -> void:
	var jogo := get_node_or_null("/root/Game")
	if jogo == null:
		return
	if not jogo.evento.is_connected(_ao_evento):
		jogo.evento.connect(_ao_evento)


func _ao_evento(nome: String) -> void:
	if nome == "mensagem_nova" or nome == "vagas_novas":
		vibrar()


func _ao_entrar_no(no: Node) -> void:
	if no is Button:
		_ligar_botao(no as Button)


func _varrer_botoes(no: Node) -> void:
	if no is Button:
		_ligar_botao(no as Button)
	for filho in no.get_children():
		_varrer_botoes(filho)


func _ligar_botao(botao: Button) -> void:
	var id := botao.get_instance_id()
	if _botoes.has(id):
		return
	_botoes[id] = true
	botao.pressed.connect(clique)
	botao.tree_exiting.connect(_esquecer_botao.bind(id), CONNECT_ONE_SHOT)


func _esquecer_botao(id: int) -> void:
	_botoes.erase(id)


func _tocar_loop(player: AudioStreamPlayer, caminho: String, faixa: String) -> void:
	if _faixa == faixa and player.playing:
		return
	var stream := _stream_em_loop(caminho)
	if stream == null:
		return
	player.stream = stream
	_aplicar_barramento(player, BARRAMENTO_MUSICA)
	if player.is_inside_tree():
		player.play()
	_faixa = faixa


func _tocar(caminho: String) -> void:
	if _vozes.is_empty():
		return
	var stream := load(caminho) as AudioStream
	if stream == null:
		return
	var player := _vozes[_proxima_voz]
	_proxima_voz = (_proxima_voz + 1) % _vozes.size()
	player.stream = stream
	_aplicar_barramento(player, BARRAMENTO_EFEITOS)
	if player.is_inside_tree():
		player.play()


func _stream_em_loop(caminho: String) -> AudioStream:
	var stream := load(caminho) as AudioStream
	if stream is AudioStreamWAV:
		var wav := (stream as AudioStreamWAV).duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		var bytes_por_quadro := 2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1
		if wav.stereo:
			bytes_por_quadro *= 2
		wav.loop_end = wav.data.size() >> 2 if bytes_por_quadro == 4 else wav.data.size() >> 1
		return wav
	return stream


func _criar_player(barramento: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	_aplicar_barramento(player, barramento)
	add_child(player)
	return player


func _aplicar_barramento(player: AudioStreamPlayer, barramento: String) -> void:
	if AudioServer.get_bus_index(barramento) != -1:
		player.bus = barramento
	else:
		player.bus = "Master"
