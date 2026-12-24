extends AppCelular
## Banco do personagem: pagar boletos, consultar extrato e acompanhar a folha.
## Conteúdo rola; confirmação de pagamento fica no rodapé fixo.

const ABAS := ["Resumo", "Contas", "Extrato", "Recebimentos"]
var _aba := 0
var _abas: Array[Button] = []
var _rolagem: ScrollContainer
var _conteudo: VBoxContainer
var _status: Label
var _acao: Button
var _voltar: Button
var _conta_id := ""
var _confirmando := false


func titulo() -> String:
	return "BOLETOBANK"


func subtitulo() -> String:
	return "Seu dinheiro em reunião."


func montar() -> void:
	# Sem clip_contents: as quatro abas dividem a largura real do app (536 px) em vez de
	# 4×134 + espaços (548 px), que antes passava da moldura e ficava escondido pelo recorte.
	var abas := HBoxContainer.new()
	abas.add_theme_constant_override("separation", 4)
	add_child(abas)
	for i in ABAS.size():
		var b := Button.new()
		b.text = ABAS[i]
		b.custom_minimum_size = Vector2(0, 28)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 16)
		b.pressed.connect(_mudar_aba.bind(i))
		abas.add_child(b)
		_abas.append(b)
	abas.size = Vector2(LARGURA, 28)
	_rolagem = ScrollContainer.new()
	_rolagem.position = Vector2(0, 34)
	_rolagem.size = Vector2(LARGURA, 130)
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_rolagem)
	_conteudo = VBoxContainer.new()
	_conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_conteudo.add_theme_constant_override("separation", 5)
	_rolagem.add_child(_conteudo)
	var rodape := HBoxContainer.new()
	rodape.position = Vector2(0, 170)
	rodape.size = Vector2(LARGURA, 34)
	rodape.add_theme_constant_override("separation", 6)
	add_child(rodape)
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 16)
	_status.add_theme_color_override("font_color", Paleta.CINZA_CLARO)
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.clip_text = true
	rodape.add_child(_status)
	_voltar = Button.new()
	_voltar.text = "Voltar"
	_voltar.add_theme_font_size_override("font_size", 17)
	_voltar.pressed.connect(_mudar_aba.bind(1))
	rodape.add_child(_voltar)
	_acao = Button.new()
	_acao.theme_type_variation = "Primario"
	_acao.custom_minimum_size = Vector2(126, 34)
	_acao.add_theme_font_size_override("font_size", 17)
	_acao.pressed.connect(_ao_pagar)
	rodape.add_child(_acao)
	_mostrar()
	Game.evento.connect(_ao_evento)
	if not Settings.reduzir_movimento:
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.18)


func primeiro_foco() -> Control:
	return _abas[0]


func _mudar_aba(indice: int) -> void:
	_aba = indice
	_conta_id = ""
	_confirmando = false
	_rolagem.scroll_vertical = 0
	_mostrar()


func _mostrar() -> void:
	for filho in _conteudo.get_children():
		_conteudo.remove_child(filho)
		filho.queue_free()
	for i in _abas.size():
		_abas[i].theme_type_variation = "Primario" if _aba == i else ""
	_acao.hide()
	_voltar.hide()
	_status.text = "Salário automático · contas manuais."
	if not _conta_id.is_empty():
		_mostrar_conta()
		return
	match _aba:
		0: _resumo()
		1: _contas()
		2: _extrato()
		3: _recebimentos()


func _resumo() -> void:
	var s := Game.state
	_texto("Saldo disponível", Paleta.CINZA_CLARO)
	_texto(_moeda(s.saldo), Paleta.VERDE if s.saldo >= 0 else Paleta.ROSA, 28)
	var abertas := Banco.contas_abertas(s)
	_texto("%d contas abertas · %s" % [abertas.size(), _moeda(Banco.total_em_aberto(s))], Paleta.AMARELO)
	if not abertas.is_empty():
		_texto("%s · %s" % [abertas[0].get("nome", "Conta"), _prazo(abertas[0])])
	var proximos := Banco.recebimentos(s)
	if not proximos.is_empty():
		_texto("Próxima entrada: %s · %s · %s" % [_moeda(int(proximos[0]["valor"])), GameClock.formatar_data(int(proximos[0]["dia"])), proximos[0]["empresa"]], Paleta.AZUL_FOCO)
	else:
		_texto("Sem entradas previstas. O boleto segue otimista.")


func _contas() -> void:
	var abertas := Banco.contas_abertas(Game.state)
	if abertas.is_empty():
		_texto("Tudo pago. O boleto já está preparando a próxima temporada.", Paleta.VERDE)
	for c in abertas:
		var b := Button.new()
		b.text = "%s · %s" % [c.get("nome", "Conta"), _moeda(int(c.get("valor", 0)))]
		b.tooltip_text = b.text
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		b.add_theme_font_size_override("font_size", 18)
		b.custom_minimum_size.y = 30
		b.pressed.connect(_abrir_conta.bind(str(c["id"])))
		_conteudo.add_child(b)
		_texto(_prazo(c), Paleta.ROSA if int(c.get("vencimento", 0)) < Game.state.dia else Paleta.CINZA_CLARO, 15)


func _abrir_conta(id: String) -> void:
	_conta_id = id
	_confirmando = false
	_rolagem.scroll_vertical = 0
	_mostrar()


func _mostrar_conta() -> void:
	var s := Game.state
	var c := Banco.conta(s, _conta_id)
	_voltar.show()
	if c.is_empty() or c.get("paga", false):
		_texto("Esta conta já foi resolvida. Confira o extrato.", Paleta.VERDE)
		return
	_texto("Confirmar pagamento" if _confirmando else str(c.get("nome", "Conta")), Paleta.AMARELO, 22)
	if _confirmando:
		_texto(str(c.get("nome", "Conta")))
	var valor := int(c.get("valor", 0))
	_texto(_moeda(valor), Paleta.PAPEL, 24)
	_texto(_prazo(c))
	_texto("Saldo: %s · após pagar: %s" % [_moeda(s.saldo), _moeda(s.saldo - valor)])
	_acao.text = "Confirmar" if _confirmando else "Pagar"
	_acao.disabled = not Banco.pode_pagar(s, _conta_id)
	_acao.show()
	_status.text = "Confira o valor e confirme." if _confirmando else "O boleto veio. A motivação, não."
	if _acao.disabled:
		_status.text = "Saldo insuficiente. A conta continua aberta."


func _ao_pagar() -> void:
	if not Banco.pode_pagar(Game.state, _conta_id):
		_mostrar()
		return
	if not _confirmando:
		_confirmando = true
		_mostrar()
		return
	if Game.pagar_conta(_conta_id):
		_mudar_aba(1)
		_status.text = "Pagamento feito. Comprovante no extrato."
		_abas[1].grab_focus()
	else:
		_mostrar()


func _extrato() -> void:
	var extrato := Game.state.extrato
	if extrato.is_empty():
		_texto("Nenhuma movimentação. Até o dinheiro ficou em silêncio.")
	for i in range(extrato.size() - 1, -1, -1):
		var e: Dictionary = extrato[i]
		var valor := int(e.get("valor", 0))
		_texto("%s%s · %s" % ["+" if valor > 0 else "", _moeda(valor), e.get("descricao", "")], Paleta.VERDE if valor >= 0 else Paleta.ROSA)
		_texto("%s às %s · saldo %s" % [GameClock.formatar_data(int(e.get("dia", 1))), GameClock.formatar_hora(int(e.get("minuto", 0))), _moeda(int(e.get("saldo_apos", 0)))], Paleta.CINZA_CLARO, 15)


func _recebimentos() -> void:
	var s := Game.state
	var previstos := Banco.recebimentos(s)
	_texto("A receber", Paleta.AMARELO, 20)
	if previstos.is_empty():
		_texto("Sem depósitos agendados. O RH está alinhando internamente.")
	for p in previstos:
		_texto("%s · %s · %s" % [GameClock.formatar_data(int(p["dia"])), _moeda(int(p["valor"])), p["empresa"]], Paleta.VERDE)
		_texto("%s · %s" % [p["tipo"], "Hoje" if int(p["dia"]) == s.dia else "Faltam %d dias" % maxi(0, int(p["dia"]) - s.dia)], Paleta.CINZA_CLARO, 15)
	_texto("Demonstrativos", Paleta.AMARELO, 20)
	for i in range(s.folhas.size() - 1, -1, -1):
		var f: Dictionary = s.folhas[i]
		_texto("%s · %s%s" % [f.get("empresa", ""), Calendario.mes_ano(int(f.get("mes", 0))), " · encerrado" if f.get("encerrada", false) else ""], Paleta.AZUL_FOCO)
		_texto("Contratado: %s/mês" % _moeda(int(f.get("salario", 0))))
		var dias := maxi(0, int(f.get("fim", 0)) - int(f.get("inicio", 1)) + 1)
		var base := int(f.get("dias_base", 30))
		_texto("Período: %s a %s (%d/%d dias)" % [GameClock.formatar_data(int(f.get("inicio", 1))), GameClock.formatar_data(int(f.get("fim", 1))), dias, base], Paleta.CINZA_CLARO, 16)
		if dias < base:
			_texto("Proporcional: %s × %d/%d = %s" % [_moeda(int(f.get("salario", 0))), dias, base, _moeda(int(f.get("bruto", 0)))], Paleta.AMARELO, 16)
		_texto("Bruto %s · INSS %s · IR %s" % [_moeda(int(f.get("bruto", 0))), _moeda(int(f.get("inss", 0))), _moeda(int(f.get("ir", 0)))])
		_texto("Líquido %s · recebido %s" % [_moeda(int(f.get("liquido", 0))), _moeda(int(f.get("pago_adiantamento", 0)) + int(f.get("pago_saldo", 0)))])
	_status.text = "PJ/fixo: sem retenção. Fora do Brasil: sem tributos locais."


func _ao_evento(nome: String) -> void:
	if nome in ["banco_atualizado", "dia_novo"] and not is_queued_for_deletion():
		_mostrar()


func _prazo(c: Dictionary) -> String:
	var faltam := int(c.get("vencimento", 0)) - Game.state.dia
	if faltam < 0:
		return "Vencida há %d dia(s). O boleto não esquece." % -faltam
	return "Vence hoje" if faltam == 0 else "Vence em %s · faltam %d dias" % [GameClock.formatar_data(int(c.get("vencimento", 0))), faltam]


func _moeda(valor: int) -> String:
	return Finance.formatar_moeda(valor, Game.state.moeda)


func _texto(texto: String, cor: Color = Paleta.PAPEL, tamanho: int = 18) -> Label:
	var r := Label.new()
	r.text = texto
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_theme_font_size_override("font_size", tamanho)
	r.add_theme_color_override("font_color", cor)
	_conteudo.add_child(r)
	return r
