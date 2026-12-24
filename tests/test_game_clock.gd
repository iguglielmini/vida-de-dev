extends "res://tests/caso_de_teste.gd"


func test_dia_normal_dura_dezesseis_minutos_reais() -> void:
	igual(roundi(GameClock.MINUTOS_POR_SEGUNDO * GameClock.SEGUNDOS_REAIS_POR_DIA), GameClock.FIM_DIA - GameClock.INICIO_DIA)
	igual(GameClock.SEGUNDOS_REAIS_POR_DIA, 960.0)
	igual(GameClock.segundos_reais_por_hora(GameClock.VELOCIDADE_NORMAL), 60.0)
	igual(GameClock.segundos_reais_por_hora(GameClock.VELOCIDADE_RAPIDO), 40.0)
	igual(GameClock.segundos_reais_por_hora(GameClock.VELOCIDADE_MUITO_RAPIDO), 20.0)


func test_velocidade_invalida_cai_no_normal() -> void:
	igual(GameClock.velocidade_valida(""), GameClock.VELOCIDADE_NORMAL)
	igual(GameClock.velocidade_valida("turbo"), GameClock.VELOCIDADE_NORMAL)
	igual(GameClock.minutos_por_segundo(GameClock.VELOCIDADE_RAPIDO), 1.5)
	igual(GameClock.minutos_por_segundo(GameClock.VELOCIDADE_MUITO_RAPIDO), 3.0)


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


func test_datas_no_calendario_civil() -> void:
	igual(GameClock.formatar_data(15), "15 Janeiro 2024")
	igual(GameClock.formatar_data(30), "30 Janeiro 2024")
	igual(GameClock.formatar_data(35), "04 Fevereiro 2024")
	igual(GameClock.formatar_data(40), "09 Fevereiro 2024")
	igual(GameClock.formatar_data(45), "14 Fevereiro 2024")
	igual(GameClock.formatar_data(60), "29 Fevereiro 2024")
