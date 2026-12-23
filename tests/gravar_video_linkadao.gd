extends SceneTree
## Vídeo de divulgação do Linkadão (vagas, pontos positivos e negativos), gravado do jogo real.
## Usa o Movie Maker do Godot: tempo fixo, nenhum quadro perdido.
##   godot --write-movie _arquivo_local/video_linkadao/bruto.avi --fixed-fps 30 \
##         --resolution 1688x780 -s tests/gravar_video_linkadao.gd
## Depois: bash tools/video/montar_video_linkadao.sh
## O save do jogador é guardado antes e devolvido no fim. Não muda regra de jogo.

var _save := PackedByteArray()
var _tinha_save := false


func _init() -> void:
	rodar.call_deferred()


func esperar(segundos: float) -> void:
	await create_timer(segundos).timeout


## Rolagem suave até `alvo` em `segundos` (devagar, para dar tempo de ler).
func rolar(rolagem: ScrollContainer, alvo: int, segundos: float) -> void:
	var limite := int(maxf(0.0, rolagem.get_v_scroll_bar().max_value - rolagem.size.y))
	var t := rolagem.create_tween()
	t.tween_property(rolagem, "scroll_vertical", clampi(alvo, 0, limite), segundos) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished


func fim_da_rolagem(rolagem: ScrollContainer) -> int:
	return int(maxf(0.0, rolagem.get_v_scroll_bar().max_value - rolagem.size.y))


func _partida() -> void:
	var game: Node = root.get_node("Game")
	var escolha := {
		"personagem": {
			"nome": "Italo", "sexo": "m", "corpo": "gordo", "altura": "alto",
			"cabelo": "curto", "barba": true, "barba_estilo": "longa", "oculos": true,
			"peca": "camiseta", "cores_personalizadas": [], "pele": "f2b48a",
			"cor_cabelo": "3b2418", "cor_roupa": "e0475a", "cor_calca": "34508a",
		},
		"origem": "bootcamp", "regiao_grupo": "brasil", "regiao_lugar": "Paraíba", "semente": 42,
		"pet": {"tipo": "cachorro", "raca": "pug", "nome": "Pug"},
	}
	game.state = Simulation.nova_partida(escolha)
	game.state.minuto = 10 * 60
	game.chegada_pendente = false
	game.rodando = false


## As duas vagas com mais pontos negativos rendem o melhor vídeo.
func _vagas_destaque() -> Array:
	var s = root.get_node("Game").state
	var lista: Array = []
	for v in s.vagas:
		var o: Dictionary = Linkadao.oportunidade(s, v)
		lista.append({"id": str(v["id"]), "peso": o.get("desvantagens", []).size() * 10 + o.get("vantagens", []).size()})
	lista.sort_custom(func(a, b): return a["peso"] > b["peso"])
	return lista.slice(0, 2).map(func(x): return x["id"])


func _mostrar_vaga(app: Control, id: String) -> void:
	app.abrir_detalhe(id)
	await esperar(2.6)
	var det: ScrollContainer = app.detalhe_rolagem()
	# Desce em dois tempos: primeiro os pontos positivos e negativos, depois os requisitos.
	await rolar(det, 70, 2.2)
	await esperar(3.4)
	await rolar(det, fim_da_rolagem(det), 2.6)
	await esperar(2.6)
	await rolar(det, 0, 1.2)
	await esperar(0.6)


func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("o vídeo precisa de janela")
		quit(1)
		return
	_tinha_save = FileAccess.file_exists("user://save.json")
	if _tinha_save:
		_save = FileAccess.get_file_as_bytes("user://save.json")
	root.get_node("Settings").reduzir_movimento = false
	root.get_node("Settings").caminhada_casa = true
	_partida()
	var game: Node = root.get_node("Game")
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	game.rodando = false
	await esperar(1.8)

	casa._abrir_celular()
	await esperar(1.6)
	var celular: Control = casa.get_node("Palco/Celular")
	celular.selecionar_app("vagas")
	await esperar(2.8)
	var app: Control = celular.app()

	# Feed: desce devagar por todas as vagas e volta.
	var lista: ScrollContainer = app.lista_rolagem()
	await rolar(lista, fim_da_rolagem(lista), 5.0)
	await esperar(1.4)
	await rolar(lista, 0, 1.6)
	await esperar(0.8)

	var destaque := _vagas_destaque()
	for id in destaque:
		await _mostrar_vaga(app, id)
		if id != destaque[-1]:
			app.fechar_detalhe()
			await esperar(1.2)

	# Fecho: candidatura de verdade pelo fluxo do jogo.
	app.pedir_candidatura(destaque[-1])
	await esperar(2.2)
	var conf: Node = celular.confirmacao()
	if conf:
		conf.find_child("Confirmar", true, false).pressed.emit()
	await esperar(3.0)
	if celular.popup():
		celular.popup().fechar()
	await esperar(0.6)
	app.fechar_detalhe()
	app.trocar_aba("candidaturas")
	await esperar(3.2)

	print("vídeo do Linkadão gravado")
	game.rodando = false
	_devolver()
	quit(0)


func _devolver() -> void:
	if _tinha_save:
		var f := FileAccess.open("user://save.json", FileAccess.WRITE)
		if f:
			f.store_buffer(_save)
	elif FileAccess.file_exists("user://save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.json"))
