class_name GameClock
extends RefCounted
## Regras de tempo do jogo. Um dia de jogo (07:00 às 23:00) dura 5 minutos reais.

const SEGUNDOS_REAIS_POR_DIA := 300.0
const INICIO_DIA := 7 * 60
const FIM_DIA := 23 * 60
const MINUTOS_POR_SEGUNDO := float(FIM_DIA - INICIO_DIA) / SEGUNDOS_REAIS_POR_DIA

const NOMES_DIAS := ["Seg", "Ter", "Qua", "Qui", "Sex", "Sáb", "Dom"]


## 1 = segunda ... 7 = domingo. O dia 1 do jogo é uma segunda.
static func dia_da_semana(dia: int) -> int:
	return ((dia - 1) % 7) + 1


static func nome_dia(dia: int) -> String:
	return NOMES_DIAS[dia_da_semana(dia) - 1]


static func eh_dia_util(dia: int, dias_de_trabalho: Array[int]) -> bool:
	return dias_de_trabalho.has(dia_da_semana(dia))


@warning_ignore("integer_division")
static func formatar_hora(minuto: int) -> String:
	return "%02d:%02d" % [minuto / 60, minuto % 60]


## O contador absoluto continua no save; a interface mostra datas civis.
static func formatar_data(dia: int) -> String:
	return Calendario.formatar(dia)

static func formatar_data_curta(dia: int) -> String:
	return Calendario.formatar(dia, true)
