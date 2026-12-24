extends Node
## Preferências do jogador, salvas fora do save da partida.

## Avisa quando muda algo que afeta animações (para as cenas pararem ou voltarem a animar).
signal mudou

const CAMINHO := "user://config.cfg"
const BARRAMENTOS := ["Musica", "Efeitos"]

var reduzir_movimento := false
var caminhada_casa := true
var volume_musica := 0.8
var volume_efeitos := 0.8
var tela_cheia := false
var velocidade_tempo := "normal"


func _ready() -> void:
	_criar_barramentos()
	carregar()
	aplicar()


func carregar() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CAMINHO) != OK:
		return
	reduzir_movimento = cfg.get_value("acessibilidade", "reduzir_movimento", reduzir_movimento)
	caminhada_casa = cfg.get_value("acessibilidade", "caminhada_casa", caminhada_casa)
	volume_musica = cfg.get_value("audio", "musica", volume_musica)
	volume_efeitos = cfg.get_value("audio", "efeitos", volume_efeitos)
	tela_cheia = cfg.get_value("tela", "cheia", tela_cheia)
	velocidade_tempo = GameClock.velocidade_valida(str(cfg.get_value("tempo", "velocidade", velocidade_tempo)))


func salvar() -> void:
	# Scripts de teste (godot -s tests/...) rodam com um SceneTree próprio. Eles mexem em
	# "Reduzir movimento" e na velocidade para medir as telas; nada disso pode ir para o
	# config.cfg do jogador. Sem esta trava, um teste que trocava a velocidade gravava
	# reduzir_movimento = true e o jogo perdia a abertura e a animação de desligar.
	if _rodando_script_de_teste():
		return
	var cfg := ConfigFile.new()
	cfg.set_value("acessibilidade", "reduzir_movimento", reduzir_movimento)
	cfg.set_value("acessibilidade", "caminhada_casa", caminhada_casa)
	cfg.set_value("audio", "musica", volume_musica)
	cfg.set_value("audio", "efeitos", volume_efeitos)
	cfg.set_value("tela", "cheia", tela_cheia)
	cfg.set_value("tempo", "velocidade", velocidade_tempo)
	cfg.save(CAMINHO)


func _rodando_script_de_teste() -> bool:
	var laco := Engine.get_main_loop()
	return laco != null and laco.get_script() != null


func aplicar() -> void:
	_aplicar_volume("Musica", volume_musica)
	_aplicar_volume("Efeitos", volume_efeitos)
	if pode_tela_cheia():
		var modo := DisplayServer.WINDOW_MODE_FULLSCREEN if tela_cheia else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != modo:
			DisplayServer.window_set_mode(modo)


## No celular o jogo já ocupa a tela toda.
func pode_tela_cheia() -> bool:
	return not OS.has_feature("mobile") and not OS.has_feature("web")


func set_reduzir_movimento(valor: bool) -> void:
	reduzir_movimento = valor
	salvar()
	mudou.emit()


func set_caminhada_casa(valor: bool) -> void:
	caminhada_casa = valor
	salvar()
	mudou.emit()


func set_volume_musica(valor: float) -> void:
	volume_musica = clampf(valor, 0.0, 1.0)
	_aplicar_volume("Musica", volume_musica)
	salvar()


func set_volume_efeitos(valor: float) -> void:
	volume_efeitos = clampf(valor, 0.0, 1.0)
	_aplicar_volume("Efeitos", volume_efeitos)
	salvar()


func set_tela_cheia(valor: bool) -> void:
	tela_cheia = valor
	aplicar()
	salvar()


func set_velocidade_tempo(valor: String) -> void:
	velocidade_tempo = GameClock.velocidade_valida(valor)
	salvar()
	mudou.emit()


## Cria os barramentos de áudio se ainda não existirem. Música e efeitos têm volume separado.
func _criar_barramentos() -> void:
	for nome in BARRAMENTOS:
		if AudioServer.get_bus_index(nome) != -1:
			continue
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, nome)
		AudioServer.set_bus_send(i, "Master")


func _aplicar_volume(barramento: String, valor: float) -> void:
	var i := AudioServer.get_bus_index(barramento)
	if i == -1:
		return
	AudioServer.set_bus_mute(i, valor <= 0.0)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(valor, 0.0001)))
