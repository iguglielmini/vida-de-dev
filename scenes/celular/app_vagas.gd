extends AppCelular
## Linkadão, o app de vagas: um feed que ganha vagas novas todo dia (GeradorVagas),
## no estilo das redes de vagas, com as pérolas de sempre nos anúncios.
## Candidatar → cada empresa responde no tempo dela (algumas somem). O botão leva ao próximo passo.

const CENA_TESTE := "res://scenes/teste/teste_tecnico.tscn"
const CENA_ENTREVISTA := "res://scenes/entrevista/entrevista.tscn"

var _primeiro: Button


func titulo() -> String:
	return "LINKADÃO"


func subtitulo() -> String:
	var novas := GeradorVagas.novas_hoje(Game.state)
	var total := Game.state.vagas.size()
	return "%d vagas · %d novas hoje" % [total, novas] if novas > 0 else "%d vagas abertas" % total


func montar() -> void:
	clip_contents = true
	var rolagem := ScrollContainer.new()
	rolagem.size = Vector2(LARGURA, ALTURA)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(rolagem)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 6)
	rolagem.add_child(lista)
	# Feed: mais nova primeiro.
	var vagas := Game.state.vagas.duplicate()
	vagas.sort_custom(func(a, b): return int(a["postada_dia"]) > int(b["postada_dia"]) \
		or (int(a["postada_dia"]) == int(b["postada_dia"]) and str(a["id"]).naturalnocasecmp_to(str(b["id"])) > 0))
	for v in vagas:
		lista.add_child(_cartao(v))
	if vagas.is_empty():
		_texto(lista, "Nenhuma vaga hoje. O mercado tá aquecido, dizem.", 17, Paleta.CINZA_CLARO)


func primeiro_foco() -> Control:
	return _primeiro


## Cartão no estilo de rede social de vagas: logo, cargo, empresa, quando, candidatos, selos,
## o anúncio (com as pérolas de sempre) e o botão do próximo passo.
func _cartao(v: Dictionary) -> PanelContainer:
	var s := Game.state
	var painel := PanelContainer.new()
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Paleta.AZUL_NOITE
	fundo.border_color = Paleta.AMARELO if int(v["postada_dia"]) == s.dia else Paleta.AZUL_FOCO
	fundo.set_border_width_all(2)
	fundo.set_content_margin_all(6)
	painel.add_theme_stylebox_override("panel", fundo)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 8)
	painel.add_child(linha)

	linha.add_child(_logo(v))

	var textos := VBoxContainer.new()
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	textos.add_theme_constant_override("separation", 0)
	linha.add_child(textos)
	var cargo := _texto(textos, v["cargo"], 18, Paleta.PAPEL)
	cargo.custom_minimum_size = Vector2(0, 0)
	cargo.tooltip_text = v["cargo"]
	_texto(textos, "%s · %s" % [v["empresa"], v.get("local", "")], 15, Paleta.AZUL_FOCO)
	_texto(textos, _meta(v), 14, Paleta.VERDE if int(v["postada_dia"]) == s.dia else Paleta.CINZA_CLARO)
	var selos: Array = v.get("selos", [])
	if not selos.is_empty():
		_texto(textos, " · ".join(selos), 14, Paleta.AMARELO)
	var descricao: Array = v.get("descricao", [])
	for frase in descricao:
		_paragrafo(textos, "\"%s\"" % frase, Paleta.PAPEL)
	var requisito := str(v.get("requisito", ""))
	if not requisito.is_empty() and not descricao.has(requisito):
		_paragrafo(textos, requisito, Paleta.PAPEL)
	_paragrafo(textos, "Na prática: " + Catalogo.lado_negativo_da_vaga(v), Paleta.ROSA)
	if str(v.get("beneficio", "")) != "":
		_paragrafo(textos, v["beneficio"], Paleta.CINZA_CLARO)

	var lado := VBoxContainer.new()
	lado.custom_minimum_size = Vector2(150, 0)
	lado.add_theme_constant_override("separation", 2)
	linha.add_child(lado)
	var salario := "Salário a combinar"
	if not v.get("salario_oculto", false):
		salario = Finance.formatar_curto(Catalogo.salario_da_vaga(v, s.regiao_grupo, s.regiao_lugar), s.moeda) + "/mês"
	_texto(lado, salario, 18, Paleta.AMARELO).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_texto(lado, v["contrato"], 14, Paleta.AZUL_FOCO).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var escala := _texto(lado, v["escala"], 14, Paleta.CINZA_CLARO)
	escala.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	escala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	escala.custom_minimum_size = Vector2(150, 0)
	var nivel: String = v["nivel"]
	_texto(lado, "Teste: %d perguntas, mín. %d%%" % [ProcessoSeletivo.PERGUNTAS[nivel], ProcessoSeletivo.NOTA_MINIMA[nivel]], 13, Paleta.CINZA_CLARO).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var expira := int(v["expira_dia"]) - s.dia
	_texto(lado, "Fecha hoje" if expira <= 0 else "Fecha em %d dia%s" % [expira, "" if expira == 1 else "s"], 13, Paleta.ROSA if expira <= 1 else Paleta.CINZA_CLARO).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var b := Button.new()
	b.add_theme_font_size_override("font_size", 16)
	b.clip_text = true
	b.custom_minimum_size.x = 150
	b.pressed.connect(_ao_tocar.bind(b, v))
	lado.add_child(b)
	_estado_do_botao(b, v["id"])
	if _primeiro == null:
		_primeiro = b
	return painel


## "Postada hoje · 37 candidatos" / "há 3 dias · Mais de 100 candidatos"
func _meta(v: Dictionary) -> String:
	var dias := Game.state.dia - int(v["postada_dia"])
	var quando := "● Nova, postada hoje" if dias <= 0 else ("Postada ontem" if dias == 1 else "Postada há %d dias" % dias)
	var n := int(v.get("candidatos", 0))
	var candidatos := "Mais de 100 candidatos" if n > 100 else "%d candidato%s" % [n, "" if n == 1 else "s"]
	return "%s · %s" % [quando, candidatos]


## Quadradinho com as iniciais da empresa, na cor dela.
func _logo(v: Dictionary) -> Label:
	var logo := Label.new()
	# Maiúsculas do nome: "ByteCaju" → BC, "Banco PixHub" → BP.
	var iniciais := ""
	for letra in str(v["empresa"]):
		if iniciais.length() < 2 and letra != letra.to_lower():
			iniciais += letra
	if iniciais.length() < 2:
		iniciais = str(v["empresa"]).left(2).to_upper()
	logo.text = iniciais
	logo.theme_type_variation = "Titulo"
	logo.add_theme_font_size_override("font_size", 12)
	logo.add_theme_color_override("font_color", Paleta.PAPEL)
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	logo.custom_minimum_size = Vector2(44, 44)
	logo.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var caixa := StyleBoxFlat.new()
	caixa.bg_color = Color(str(v.get("cor", "3f6fc4")))
	caixa.border_color = Paleta.TINTA
	caixa.set_border_width_all(2)
	logo.add_theme_stylebox_override("normal", caixa)
	return logo


func _paragrafo(pai: Control, texto: String, cor: Color) -> void:
	var r := _texto(pai, texto, 15, cor)
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.custom_minimum_size = Vector2(0, 0)


func _estado_do_botao(b: Button, vaga_id: String) -> void:
	var s := Game.state
	var c := ProcessoSeletivo.situacao(s, vaga_id)
	b.theme_type_variation = ""
	b.disabled = true
	b.tooltip_text = ""
	if ProcessoSeletivo.pode_candidatar(s, vaga_id):
		b.text = "Candidatar de novo" if c.get("etapa", "") == "sem_resposta" else "Candidatar"
		if c.get("etapa", "") == "sem_resposta":
			b.tooltip_text = "Sem resposta há %d dias. Clássico." % (s.dia - int(c["dia_envio"]))
		b.theme_type_variation = "Primario"
		b.disabled = false
		return
	match c.get("etapa", ""):
		"enviada":
			var dias := s.dia - int(c["dia_envio"])
			b.text = "✓ Enviada" if dias < 2 else "Sem resposta há %d dias" % dias
		"teste":
			b.text = "Fazer o teste ▶"
			b.theme_type_variation = "Primario"
			b.disabled = false
		"aprovada":
			b.text = "Aprovado! Aguarde"
		"entrevista":
			if ProcessoSeletivo.janela_entrevista(s, c) == "aberta":
				b.text = "Entrar na chamada ▶"
				b.theme_type_variation = "Primario"
				b.disabled = false
			else:
				b.text = "Entrevista %s %s" % [GameClock.nome_dia(ProcessoSeletivo.dia_de(int(c["entrevista_em"]))), GameClock.formatar_hora(int(c["entrevista_em"]) % ProcessoSeletivo.MINUTOS_POR_DIA)]
		"proposta":
			b.text = "★ Proposta!"
			b.disabled = false
		"contratada":
			b.text = "Seu emprego atual"
		_:
			b.text = "De novo em %d dias" % ProcessoSeletivo.dias_para_refazer(s, vaga_id)


func _texto(pai: Control, texto: String, tamanho: int, cor: Color) -> Label:
	var r := Label.new()
	r.text = texto
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.add_theme_font_size_override("font_size", tamanho)
	r.add_theme_color_override("font_color", cor)
	pai.add_child(r)
	return r


func _ao_tocar(botao: Button, v: Dictionary) -> void:
	var c := ProcessoSeletivo.situacao(Game.state, v["id"])
	match c.get("etapa", ""):
		"proposta":
			celular.abrir_app("empregos")
			return
		"teste":
			Game.teste_candidatura = c["id"]
			Transicao.ir_para(CENA_TESTE)
			return
		"entrevista":
			Game.entrevista_candidatura = c["id"]
			Transicao.ir_para(CENA_ENTREVISTA)
			return
	if ProcessoSeletivo.candidatar(Game.state, v).is_empty():
		return
	Game.salvar()
	_estado_do_botao(botao, v["id"])
	celular.avisar("Currículo enviado para a %s. Agora é esperar o RH (ou não)." % v["empresa"])
