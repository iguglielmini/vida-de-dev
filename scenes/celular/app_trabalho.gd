extends AppCelular

func titulo() -> String:
	return "EXPEDIENTE"

func subtitulo() -> String:
	return "O boleto bate ponto todo dia."

func montar() -> void:
	clip_contents = true
	if not Settings.reduzir_movimento:
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.18)
	var scroll := ScrollContainer.new()
	scroll.size = Vector2(LARGURA, 160)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(lista)
	var s := Game.state
	var texto := Label.new()
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.add_theme_font_size_override("font_size", 20)
	lista.add_child(texto)
	if s.emprego.is_empty():
		texto.text = "Sem contrato. O expediente começa depois de aceitar uma proposta."
	else:
		Trabalho.preparar(s)
		var h := Trabalho.horario(s)
		texto.text = "%s\n%s · %s às %s\n%s" % [s.emprego.get("empresa", ""), "Home office" if Trabalho.remoto(s) else "Presencial",
			GameClock.formatar_hora(int(h["inicio"])), GameClock.formatar_hora(int(h["fim"])),
			"Hoje é dia de trabalho." if Trabalho.dia_util(s) else "Hoje não há expediente. Confira os dias no contrato."]
		if not Trabalho.remoto(s):
			texto.text += "\nÔnibus: sair às %s (2h). App: %s (1h, pode cancelar).\nHíbrido: escritório seg/qua/sex; remoto ter/qui." % [GameClock.formatar_hora(int(h["inicio"]) - 120), GameClock.formatar_hora(int(h["inicio"]) - 60)]
	var linha := HBoxContainer.new()
	linha.position = Vector2(0, 168)
	linha.size = Vector2(LARGURA, 36)
	add_child(linha)
	var abrir := Button.new()
	abrir.text = "Abrir expediente ▶"
	abrir.disabled = s.emprego.is_empty()
	abrir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	abrir.pressed.connect(func(): Transicao.ir_para("res://scenes/trabalho/trabalho.tscn"))
	linha.add_child(abrir)
	var garagem := Button.new()
	garagem.text = "Garagem"
	garagem.pressed.connect(celular.abrir_app.bind("transporte"))
	linha.add_child(garagem)
