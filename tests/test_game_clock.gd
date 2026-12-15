extends "res://tests/caso_de_teste.gd"


func test_dia_tem_cinco_minutos_reais() -> void:
	igual(roundi(GameClock.MINUTOS_POR_SEGUNDO * GameClock.SEGUNDOS_REAIS_POR_DIA), GameClock.FIM_DIA - GameClock.INICIO_DIA)


func test_formatar_hora() -> void:
	igual(GameClock.formatar_hora(7 * 60), "07:00")
	igual(GameClock.formatar_hora(23 * 60 + 5), "23:05")


func test_dia_da_semana_comeca_na_segunda() -> void:
	igual(GameClock.dia_da_semana(1), 1)
	igual(GameClock.dia_da_semana(7), 7)
	igual(GameClock.dia_da_semana(8), 1)
	igual(GameClock.nome_dia(6), "Sáb")


func test_dia_util_depende_da_empresa() -> void:
	var seg_a_sex: Array[int] = [1, 2, 3, 4, 5]
	var com_sabado: Array[int] = [1, 2, 3, 4, 5, 6]
	verdadeiro(GameClock.eh_dia_util(1, seg_a_sex), "segunda")
	verdadeiro(not GameClock.eh_dia_util(6, seg_a_sex), "sábado sem expediente")
	verdadeiro(GameClock.eh_dia_util(6, com_sabado), "empresa que trabalha sábado")


func test_datas_no_calendario_comercial() -> void:
	igual(GameClock.formatar_data(15), "Dia 15 · mês 1")
	igual(GameClock.formatar_data(30), "Dia 30 · mês 1")
	igual(GameClock.formatar_data(35), "Dia 5 · mês 2")
	igual(GameClock.formatar_data(40), "Dia 10 · mês 2")
	igual(GameClock.formatar_data(45), "Dia 15 · mês 2")
	igual(GameClock.formatar_data(60), "Dia 30 · mês 2")
