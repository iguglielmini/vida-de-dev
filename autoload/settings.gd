extends Node
## Preferências do jogador, salvas fora do save da partida.

signal mudou

const CAMINHO := "user://config.cfg"

var reduzir_movimento := false
var volume_musica := 0.8
var volume_efeitos := 0.8


func _ready() -> void:
	carregar()


func carregar() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CAMINHO) != OK:
		return
	reduzir_movimento = cfg.get_value("acessibilidade", "reduzir_movimento", reduzir_movimento)
	volume_musica = cfg.get_value("audio", "musica", volume_musica)
	volume_efeitos = cfg.get_value("audio", "efeitos", volume_efeitos)


func salvar() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("acessibilidade", "reduzir_movimento", reduzir_movimento)
	cfg.set_value("audio", "musica", volume_musica)
	cfg.set_value("audio", "efeitos", volume_efeitos)
	cfg.save(CAMINHO)


func set_reduzir_movimento(valor: bool) -> void:
	reduzir_movimento = valor
	salvar()
	mudou.emit()
