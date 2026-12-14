extends AppCelular
## App de vagas: lista as vagas com o estado de cada candidatura.
## Candidatar → cada empresa responde no tempo dela (algumas somem). O botão leva ao próximo passo.

const CENA_TESTE := "res://scenes/teste/teste_tecnico.tscn"
const CENA_ENTREVISTA := "res://scenes/entrevista/entrevista.tscn"

var _primeiro: Button


func titulo() -> String:
	return "VAGAS"


func subtitulo() -> String:
	return "%s e remoto · %d vagas" % [Game.state.regiao_lugar, Catalogo.VAGAS.size()]


func montar() -> void:
	var rolagem := ScrollContainer.new()
	rolagem.size = Vector2(LARGURA, ALTURA)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(rolagem)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 6)
	rolagem.add_child(lista)
	for v in Catalogo.VAGAS:
		lista.add_child(_linha(v))


func primeiro_foco() -> Control:
	return _primeiro


func _linha(v: Dictionary) -> PanelContainer:
	var s := Game.state
	var painel := PanelContainer.new()
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Paleta.AZUL_NOITE
	fundo.border_color = Paleta.AZUL_FOCO
	fundo.set_border_width_all(2)
	fundo.set_content_margin_all(6)
	painel.add_theme_stylebox_override("panel", fundo)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	painel.add_child(linha)

	var textos := VBoxContainer.new()
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	textos.add_theme_constant_override("separation", 0)
	linha.add_child(textos)
	_texto(textos, "%s · %s" % [v["empresa"], v["cargo"]], 19, Paleta.PAPEL)
	_texto(textos, "%s · %s" % [v["contrato"], v["escala"]], 15, Paleta.AZUL_FOCO)
	var req := _texto(textos, v["requisito"], 15, Paleta.CINZA_CLARO)
	req.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	req.custom_minimum_size = Vector2(300, 0)

	var lado := VBoxContainer.new()
	lado.custom_minimum_size = Vector2(150, 0)
	lado.add_theme_constant_override("separation", 2)
	linha.add_child(lado)
	var salario := Catalogo.salario_da_vaga(v, s.regiao_grupo, s.regiao_lugar)
	_texto(lado, Finance.formatar_curto(salario, s.moeda) + "/mês", 19, Paleta.AMARELO).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var nivel: String = v["nivel"]
	_texto(lado, "Teste: %d perguntas, mín. %d%%" % [ProcessoSeletivo.PERGUNTAS[nivel], ProcessoSeletivo.NOTA_MINIMA[nivel]], 14, Paleta.CINZA_CLARO).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var b := Button.new()
	b.add_theme_font_size_override("font_size", 17)
	b.pressed.connect(_ao_tocar.bind(b, v))
	lado.add_child(b)
	_estado_do_botao(b, v["id"])
	if _primeiro == null:
		_primeiro = b
	return painel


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
		_:
			b.text = "De novo em %d dias" % ProcessoSeletivo.dias_para_refazer(s, vaga_id)


func _texto(pai: Control, texto: String, tamanho: int, cor: Color) -> Label:
	var r := Label.new()
	r.text = texto
	r.add_theme_font_size_override("font_size", tamanho)
	r.add_theme_color_override("font_color", cor)
	pai.add_child(r)
	return r


func _ao_tocar(botao: Button, v: Dictionary) -> void:
	var c := ProcessoSeletivo.situacao(Game.state, v["id"])
	match c.get("etapa", ""):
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
