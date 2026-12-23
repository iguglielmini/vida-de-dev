extends SceneTree
## Capturas reais do Celular V4 na quitinete jogável (janela obrigatória).
## godot -s tests/capturar_celular_v4.gd
## Saída: _arquivo_local/relatorios_validacao/celular_v4/
##   casa_com_pet.png, casa_sem_pet.png e quadros/quadro_NNNN.png do fluxo
##   abrir → Linkadão → vaga → candidatura → Candidaturas → Banco → fechar.
## GIF: python3 tools/montar_gif_celular_v4.py
## O save do jogador é guardado antes e devolvido no fim.

const PASTA := "res://_arquivo_local/relatorios_validacao/celular_v4/"
const INTERVALO := 2

var _save := PackedByteArray()
var _tinha_save := false
var _quadro := 0
var _contagem := 0
var _etapa := "inicio"


func _init() -> void:
	rodar.call_deferred()


func acomodar(n := 2) -> void:
	for i in n:
		await process_frame


func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path(PASTA)
	DirAccess.make_dir_recursive_absolute(dir)
	root.get_texture().get_image().save_png(dir.path_join(nome))


## Grava quadros durante `segundos`, para o GIF do fluxo.
func _gravar(segundos: float) -> void:
	var dir := ProjectSettings.globalize_path(PASTA + "quadros")
	DirAccess.make_dir_recursive_absolute(dir)
	var fim := Time.get_ticks_msec() + int(segundos * 1000.0)
	while Time.get_ticks_msec() < fim:
		if _contagem % INTERVALO == 0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(dir.path_join("quadro_%04d.png" % _quadro))
			_quadro += 1
		else:
			await process_frame
		_contagem += 1


func _marcar(etapa: String) -> void:
	_etapa = etapa
	print("captura: ", etapa)


func _partida(pet: Dictionary) -> void:
	var game: Node = root.get_node("Game")
	var escolha := {
		"personagem": {
			"nome": "Italo", "sexo": "m", "corpo": "gordo", "altura": "alto",
			"cabelo": "curto", "barba": true, "barba_estilo": "longa", "oculos": true,
			"peca": "camiseta", "cores_personalizadas": [], "pele": "f2b48a",
			"cor_cabelo": "3b2418", "cor_roupa": "e0475a", "cor_calca": "34508a",
		},
		"origem": "bootcamp", "regiao_grupo": "brasil", "regiao_lugar": "Paraíba", "semente": 42,
	}
	if not pet.is_empty():
		escolha["pet"] = pet
	game.state = Simulation.nova_partida(escolha)
	game.state.minuto = 10 * 60
	game.chegada_pendente = false
	game.rodando = false


func _casa() -> Control:
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	return casa


func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("captura precisa de janela")
		quit(1)
		return
	create_timer(240, true).timeout.connect(func():
		printerr("captura do celular V4 estourou o tempo na etapa: %s (quadros: %d)" % [_etapa, _quadro])
		_devolver()
		quit(1))
	_tinha_save = FileAccess.file_exists("user://save.json")
	if _tinha_save:
		_save = FileAccess.get_file_as_bytes("user://save.json")
	DisplayServer.window_set_size(Vector2i(844, 390))
	root.size = Vector2i(844, 390)
	root.get_node("Settings").reduzir_movimento = false
	root.get_node("Settings").caminhada_casa = true
	var game: Node = root.get_node("Game")

	# Sem pet: só a foto do celular aberto.
	_partida({})
	var casa_sem := _casa()
	await acomodar(20)
	casa_sem._abrir_celular()
	await acomodar(20)
	await _foto("casa_sem_pet.png")
	game.rodando = false
	casa_sem.queue_free()
	await acomodar(6)

	# Com pet: fluxo completo gravado.
	_partida({"tipo": "cachorro", "raca": "pug", "nome": "Pug"})
	var casa := _casa()
	await acomodar(20)
	game.rodando = false
	await _gravar(0.6)
	_marcar("abrir celular")
	casa._abrir_celular()
	await _gravar(1.0)
	var celular: Control = casa.get_node("Palco/Celular")
	await _foto("casa_com_pet.png")
	_marcar("abrir Linkadão")
	celular.selecionar_app("vagas")
	await _gravar(1.4)
	var app: Control = celular.app()
	app.lista_rolagem().scroll_vertical = 140
	await _gravar(0.9)
	app.lista_rolagem().scroll_vertical = 0
	var vaga_id: String = str(game.state.vagas[0]["id"])
	_marcar("detalhe da vaga")
	app.abrir_detalhe(vaga_id)
	await _gravar(1.4)
	_marcar("confirmação")
	app.pedir_candidatura(vaga_id)
	await _gravar(1.2)
	_marcar("confirmar")
	celular.confirmacao().find_child("Confirmar", true, false).pressed.emit()
	await _gravar(1.4)
	if celular.popup():
		celular.popup().fechar()
	await _gravar(0.5)
	_marcar("voltar às vagas")
	app.fechar_detalhe()
	await _gravar(0.6)
	_marcar("aba Candidaturas")
	app.trocar_aba("candidaturas")
	await _gravar(1.4)
	_marcar("detalhe da candidatura")
	app.abrir_candidatura(str(game.state.candidaturas[-1]["id"]))
	await _gravar(1.2)
	_marcar("Banco")
	celular.selecionar_app("banco")
	await _gravar(1.4)
	_marcar("fechar painel")
	celular.fechar_painel()
	await _gravar(0.8)
	_marcar("fechar celular")
	celular.fechar()
	await _gravar(1.0)
	print("captura celular V4: ", _quadro, " quadros")
	game.rodando = false
	_devolver()
	quit(0)


func _devolver() -> void:
	if _tinha_save:
		var f := FileAccess.open("user://save.json", FileAccess.WRITE)
		f.store_buffer(_save)
		f.close()
	elif FileAccess.file_exists("user://save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.json"))
