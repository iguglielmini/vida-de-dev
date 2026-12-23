extends SceneTree
## GIF real do lote Evolução V1: introdução → distribuição inicial → carreira → app Evolução.
## Movie Maker (tempo fixo, sem quadro perdido):
##   godot --write-movie _arquivo_local/relatorios_validacao/evolucao_v1/fluxo.avi --fixed-fps 30 \
##         --resolution 844x390 -s tests/gravar_evolucao_v1.gd
## GIF (precisa de ffmpeg): bash tools/video/montar_gif_evolucao_v1.sh
## Cliques pelo caminho real dos botões. O save do jogador é guardado e devolvido.
## O XP do fim é de fixture (nenhuma atividade concede XP ainda).

var _save := PackedByteArray()
var _tinha_save := false


func _init() -> void:
	rodar.call_deferred()


func esperar(segundos: float) -> void:
	await create_timer(segundos).timeout


func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("a gravação precisa de janela")
		quit(1)
		return
	_tinha_save = FileAccess.file_exists("user://save.json")
	if _tinha_save:
		_save = FileAccess.get_file_as_bytes("user://save.json")
	var game: Node = root.get_node("Game")
	root.get_node("Settings").reduzir_movimento = false
	root.get_node("Settings").caminhada_casa = true
	game.state = Simulation.nova_partida({
		"personagem": CatalogoCaminhadaV3B.aparencia_piloto(),
		"pet": {"tipo": "cachorro", "raca": "pug", "nome": "Pug"},
		"origem": "faculdade", "regiao_grupo": "brasil", "regiao_lugar": "Paraíba", "semente": 42,
	})
	game.chegada_pendente = true
	game.rodando = false
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	await esperar(4.0)
	if casa.em_introducao():
		casa.introducao().pular()
	await esperar(1.6)

	var gate = casa.gate()
	if gate == null:
		printerr("distribuição não apareceu")
		_devolver()
		quit(1)
		return
	var ordem := ["back", "back", "back", "front", "front", "ia", "qa", "carisma", "humor", "energia"]
	for i in ordem.size():
		gate.linha(ordem[i]).botao().pressed.emit()
		await esperar(0.9 if i < 2 else 0.45)
		gate.confirmacao().find_child("Confirmar", true, false).pressed.emit()
		await esperar(0.5 if i < 2 else 0.3)
	await esperar(1.2)
	gate.botao_comecar().pressed.emit()
	await esperar(2.0)

	casa._abrir_celular()
	await esperar(1.2)
	var celular: Control = casa.get_node("Palco/Celular")
	celular.home().mostrar_pagina(1)
	await esperar(1.0)
	celular.selecionar_app("evolucao")
	await esperar(2.2)
	var app = celular.app()
	game.conceder_xp(1200, "fixture-gif-evolucao")
	await esperar(2.2)
	app.trocar_pool("tecnicos")
	await esperar(0.8)
	app.linha("back").botao().pressed.emit()
	await esperar(1.2)
	celular.confirmacao().find_child("Confirmar", true, false).pressed.emit()
	await esperar(1.2)
	app.trocar_pool("livres")
	await esperar(1.0)
	app.linha("carisma").botao().pressed.emit()
	await esperar(1.0)
	celular.confirmacao().find_child("Confirmar", true, false).pressed.emit()
	await esperar(2.0)
	print("gravação Evolução V1 concluída")
	game.rodando = false
	_devolver()
	quit(0)


func _devolver() -> void:
	if _tinha_save:
		var f := FileAccess.open("user://save.json", FileAccess.WRITE)
		if f:
			f.store_buffer(_save)
			f.close()
	elif FileAccess.file_exists("user://save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.json"))
