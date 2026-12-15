class_name Calendario
extends RefCounted
## Calendário civil do jogo: 01/01/2024 é segunda-feira, preservando a semana do save.
const ANO_INICIAL := 2024
const MESES := ["Janeiro", "Fevereiro", "Março", "Abril", "Maio", "Junho", "Julho", "Agosto", "Setembro", "Outubro", "Novembro", "Dezembro"]
const ABREVIADOS := ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"]

static func bissexto(ano: int) -> bool:
	return ano % 4 == 0 and (ano % 100 != 0 or ano % 400 == 0)

static func dias_no_mes(ano: int, mes: int) -> int:
	if mes == 2:
		return 29 if bissexto(ano) else 28
	return 30 if mes in [4, 6, 9, 11] else 31

static func data(dia: int) -> Dictionary:
	var restante := maxi(1, dia)
	var ano := ANO_INICIAL
	while restante > (366 if bissexto(ano) else 365):
		restante -= 366 if bissexto(ano) else 365
		ano += 1
	var mes := 1
	while restante > dias_no_mes(ano, mes):
		restante -= dias_no_mes(ano, mes)
		mes += 1
	return {"ano": ano, "mes": mes, "dia": restante}

static func absoluto(ano: int, mes: int, dia: int) -> int:
	var total := dia
	for a in range(ANO_INICIAL, ano):
		total += 366 if bissexto(a) else 365
	for m in range(1, mes):
		total += dias_no_mes(ano, m)
	return total

static func indice_mes(dia: int) -> int:
	var d := data(dia)
	return (int(d["ano"]) - ANO_INICIAL) * 12 + int(d["mes"]) - 1

static func inicio_mes(indice: int) -> int:
	return absoluto(ANO_INICIAL + int(indice / 12.0), posmod(indice, 12) + 1, 1)

static func fim_mes(indice: int) -> int:
	return inicio_mes(indice + 1) - 1

static func dia_no_mes(indice: int, dia: int) -> int:
	return mini(inicio_mes(indice) + dia - 1, fim_mes(indice))

static func formatar(dia: int, curto: bool = false) -> String:
	var d := data(dia)
	return "%02d %s %d" % [d["dia"], ABREVIADOS[int(d["mes"]) - 1] if curto else MESES[int(d["mes"]) - 1], d["ano"]]

static func mes_ano(indice: int) -> String:
	return "%s %d" % [MESES[posmod(indice, 12)], ANO_INICIAL + int(indice / 12.0)]

static func do_comercial(dia: int) -> int:
	if dia <= 0:
		return dia
	return dia_no_mes(int((dia - 1) / 30.0), posmod(dia - 1, 30) + 1)
