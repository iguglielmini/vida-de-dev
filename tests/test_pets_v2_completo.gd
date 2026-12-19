extends "res://tests/caso_de_teste.gd"
## Necessidades, save, espécie e consumo do pacote completo de pets.

const Motor := preload("res://core/pets_v2/comportamento_pet_v2.gd")


func test_necessidades_por_especie() -> void:
	var cao := Motor.new()
	verdadeiro(cao.configurar("caramelo"))
	igual(cao.necessidades.size(), 4)
	igual(cao.estado, "parado")
	var peixe := Motor.new()
	verdadeiro(peixe.configurar("peixe"))
	igual(peixe.necessidades.keys(), ["fome"])
	igual(peixe.estado, "nadar")
	igual(peixe.id_arte(), "peixinho")
	verdadeiro(not peixe.solicitar_carinho())
	verdadeiro(not peixe.solicitar_agua({"agua_disponivel": true}))
	var gato := Motor.new()
	gato.configurar("laranja")
	gato.atualizar(0.1, {})
	verdadeiro(not CatalogoPets.acao_permitida("gato", "latir"))
	verdadeiro(CatalogoPets.acao_permitida("cachorro", "dormir"))
	verdadeiro(not CatalogoPets.acao_permitida("peixe", "dormir"))


func test_relogio_cresce_deficit() -> void:
	var s := Simulation.nova_partida({"pet": {"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"}})
	var fome := float(s.pet["necessidades"]["fome"])
	Simulation.avancar_tempo(s, 60)
	verdadeiro(is_equal_approx(float(s.pet["necessidades"]["fome"]), fome + 6.0), "0,10 por minuto")
	var peixe := Simulation.nova_partida({"pet": {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"}})
	Simulation.avancar_tempo(peixe, 60)
	verdadeiro(is_equal_approx(float(peixe.pet["necessidades"]["fome"]), 20.0 + 3.3), "peixe 0,055")
	var motor := Motor.new()
	motor.configurar("caramelo")
	var antes: Dictionary = motor.necessidades.duplicate()
	motor.atualizar(2.0, {"pode_andar": true})
	igual(motor.necessidades, antes, "frame não cresce déficit")


func test_consumo_idempotente_e_falta() -> void:
	var m := Motor.new()
	m.configurar("caramelo", {"fome": 80, "sede": 90})
	m.atualizar(0.1, {})
	igual(m.estado, "latir", "sem estoque pede atenção")
	igual(float(m.necessidades["sede"]), 90.0)
	m = Motor.new()
	m.configurar("caramelo", {"fome": 80, "sede": 90})
	m.atualizar(0.1, {"comida_disponivel": true, "agua_disponivel": true})
	var token := m.token_consumo()
	verdadeiro(token > 0)
	verdadeiro(m.confirmar_consumo(token, true))
	igual(m.estado, "beber")
	igual(float(m.necessidades["sede"]), 35.0)
	verdadeiro(not m.confirmar_consumo(token, true), "token repetido")
	igual(float(m.necessidades["sede"]), 35.0)
	m = Motor.new()
	m.configurar("pug", {"fome": 85})
	verdadeiro(m.solicitar_comida({"comida_disponivel": true}))
	verdadeiro(m.confirmar_consumo(m.token_consumo(), false))
	igual(float(m.necessidades["fome"]), 85.0, "negado não alivia")


func test_sono_completo_e_interrupcao() -> void:
	var m := Motor.new()
	m.configurar("persa", {"cansaco": 92})
	m.atualizar(0.1, {})
	igual(m.estado, "dormir")
	m.avancar_tempo_jogo(10)
	igual(float(m.necessidades["cansaco"]), 92.0, "sono não acumula cansaço")
	for i in 80:
		m.atualizar(0.1, {})
	igual(m.estado, "parado")
	igual(float(m.necessidades["cansaco"]), 47.0)
	m = Motor.new()
	m.configurar("siames", {"cansaco": 90})
	m.atualizar(0.1, {})
	verdadeiro(m.solicitar_carinho())
	igual(float(m.necessidades["cansaco"]), 90.0, "interrupção sem alívio")
	igual(m.estado, "carinho")


func test_save_antigo_e_sem_pet() -> void:
	var s := GameState.from_dict({"schema_version": 13, "pet": {"tipo": "cachorro", "raca": "golden", "nome": "Sol"}})
	igual(s.pet["raca"], "golden")
	igual(s.pet["nome"], "Sol")
	igual(float(s.pet["necessidades"]["fome"]), 20.0)
	igual(GameState.SCHEMA_VERSION, 14)
	var vazio := GameState.from_dict({"schema_version": 13, "pet": {}})
	verdadeiro(vazio.pet.is_empty())
	var serial := Motor.new()
	serial.configurar("peixe", s.pet)
	var salvo: Dictionary = serial.serializar()
	verdadeiro(not salvo.has("estado"))
	verdadeiro(not salvo.has("token"))
	igual(CatalogoPets.chave_arte("peixe"), "peixinho")


func test_casa_sem_estoque() -> void:
	var ctx := NecessidadesPet.contexto_casa(false)
	verdadeiro(not bool(ctx["comida_disponivel"]))
	verdadeiro(not bool(ctx["agua_disponivel"]))
	verdadeiro(bool(ctx["pote_embutido"]))
	var reduz := NecessidadesPet.contexto_casa(true)
	verdadeiro(not bool(reduz["pode_andar"]))


func test_rota_nao_teleporta_e_respeita_limite() -> void:
	var rota := MotorRotaPetV2.new()
	verdadeiro(rota.iniciar(1, PackedVector2Array([Vector2(300, 260)]), 40.0))
	var meio := rota.avancar(Vector2(220, 260), 0.5, false)
	verdadeiro(meio.x > 220.0 and meio.x < 300.0, "passo contínuo")
	verdadeiro(rota.em_rota())
	var pausado := rota.avancar(meio, 0.5, true)
	igual(pausado, meio, "pausa não desloca")
	var atual := meio
	for i in 8:
		atual = rota.avancar(atual, 0.5, false)
	igual(atual, Vector2(300, 260))
	verdadeiro(not rota.em_rota())
	var r := Rect2(220, 254, 480, 36)
	var fora := Vector2(clampf(10.0, r.position.x, r.end.x), clampf(400.0, r.position.y, r.end.y))
	igual(fora, Vector2(220, 290), "limite da faixa")


func test_noite_avanca_pelo_relogio() -> void:
	var s := Simulation.nova_partida({"pet": {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"}})
	s.minuto = 22 * 60
	var fome := float(s.pet["necessidades"]["fome"])
	Simulation.dormir(s)
	verdadeiro(float(s.pet["necessidades"]["fome"]) > fome, "noite cresce fome")
	igual(s.pet["raca"], "peixe")


func test_pausa_bloqueia_decisao() -> void:
	var m := Motor.new()
	m.configurar("caramelo", {"atencao": 90})
	m.pausar(true)
	m.atualizar(1.0, {})
	igual(m.estado, "parado")
	m.pausar(false)
	m.atualizar(0.7, {})
	igual(m.estado, "latir")


func test_animacoes_anteriores_e_sono() -> void:
	for raca in CatalogoPets.ids_reais():
		var quadros := CatalogoPets.sprite_frames(raca)
		verdadeiro(quadros != null, raca)
		verdadeiro(quadros.has_animation("parado"), "parado " + raca)
		if raca == "peixe":
			verdadeiro(quadros.has_animation("nadar"))
			verdadeiro(not quadros.has_animation("dormir"))
		else:
			verdadeiro(quadros.has_animation("andar"), "andar " + raca)
			verdadeiro(quadros.has_animation("dormir"), "dormir " + raca)
			igual(quadros.get_frame_count("dormir"), 2)
			verdadeiro(quadros.get_animation_loop("dormir"))
