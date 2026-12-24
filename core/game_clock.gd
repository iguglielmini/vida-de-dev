class_name GameClock
extends RefCounted
## Regras de tempo do jogo. Um dia de jogo vai de 07:00 às 23:00.
## No ritmo normal, 1 hora do jogo dura 60 segundos reais.

const INICIO_DIA := 7 * 60
const FIM_DIA := 23 * 60
const MINUTOS_POR_DIA := FIM_DIA - INICIO_DIA
## 1 minuto de jogo por segundo real no ritmo normal.
const MINUTOS_POR_SEGUNDO := 1.0
const SEGUNDOS_REAIS_POR_HORA_NORMAL := 60.0
const SEGUNDOS_REAIS_POR_DIA := float(MINUTOS_POR_DIA) / MINUTOS_POR_SEGUNDO

const VELOCIDADE_NORMAL := "normal"
const VELOCIDADE_RAPIDO := "rapido"
const VELOCIDADE_MUITO_RAPIDO := "muito_rapido"
const VELOCIDADES: Array[String] = [VELOCIDADE_NORMAL, VELOCIDADE_RAPIDO, VELOCIDADE_MUITO_RAPIDO]

const NOMES_DIAS := ["Seg", "Ter", "Qua", "Qui", "Sex", "Sáb", "Dom"]


static func multiplicador(velocidade: String) -> float:
	match velocidade:
		VELOCIDADE_RAPIDO:
			return 1.5
		VELOCIDADE_MUITO_RAPIDO:
			return 3.0
		_:
			return 1.0


static func minutos_por_segundo(velocidade: String) -> float:
	return MINUTOS_POR_SEGUNDO * multiplicador(velocidade)


static func velocidade_valida(velocidade: String) -> String:
	return velocidade if VELOCIDADES.has(velocidade) else VELOCIDADE_NORMAL


static func segundos_reais_por_hora(velocidade: String) -> float:
	return SEGUNDOS_REAIS_POR_HORA_NORMAL / multiplicador(velocidade)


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


## Data compacta com o ano em dois dígitos, para a HUD: "Seg 01/01/24".
static func formatar_data_compacta(dia: int) -> String:
	var d := Calendario.data(dia)
	return "%s %02d/%02d/%02d" % [nome_dia(dia), int(d["dia"]), int(d["mes"]), int(d["ano"]) % 100]


static func eh_noite(minuto: int) -> bool:
	return minuto >= 19 * 60
