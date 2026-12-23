extends SceneTree
## A animação do pet na casa segue o deslocamento real.
## Corrige: cachorro andando deitado e cachorro deslizando em pé sem a passada.
## godot --headless -s tests/verificar_animacao_pet_casa.gd

var falhas := 0


func _init() -> void:
	rodar.call_deferred()


func verificar(ok: bool, mensagem: String) -> void:
	if not ok:
		falhas += 1
		printerr("FALHA: " + mensagem)


func acomodar(n := 6) -> void:
	for i in n:
		await process_frame


func _casa() -> Control:
	var game: Node = root.get_node("Game")
	game.rodando = false
	game.chegada_pendente = false
	game.state = Simulation.nova_partida({
		"semente": 11,
		"pet": {"tipo": "cachorro", "raca": "pug", "nome": "Pug"},
		"origem": "bootcamp",
		"regiao_grupo": "brasil",
		"regiao_lugar": "Paraíba",
	})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	return casa


func _parar_no_descanso(m: Control) -> void:
	m._motor.cancelar_transitorios()
	m._rota.cancelar()
	m._aplicar_estado()


## Começa um trajeto da cena (como seguir o dono ou a chegada), sem depender de achar
## caminho livre no piso: o que se verifica aqui é a animação, não a navegação.
func _rota_da_cena(m: Control) -> void:
	var pe: Vector2 = m._pe_do_pet()
	m._rota.iniciar(77, PackedVector2Array([pe + Vector2(-30, 0), pe + Vector2(-60, 0)]), 40.0)
	m._rota_do_motor = false
	m._rota_pet_nav = false
	m._andando = true
	m._aplicar_estado()


func rodar() -> void:
	create_timer(40).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	memoria.reload()
	root.get_node("SaveSystem").set_script(memoria)
	root.get_node("Settings").reduzir_movimento = false
	var casa := _casa()
	await acomodar(10)
	var m: Control = casa.get_node("%Moradores")
	verificar(m._motor != null and m._pet != null, "pug com motor na casa")
	m.motor_ativo = false # o teste controla o motor
	_parar_no_descanso(m)

	# 1. Rota pedida pela cena (seguir o dono, chegada) com o motor parado: anda de verdade.
	_rota_da_cena(m)
	verificar(m._rota.em_rota(), "rota da cena começa")
	verificar(m.acao_visual() == "andar", "em rota mostra a passada, não o parado")
	verificar(m._pet.acao_atual() == "andar" or m._pet.usa_fallback(), "compositor toca andar")

	# 2. Motor começa uma ação no meio da rota: o pet para em vez de deslizar fazendo a ação.
	verificar(m._motor.solicitar_carinho(), "carinho no meio da rota")
	verificar(not m._rota.em_rota(), "rota cancelada ao começar a ação")
	verificar(m.acao_visual() == "carinho", "faz a ação parado")
	_parar_no_descanso(m)

	# 3. Rota do motor com tempo esgotado: para, não segue em pé deslizando.
	m._motor._passeio = 0.0
	m._motor.necessidades["atencao"] = 0.0
	m._motor.necessidades["cansaco"] = 0.0
	m._motor._decisao = 0.0
	m._motor._repetir = 0.0
	m._motor.atualizar(0.1, m._contexto())
	if m._motor.estado == "andar":
		verificar(m._rota.em_rota(), "passeio do motor anda")
		verificar(m.acao_visual() == "andar", "passeio com passada")
		m._motor.rota_falhou(m._motor.token_rota())
		verificar(not m._rota.em_rota(), "desistência do motor para a rota")
		verificar(m.acao_visual() == "parado", "parado depois de desistir")
	_parar_no_descanso(m)

	# 4. Motor em "andar" esperando rota que não começou: não toca a passada no lugar.
	m._motor._pedir_rota("passeio")
	m._rota.cancelar()
	verificar(m.acao_visual() == "parado", "sem rota não anda no lugar")
	_parar_no_descanso(m)

	# 5. Dormindo não levanta para seguir o dono.
	m._motor.necessidades["cansaco"] = 95.0
	m._motor.solicitar_dormir({"pode_dormir": true, "rota_sono": false})
	verificar(m._motor.estado == "dormir", "pug dorme")
	m._pe_dev_logico = m._pe_do_pet() + Vector2(200, 0)
	m._sorteio.seed = 1
	for i in 300:
		m._seguir_pet()
	verificar(not m._rota.em_rota(), "dormindo não segue o dono")
	verificar(m.acao_visual() == "dormir", "dorme no lugar")
	_parar_no_descanso(m)

	# 6. Reduzir movimento: em rota fica no descanso, sem passada.
	root.get_node("Settings").reduzir_movimento = true
	_rota_da_cena(m)
	verificar(m.acao_visual() == "parado", "reduzir movimento não anima a passada")
	root.get_node("Settings").reduzir_movimento = false

	casa.queue_free()
	await acomodar()
	print("Animação do pet na casa: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
