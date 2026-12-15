class_name Banco
extends RefCounted
## Conta corrente do jogo: contas manuais, extrato e folhas mensais persistentes.
## Cada folha conserva o que já foi pago, inclusive após trocar de emprego.

const DIAS_DO_MES := 30


static func iniciar_extrato(s: GameState) -> void:
	if s.extrato.is_empty():
		s.extrato.append({"dia": s.dia, "minuto": s.minuto, "descricao": "Saldo de abertura",
			"categoria": "abertura", "valor": s.saldo, "saldo_apos": s.saldo})


static func registrar(s: GameState, valor: int, descricao: String, categoria: String) -> void:
	iniciar_extrato(s)
	s.saldo += valor
	s.extrato.append({"dia": s.dia, "minuto": s.minuto, "descricao": descricao,
		"categoria": categoria, "valor": valor, "saldo_apos": s.saldo})


static func conta(s: GameState, id: String) -> Dictionary:
	for c in s.contas:
		if c.get("id", "") == id:
			return c
	return {}


static func contas_abertas(s: GameState) -> Array[Dictionary]:
	var abertas: Array[Dictionary] = []
	for c in s.contas:
		if not c.get("paga", false):
			abertas.append(c)
	abertas.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("vencimento", 0)) < int(b.get("vencimento", 0)))
	return abertas


static func total_em_aberto(s: GameState) -> int:
	var total := 0
	for c in contas_abertas(s):
		total += int(c.get("valor", 0))
	return total


## Emite o ciclo atual antecipadamente e mantém as contas atrasadas até o pagamento.
static func emitir_contas(s: GameState) -> Array[String]:
	var antes := s.contas.size()
	while true:
		var vence := s.proximo_aluguel
		_adicionar_conta(s, "aluguel:%d" % vence, "Aluguel da quitinete", s.aluguel, vence, -1)
		for i in s.dividas.size():
			var pendentes := 0
			for c in s.contas:
				if int(c.get("divida", -1)) == i and not c.get("paga", false):
					pendentes += 1
			var divida: Dictionary = s.dividas[i]
			if int(divida.get("restantes", 0)) > pendentes:
				_adicionar_conta(s, "divida:%d:%d" % [i, vence], str(divida.get("nome", "Parcela")),
					int(divida.get("parcela", 0)), vence, i)
		if vence >= s.dia:
			break
		s.proximo_aluguel += DIAS_DO_MES
	# O ternário gera um Array sem tipo; o retorno precisa ser Array[String].
	var eventos: Array[String] = []
	if s.contas.size() > antes:
		eventos.append("contas_novas")
	return eventos


static func _adicionar_conta(s: GameState, id: String, nome: String, valor: int, vence: int, divida: int) -> void:
	if not conta(s, id).is_empty():
		return
	s.contas.append({"id": id, "nome": nome, "valor": valor, "vencimento": vence,
		"divida": divida, "paga": false, "paga_dia": 0})


static func pode_pagar(s: GameState, id: String) -> bool:
	var c := conta(s, id)
	return not c.is_empty() and not c.get("paga", false) and s.saldo >= int(c.get("valor", 0))


static func pagar_conta(s: GameState, id: String) -> Array[String]:
	if not pode_pagar(s, id):
		return []
	var c := conta(s, id)
	registrar(s, -int(c.get("valor", 0)), str(c.get("nome", "Conta")), "conta")
	c["paga"] = true
	c["paga_dia"] = s.dia
	var divida := int(c.get("divida", -1))
	if divida >= 0 and divida < s.dividas.size():
		s.dividas[divida]["restantes"] = maxi(0, int(s.dividas[divida].get("restantes", 0)) - 1)
	s.estresse = clampi(s.estresse - 3, 0, 100)
	s.humor = clampi(s.humor + 2, 0, 100)
	return ["conta_paga", "banco_atualizado"]


static func mes_de(dia: int) -> int:
	return Calendario.indice_mes(dia)


static func _garantir_folhas(s: GameState) -> void:
	var e := s.emprego
	if e.is_empty():
		return
	var inicio := maxi(int(e.get("inicio_dia", 1)), int(e.get("banco_inicio", 1)))
	var primeiro := mes_de(inicio)
	var ate := maxi(primeiro, mes_de(s.dia))
	for mes in range(maxi(primeiro, int(e.get("folha_ate_mes", primeiro - 1)) + 1), ate + 1):
		var base := Calendario.inicio_mes(mes) - 1
		var regra := str(e.get("pagamento", "dia_10"))
		var f := {"candidatura": str(e.get("candidatura", "")), "empresa": str(e.get("empresa", "")),
			"mes": mes, "inicio": maxi(inicio, base + 1), "fim": Calendario.fim_mes(mes),
			"dias_base": Calendario.fim_mes(mes) - base,
			"salario": int(e.get("salario", 0)), "pagamento": regra,
			"tributa": regra == "clt" and s.regiao_grupo == "brasil",
			"pago_adiantamento": 0, "pago_saldo": 0, "encerrada": false}
		_recalcular_folha(f)
		f["dia_saldo"] = Calendario.dia_no_mes(mes, 30) if regra == "clt" else _dia_pj(mes + 1, regra, Feriados.pais(s))
		s.folhas.append(f)
		e["folha_ate_mes"] = mes


static func _dia_pj(mes: int, regra: String, pais: String = "") -> int:
	var base := Calendario.inicio_mes(mes) - 1
	if regra != "quinto_util":
		return base + 10
	var uteis := 0
	while uteis < 5:
		base += 1
		if Feriados.dia_util(base, pais):
			uteis += 1
	return base


static func _recalcular_folha(f: Dictionary) -> void:
	var inicio := int(f.get("inicio", 1))
	var fim := int(f.get("fim", inicio - 1))
	var salario := int(f.get("salario", 0))
	var dias_base := int(f.get("dias_base", DIAS_DO_MES))
	var bruto := roundi(salario * maxi(0, fim - inicio + 1) / float(dias_base))
	f["bruto"] = bruto
	f["inss"] = Finance.inss(bruto) if f.get("tributa", false) else 0
	f["ir"] = Finance.ir(bruto) if f.get("tributa", false) else 0
	f["liquido"] = bruto - int(f["inss"]) - int(f["ir"])
	var dia_15 := int(f.get("dia_adiantamento", Calendario.dia_no_mes(int(f.get("mes", 0)), 15)))
	if dia_15 == 0:
		dia_15 = Calendario.dia_no_mes(int(f.get("mes", 0)), 15)
	f["dia_adiantamento"] = dia_15 if f.get("pagamento", "") == "clt" and inicio <= dia_15 and fim >= dia_15 else 0
	var bruto_ate_15 := roundi(salario * maxi(0, mini(fim, dia_15) - inicio + 1) / float(dias_base))
	var disponivel := Finance.clt_liquido(bruto_ate_15) if f.get("tributa", false) else bruto_ate_15
	# Um início perto do dia 15 nunca antecipa mais do que já foi adquirido.
	f["adiantamento"] = mini(roundi(bruto * Finance.ADIANTAMENTO_CLT), disponivel) if int(f["dia_adiantamento"]) > 0 else 0


## Encerra a previsão do vínculo antigo no dia da troca; mantém suas parcelas a receber.
static func encerrar_emprego(s: GameState) -> void:
	if s.emprego.is_empty():
		return
	_garantir_folhas(s)
	for f in s.folhas:
		if f.get("candidatura", "") == s.emprego.get("candidatura", "") and not f.get("encerrada", false):
			f["fim"] = mini(int(f.get("fim", s.dia)), s.dia)
			f["encerrada"] = true
			_recalcular_folha(f)


## Parcelas ainda não creditadas. Usado pelo Banco sem alterar o estado.
static func recebimentos(s: GameState) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for f in s.folhas:
		var adiantamento := int(f.get("adiantamento", 0))
		var pago := int(f.get("pago_adiantamento", 0))
		if adiantamento > pago:
			lista.append({"dia": int(f.get("dia_adiantamento", 0)), "valor": adiantamento - pago,
				"tipo": "Adiantamento", "empresa": f.get("empresa", ""), "folha": f, "parcela": "pago_adiantamento"})
		var restante := int(f.get("liquido", 0)) - maxi(pago, adiantamento) - int(f.get("pago_saldo", 0))
		if restante > 0:
			lista.append({"dia": int(f.get("dia_saldo", 0)), "valor": restante,
				"tipo": "Salário" if f.get("pagamento", "") == "clt" else "Pagamento PJ/fixo",
				"empresa": f.get("empresa", ""), "folha": f, "parcela": "pago_saldo"})
	lista.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["dia"]) < int(b["dia"]))
	return lista


static func atualizar(s: GameState) -> Array[String]:
	iniciar_extrato(s)
	var eventos := emitir_contas(s)
	_garantir_folhas(s)
	for p in recebimentos(s):
		if int(p["dia"]) > s.dia:
			continue
		var valor := int(p["valor"])
		registrar(s, valor, "%s · %s" % [p["tipo"], p["empresa"]], "salario")
		var f: Dictionary = p["folha"]
		f[p["parcela"]] = int(f.get(p["parcela"], 0)) + valor
		if not eventos.has("salario_recebido"):
			eventos.append("salario_recebido")
			s.humor = clampi(s.humor + 6, 0, 100)
			s.estresse = clampi(s.estresse - 5, 0, 100)
	if not eventos.is_empty():
		eventos.append("banco_atualizado")
	return eventos
