extends AppCelular
## App Saúde: monitora energia, humor, estresse, pet, riscos ativos e autocuidado.
## Tudo cabe dentro da tela do celular (548×204) com rolagem central e rodapé fixo.

var _rolagem: ScrollContainer
var _conteudo: VBoxContainer
var _status: Label
var _coracao: Control
var _barras: Dictionary = {}
var _primeiro: Button
var _confirmar_aposentar := false
var _tempo := 0.0


func titulo() -> String:
	return "SAÚDE"


func subtitulo() -> String:
	var s := Game.state
	if Consequencias.pode_aposentar(s):
		return "Pronto pra aposentar!"
	var risco := Consequencias.risco_atual(s)
	if risco["nivel"] == "critico":
		return "Risco crítico!"
	if risco["nivel"] == "alerta":
		return "Sinal amarelo"
	return "Sinais estáveis"


func montar() -> void:
	clip_contents = true
	Consequencias.preparar(Game.state)
	var topo := HBoxContainer.new()
	topo.size = Vector2(LARGURA, 28)
	topo.add_theme_constant_override("separation", 8)
	add_child(topo)
	_coracao = Control.new()
	_coracao.custom_minimum_size = Vector2(22, 24)
	_coracao.draw.connect(_desenhar_coracao)
	topo.add_child(_coracao)
	for item in [["energia", "Energia", Paleta.VERDE], ["humor", "Humor", Paleta.AZUL_FOCO], ["estresse", "Estresse", Paleta.ROSA]]:
		topo.add_child(_medidor(str(item[0]), str(item[1]), item[2]))

	_rolagem = ScrollContainer.new()
	_rolagem.position = Vector2(0, 34)
	_rolagem.size = Vector2(LARGURA, 134)
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_rolagem)
	_conteudo = VBoxContainer.new()
	_conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_conteudo.add_theme_constant_override("separation", 5)
	_rolagem.add_child(_conteudo)

	_status = Label.new()
	_status.position = Vector2(0, 174)
	_status.size = Vector2(LARGURA, 26)
	_status.clip_text = true
	_status.add_theme_font_size_override("font_size", 16)
	_status.add_theme_color_override("font_color", Paleta.CINZA_CLARO)
	add_child(_status)

	_mostrar()
	Game.tempo_mudou.connect(_ao_tick)
	Game.evento.connect(_ao_evento)
	if not Settings.reduzir_movimento:
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.18)


func primeiro_foco() -> Control:
	return _primeiro


func _process(delta: float) -> void:
	if Settings.reduzir_movimento or _coracao == null:
		return
	var ritmo := 6.0 if Game.state.estresse >= Consequencias.ESTRESSE_ALERTA else 2.5
	_tempo += delta * ritmo
	_coracao.queue_redraw()


func _desenhar_coracao() -> void:
	var s := Game.state
	var cor := Paleta.VERMELHO if s.estresse >= Consequencias.ESTRESSE_ALERTA else Paleta.VERDE
	var extra := 0.0 if Settings.reduzir_movimento else (1.0 if sin(_tempo) > 0.4 else 0.0)
	var ox := 3.0 - extra
	var oy := 4.0 - extra
	var u := 2.0 + extra * 0.25
	var blocos := [
		Vector2(1, 0), Vector2(2, 0), Vector2(4, 0), Vector2(5, 0),
		Vector2(0, 1), Vector2(1, 1), Vector2(2, 1), Vector2(3, 1), Vector2(4, 1), Vector2(5, 1), Vector2(6, 1),
		Vector2(0, 2), Vector2(1, 2), Vector2(2, 2), Vector2(3, 2), Vector2(4, 2), Vector2(5, 2), Vector2(6, 2),
		Vector2(1, 3), Vector2(2, 3), Vector2(3, 3), Vector2(4, 3), Vector2(5, 3),
		Vector2(2, 4), Vector2(3, 4), Vector2(4, 4),
		Vector2(3, 5),
	]
	for p: Vector2 in blocos:
		_coracao.draw_rect(Rect2(ox + p.x * u, oy + p.y * u, u, u), cor)


func _medidor(chave: String, nome: String, cor: Color) -> Control:
	var caixa := VBoxContainer.new()
	caixa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caixa.add_theme_constant_override("separation", 1)
	var rotulo := Label.new()
	rotulo.add_theme_font_size_override("font_size", 15)
	rotulo.add_theme_color_override("font_color", cor)
	caixa.add_child(rotulo)
	var barra := ProgressBar.new()
	barra.custom_minimum_size = Vector2(0, 8)
	barra.show_percentage = false
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor
	barra.add_theme_stylebox_override("fill", estilo)
	caixa.add_child(barra)
	_barras[chave] = {"label": rotulo, "bar": barra, "nome": nome}
	return caixa


func _atualizar_medidores(s: GameState) -> void:
	var valores := {"energia": s.energia, "humor": s.humor, "estresse": s.estresse}
	for chave in _barras:
		var v: int = valores[chave]
		var info: Dictionary = _barras[chave]
		info["label"].text = "%s %d%%" % [info["nome"], v]
		info["bar"].value = v


func _mostrar() -> void:
	var s := Game.state
	Consequencias.preparar(s)
	_atualizar_medidores(s)
	for filho in _conteudo.get_children():
		_conteudo.remove_child(filho)
		filho.queue_free()
	_primeiro = null

	var risco := Consequencias.risco_atual(s)
	var cor_risco := Paleta.VERDE if risco["nivel"] == "ok" else (Paleta.AMARELO if risco["nivel"] == "alerta" else Paleta.ROSA)
	_texto(str(risco["texto"]), cor_risco, 18)

	var relato := str(s.saude.get("ultimo_relato", ""))
	if not relato.is_empty():
		_texto(relato, Paleta.AZUL_FOCO, 16)

	_texto("Pet: " + Consequencias.resumo_pet(s), Paleta.CINZA_CLARO, 16)
	var meta := Consequencias.meta_aposentadoria(s)
	_texto("Meta aposentadoria: %s / %s%s" % [
		Finance.formatar_curto(s.saldo, s.moeda),
		Finance.formatar_curto(meta, s.moeda),
		" (quite dívidas e boletos)" if Consequencias.dividas_restantes(s) > 0 or not Consequencias.contas_vencidas(s).is_empty() else "",
	], Paleta.CINZA_CLARO, 15)

	if Consequencias.pode_aposentar(s):
		var aposentar := Button.new()
		aposentar.theme_type_variation = "Primario"
		aposentar.text = "Confirmar aposentadoria ▶" if _confirmar_aposentar else "Aposentar cedo ▶"
		aposentar.custom_minimum_size.y = 32
		aposentar.add_theme_font_size_override("font_size", 18)
		aposentar.pressed.connect(_ao_aposentar)
		_conteudo.add_child(aposentar)
		_primeiro = aposentar

	_texto("AUTOCUIDADO (1× por dia)", Paleta.AMARELO, 16)
	for acao in Consequencias.ORDEM_CUIDADOS:
		if acao == "pet" and s.pet.is_empty():
			continue
		var dados: Dictionary = Consequencias.CUIDADOS[acao]
		var custo := Consequencias.custo_cuidado(s, acao)
		var preco := "Grátis" if custo == 0 else Finance.formatar_curto(custo, s.moeda)
		var motivo := Consequencias.motivo_bloqueio(s, acao)
		var b := Button.new()
		b.text = "%s · %d min · %s" % [Consequencias.nome_cuidado(s, acao), int(dados["minutos"]), preco]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		b.custom_minimum_size.y = 30
		b.add_theme_font_size_override("font_size", 17)
		b.disabled = not motivo.is_empty()
		b.pressed.connect(_ao_cuidar.bind(acao))
		_conteudo.add_child(b)
		if _primeiro == null and not b.disabled:
			_primeiro = b
		var detalhe := _efeito_texto(dados) if motivo.is_empty() else motivo
		_texto(detalhe, Paleta.CINZA_CLARO if motivo.is_empty() else Paleta.LILAS, 15)

	if _primeiro == null:
		for no in _conteudo.get_children():
			if no is Button:
				_primeiro = no
				break

	_status.text = "3 dias em estresse crítico ou burnout encerram a carreira."
	if celular:
		celular.atualizar_cabecalho()


func _efeito_texto(dados: Dictionary) -> String:
	var partes: Array[String] = []
	var estresse := int(dados["estresse"])
	var humor := int(dados["humor"])
	var energia := int(dados["energia"])
	if estresse != 0:
		partes.append("%s%d estresse" % ["+" if estresse > 0 else "", estresse])
	if humor != 0:
		partes.append("%s%d humor" % ["+" if humor > 0 else "", humor])
	if energia != 0:
		partes.append("%s%d energia" % ["+" if energia > 0 else "", energia])
	return " · ".join(partes)


func _ao_cuidar(acao: String) -> void:
	_confirmar_aposentar = false
	if Game.cuidar_saude(acao):
		_mostrar()
		_status.text = str(Game.state.saude.get("ultimo_relato", "Cuidado concluído."))
		if celular:
			celular.avisar("Autocuidado registrado.")


func _ao_aposentar() -> void:
	if not _confirmar_aposentar:
		_confirmar_aposentar = true
		_mostrar()
		_status.text = "Toque novamente para encerrar a carreira com vitória."
		return
	Game.aposentar()


func _ao_tick(s: GameState) -> void:
	if is_queued_for_deletion() or s == null:
		return
	_atualizar_medidores(s)
	if celular:
		celular.atualizar_cabecalho()


func _ao_evento(nome: String) -> void:
	if nome in ["saude_atualizada", "dia_novo", "banco_atualizado", "demitido", "alerta_saude"] and not is_queued_for_deletion():
		_confirmar_aposentar = false
		_mostrar()


func _texto(texto: String, cor: Color = Paleta.PAPEL, tamanho: int = 17) -> Label:
	var r := Label.new()
	r.text = texto
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_theme_font_size_override("font_size", tamanho)
	r.add_theme_color_override("font_color", cor)
	_conteudo.add_child(r)
	return r
