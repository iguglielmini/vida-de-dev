class_name Feriados
extends RefCounted
## Datas nacionais recorrentes; escopo e fontes em docs/calendario.md.
## Não inclui feriados locais, decretos pontuais ou pontos facultativos.
const FIXOS := {
	"Brasil": [[1,1,"Ano Novo"],[4,21,"Tiradentes"],[5,1,"Dia do Trabalho"],[9,7,"Independência"],[10,12,"Nossa Senhora Aparecida"],[11,2,"Finados"],[11,15,"Proclamação da República"],[11,20,"Consciência Negra"],[12,25,"Natal"]],
	"EUA": [[1,1,"Ano Novo"],[6,19,"Juneteenth"],[7,4,"Independência"],[11,11,"Dia dos Veteranos"],[12,25,"Natal"]],
	"Argentina": [[1,1,"Ano Novo"],[3,24,"Memória pela Verdade e Justiça"],[4,2,"Dia das Malvinas"],[5,1,"Dia do Trabalho"],[5,25,"Revolução de Maio"],[6,20,"Dia da Bandeira"],[7,9,"Independência"],[12,8,"Imaculada Conceição"],[12,25,"Natal"]],
	"Chile": [[1,1,"Ano Novo"],[5,1,"Dia do Trabalho"],[5,21,"Glórias Navais"],[7,16,"Virgem do Carmo"],[8,15,"Assunção"],[9,18,"Independência"],[9,19,"Glórias do Exército"],[11,1,"Todos os Santos"],[12,8,"Imaculada Conceição"],[12,25,"Natal"]],
	"Colômbia": [[1,1,"Ano Novo"],[5,1,"Dia do Trabalho"],[7,20,"Independência"],[8,7,"Batalha de Boyacá"],[12,8,"Imaculada Conceição"],[12,25,"Natal"]],
	"México": [[1,1,"Ano Novo"],[5,1,"Dia do Trabalho"],[9,16,"Independência"],[12,25,"Natal"]],
	"Uruguai": [[1,1,"Ano Novo"],[5,1,"Dia do Trabalho"],[7,18,"Juramento da Constituição"],[8,25,"Independência"],[12,25,"Natal"]],
	"Portugal": [[1,1,"Ano Novo"],[4,25,"Dia da Liberdade"],[5,1,"Dia do Trabalho"],[6,10,"Dia de Portugal"],[8,15,"Assunção"],[10,5,"Implantação da República"],[11,1,"Todos os Santos"],[12,1,"Restauração da Independência"],[12,8,"Imaculada Conceição"],[12,25,"Natal"]],
	"Espanha": [[1,1,"Ano Novo"],[1,6,"Epifania"],[5,1,"Dia do Trabalho"],[8,15,"Assunção"],[10,12,"Festa Nacional"],[11,1,"Todos os Santos"],[12,6,"Constituição"],[12,8,"Imaculada Conceição"],[12,25,"Natal"]],
	"Alemanha": [[1,1,"Ano Novo"],[5,1,"Dia do Trabalho"],[10,3,"Unidade Alemã"],[12,25,"Natal"],[12,26,"Segundo dia de Natal"]],
	"Holanda": [[1,1,"Ano Novo"],[5,5,"Dia da Libertação"],[12,25,"Natal"],[12,26,"Segundo dia de Natal"]],
	"Irlanda": [[1,1,"Ano Novo"],[3,17,"São Patrício"],[12,25,"Natal"],[12,26,"Santo Estêvão"]],
	"Polônia": [[1,1,"Ano Novo"],[1,6,"Epifania"],[5,1,"Dia do Trabalho"],[5,3,"Constituição"],[8,15,"Assunção"],[11,1,"Todos os Santos"],[11,11,"Independência"],[12,25,"Natal"],[12,26,"Segundo dia de Natal"]]
}
static var _cache: Dictionary = {}

static func pais(s: GameState) -> String:
	return pais_da_regiao(s.regiao_grupo, s.regiao_lugar)

static func pais_da_regiao(grupo: String, lugar: String) -> String:
	if grupo == "brasil":
		return "Brasil"
	if grupo == "eua":
		return "EUA"
	return lugar if FIXOS.has(lugar) else ""

static func nome(dia: int, nacionalidade: String) -> String:
	return str(ano(int(Calendario.data(dia)["ano"]), nacionalidade).get(dia, ""))

static func dia_util(dia: int, nacionalidade: String) -> bool:
	return GameClock.dia_da_semana(dia) <= 5 and nome(dia, nacionalidade).is_empty()

static func _adicionar(lista: Dictionary, dia: int, texto: String) -> void:
	lista[dia] = str(lista[dia]) + " / " + texto if lista.has(dia) else texto

static func _segunda(dia: int) -> int:
	return dia + posmod(1 - GameClock.dia_da_semana(dia), 7)

static func _n_esimo(ano_valor: int, mes: int, semana: int, n: int) -> int:
	var primeiro := Calendario.absoluto(ano_valor, mes, 1)
	return primeiro + posmod(semana - GameClock.dia_da_semana(primeiro), 7) + (n - 1) * 7

static func _ultima_segunda(a: int, m: int) -> int:
	var fim := Calendario.absoluto(a, m, Calendario.dias_no_mes(a, m))
	return fim - posmod(GameClock.dia_da_semana(fim) - 1, 7)

@warning_ignore("integer_division")
static func pascoa(ano_valor: int) -> int:
	var a := ano_valor % 19
	var b := ano_valor / 100
	var c := ano_valor % 100
	var d := b / 4
	var e := b % 4
	var f := (b + 8) / 25
	var g := (b - f + 1) / 3
	var h := (19 * a + b - d - g + 15) % 30
	var i := c / 4
	var k := c % 4
	var l := (32 + 2 * e + 2 * i - h - k) % 7
	var m := (a + 11 * h + 22 * l) / 451
	var mes := (h + l - 7 * m + 114) / 31
	var dia := (h + l - 7 * m + 114) % 31 + 1
	return Calendario.absoluto(ano_valor, mes, dia)

static func ano(a: int, nacionalidade: String) -> Dictionary:
	var chave := "%s:%d" % [nacionalidade, a]
	if _cache.has(chave):
		return _cache[chave]
	var lista: Dictionary = {}
	for item in FIXOS.get(nacionalidade, []):
		var dia := Calendario.absoluto(a, int(item[0]), int(item[1]))
		_adicionar(lista, dia, str(item[2]))
		if nacionalidade == "EUA" and GameClock.dia_da_semana(dia) in [6, 7]:
			_adicionar(lista, dia + (-1 if GameClock.dia_da_semana(dia) == 6 else 1), str(item[2]) + " (observado)")
	var p := pascoa(a)
	if nacionalidade in ["Brasil", "Argentina", "Chile", "Colômbia", "Portugal", "Espanha", "Alemanha", "Holanda"]:
		_adicionar(lista, p - 2, "Sexta-feira Santa")
	if nacionalidade in ["Portugal", "Holanda", "Polônia"]:
		_adicionar(lista, p, "Páscoa")
	if nacionalidade in ["Alemanha", "Holanda", "Irlanda", "Polônia"]:
		_adicionar(lista, p + 1, "Segunda-feira de Páscoa")
	if nacionalidade in ["Alemanha", "Holanda"]:
		_adicionar(lista, p + 39, "Ascensão")
		_adicionar(lista, p + 50, "Segunda-feira de Pentecostes")
	if nacionalidade in ["Holanda", "Polônia"]:
		_adicionar(lista, p + 49, "Pentecostes")
	if nacionalidade in ["Portugal", "Polônia"]:
		_adicionar(lista, p + 60, "Corpus Christi")
	match nacionalidade:
		"EUA":
			for item in [[1,3,"Martin Luther King Jr."],[2,3,"Aniversário de Washington"],[9,1,"Dia do Trabalho"],[10,2,"Columbus Day"]]:
				_adicionar(lista, _n_esimo(a, int(item[0]), 1, int(item[1])), str(item[2]))
			_adicionar(lista, _ultima_segunda(a, 5), "Memorial Day")
			_adicionar(lista, _n_esimo(a, 11, 4, 4), "Ação de Graças")
			var proximo := Calendario.absoluto(a + 1, 1, 1)
			if GameClock.dia_da_semana(proximo) == 6:
				_adicionar(lista, proximo - 1, "Ano Novo (observado)")
		"Argentina":
			_adicionar(lista, p - 48, "Carnaval")
			_adicionar(lista, p - 47, "Carnaval")
			for item in [[6,17,"Güemes"],[8,17,"San Martín"],[10,12,"Diversidade Cultural"],[11,20,"Soberania Nacional"]]:
				var dia := Calendario.absoluto(a, int(item[0]), int(item[1]))
				var semana := GameClock.dia_da_semana(dia)
				if semana in [2,3]:
					dia -= semana - 1
				elif semana in [4,5]:
					dia = _segunda(dia)
				_adicionar(lista, dia, str(item[2]))
		"Chile":
			_adicionar(lista, p - 1, "Sábado Santo")
			# Solstício de junho (Meeus), data civil continental UTC-4.
			var t := (a - 2000) / 1000.0
			var jd := 2451716.56767 + 365241.62603 * t + 0.00325 * t * t + 0.00888 * t * t * t - 0.00030 * pow(t, 4)
			_adicionar(lista, int(floor(jd - 2460310.5 - 4.0 / 24.0)) + 1, "Povos Indígenas")
			for item in [[6,29,"São Pedro e São Paulo"],[10,12,"Encontro de Dois Mundos"]]:
				var dia := Calendario.absoluto(a, int(item[0]), int(item[1]))
				var semana := GameClock.dia_da_semana(dia)
				if semana in [2,3,4]:
					dia -= semana - 1
				elif semana == 5:
					dia += 3
				_adicionar(lista, dia, str(item[2]))
			var reform := Calendario.absoluto(a, 10, 31)
			var sem := GameClock.dia_da_semana(reform)
			_adicionar(lista, reform + (-4 if sem == 2 else (2 if sem == 3 else 0)), "Igrejas Evangélicas")
			if GameClock.dia_da_semana(Calendario.absoluto(a, 9, 18)) == 2:
				_adicionar(lista, Calendario.absoluto(a, 9, 17), "Feriado adicional de Fiestas Patrias")
			if GameClock.dia_da_semana(Calendario.absoluto(a, 9, 19)) == 4:
				_adicionar(lista, Calendario.absoluto(a, 9, 20), "Feriado adicional de Fiestas Patrias")
			if GameClock.dia_da_semana(Calendario.absoluto(a, 1, 1)) == 7:
				_adicionar(lista, Calendario.absoluto(a, 1, 2), "Feriado adicional de Ano Novo")
		"Colômbia":
			_adicionar(lista, p - 3, "Quinta-feira Santa")
			for item in [[1,6,"Reis Magos"],[3,19,"São José"],[6,29,"São Pedro e São Paulo"],[8,15,"Assunção"],[10,12,"Diversidade Cultural"],[11,1,"Todos os Santos"],[11,11,"Independência de Cartagena"]]:
				_adicionar(lista, _segunda(Calendario.absoluto(a, int(item[0]), int(item[1]))), str(item[2]))
			for item in [[39,"Ascensão"],[60,"Corpus Christi"],[68,"Sagrado Coração"]]:
				_adicionar(lista, _segunda(p + int(item[0])), str(item[1]))
		"México":
			for item in [[2,1,"Constituição"],[3,3,"Benito Juárez"],[11,3,"Revolução Mexicana"]]:
				_adicionar(lista, _n_esimo(a, int(item[0]), 1, int(item[1])), str(item[2]))
			if (a - 2024) % 6 == 0:
				_adicionar(lista, Calendario.absoluto(a, 10, 1), "Transmissão do Poder Executivo")
		"Holanda":
			var rei := Calendario.absoluto(a, 4, 27)
			_adicionar(lista, rei - (1 if GameClock.dia_da_semana(rei) == 7 else 0), "Dia do Rei")
		"Irlanda":
			var brigid := Calendario.absoluto(a, 2, 1)
			_adicionar(lista, brigid if GameClock.dia_da_semana(brigid) == 5 else _n_esimo(a, 2, 1, 1), "Santa Brígida")
			for mes in [5,6,8]:
				_adicionar(lista, _n_esimo(a, mes, 1, 1), "Feriado bancário")
			_adicionar(lista, _ultima_segunda(a, 10), "Feriado de Outubro")
		"Polônia":
			if a >= 2025:
				_adicionar(lista, Calendario.absoluto(a, 12, 24), "Véspera de Natal")
	_cache[chave] = lista
	return lista
