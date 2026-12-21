extends "res://tests/caso_de_teste.gd"
## Áudio integrado: arquivos autorizados, autoload Som e recusa do clique NC.

const CAMINHOS := [
	"res://assets/audio/musica/titulo.wav",
	"res://assets/audio/trabalho/escritorio.wav",
	"res://assets/audio/ui/clique.wav",
	"res://assets/audio/ui/erro.wav",
	"res://assets/audio/celular/vibracao.wav",
	"res://assets/audio/trabalho/bug.wav",
]


func test_wavs_autorizados_existem() -> void:
	for caminho in CAMINHOS:
		verdadeiro(FileAccess.file_exists(caminho), caminho)
		verdadeiro(load(caminho) is AudioStream, "stream " + caminho)


func test_clique_mellau_nao_entra_no_jogo() -> void:
	verdadeiro(not FileAccess.file_exists("res://assets/audio/ui/button-click-1.wav"), "arquivo NC")
	var projeto := FileAccess.get_file_as_string("res://project.godot")
	verdadeiro(not projeto.contains("mellau"), "autoload sem mellau")
	var som := FileAccess.get_file_as_string("res://autoload/som.gd")
	verdadeiro(not som.contains("mellau"), "som sem mellau")
	verdadeiro(som.contains("ui/clique.wav"), "clique sai do teclado")


func test_autoload_som_no_projeto() -> void:
	var projeto := FileAccess.get_file_as_string("res://project.godot")
	verdadeiro(projeto.contains("Som=\"*res://autoload/som.gd\""), "autoload Som")
	verdadeiro(projeto.contains("Game=\"*res://autoload/game.gd\""), "Game antes de Som")


func test_cenas_ligam_musica_e_efeitos() -> void:
	var abertura := FileAccess.get_file_as_string("res://scenes/abertura/abertura.gd")
	var menu := FileAccess.get_file_as_string("res://scenes/menu/tela_inicial.gd")
	var mudanca := FileAccess.get_file_as_string("res://scenes/mudanca/mudanca.gd")
	var trabalho := FileAccess.get_file_as_string("res://scenes/trabalho/trabalho.gd")
	var popup := FileAccess.get_file_as_string("res://ui/popup_notificacao.gd")
	var desligar := FileAccess.get_file_as_string("res://ui/efeito_desligar.gd")
	verdadeiro(abertura.contains("Som.tocar_titulo"), "abertura")
	verdadeiro(menu.contains("Som.tocar_titulo"), "menu")
	verdadeiro(menu.contains("Som.parar_musica"), "menu para a trilha")
	verdadeiro(mudanca.contains("Som.vibrar"), "mudança")
	verdadeiro(trabalho.contains("Som.tocar_escritorio"), "expediente")
	verdadeiro(trabalho.contains("Som.bug"), "bug")
	verdadeiro(popup.contains("som.erro"), "popup")
	verdadeiro(desligar.contains("parar_musica"), "desligar")
