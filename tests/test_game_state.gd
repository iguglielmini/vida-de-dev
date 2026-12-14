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
