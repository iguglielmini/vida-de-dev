extends "res://tests/caso_de_teste.gd"


func test_save_vai_e_volta_pelo_json() -> void:
	var s := GameState.new()
	s.dia = 12
	s.minuto = 600
	s.saldo = 98765
	s.dias_de_trabalho = [1, 2, 3, 4, 5, 6]
	var texto := JSON.stringify(s.to_dict())
	var volta := GameState.from_dict(JSON.parse_string(texto))
	igual(volta.dia, 12)
	igual(volta.minuto, 600)
	igual(volta.saldo, 98765)
	igual(volta.dias_de_trabalho, [1, 2, 3, 4, 5, 6] as Array[int])


func test_save_sem_campos_usa_padrao() -> void:
	var s := GameState.from_dict({"dia": 3})
	igual(s.dia, 3)
	igual(s.aluguel, 65000)


func test_partida_completa_vai_e_volta() -> void:
	var s := Simulation.nova_partida({
		"personagem": {"nome": "Ana", "sexo": "f", "cabelo": "longo"},
		"pet": {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"},
		"origem": "faculdade",
		"regiao_grupo": "europa",
		"regiao_lugar": "Portugal",
	})
	var volta := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(volta.personagem["cabelo"], "longo")
	igual(volta.pet["nome"], "Nemo")
	igual(volta.moeda, "€")
	igual(volta.dividas[0]["parcela"], s.dividas[0]["parcela"])
	igual(volta.stacks["back"], 2)


func test_save_v1_migra_para_v2() -> void:
	var v1 := {"schema_version": 1, "regiao": "PB", "dia": 5, "saldo": 120000.0}
	var s := GameState.from_dict(v1)
	igual(s.regiao_lugar, "Paraíba")
	igual(s.pet["raca"], "caramelo", "save antigo já tinha o Caramelo na arte")
	igual(s.saldo, 120000)
