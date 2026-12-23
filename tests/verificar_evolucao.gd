extends SceneTree
## Lote Evolução V1 (ADR 0015) na casa real: distribuição inicial e app Evolução.
##   godot --headless -s tests/verificar_evolucao.gd
##   godot --resolution 844x390  -s tests/verificar_evolucao.gd -- --capturas
##   godot --resolution 1688x780 -s tests/verificar_evolucao.gd -- --capturas
## Cliques e toques entram por eventos de entrada reais (push_input), não só chamadas diretas.
## Capturas em _arquivo_local/relatorios_validacao/evolucao_v1/<resolução>/.
## O save do jogador é guardado antes e devolvido no fim. XP de fixture simula uma fonte
## futura (estudo/trabalho ainda não concedem XP): só existe neste verificador.

const PAINEL_GATE := Rect2(26, 18, 792, 354)
const PAINEL_APP := Rect2(20, 18, 584, 354)
const TELEFONE := Rect2(624, 18, 190, 354)

var falhas := 0
var _save := PackedByteArray()
var _tinha_save := false
var _game: Node
var _casa: Control


func _init() -> void:
	rodar.call_deferred()


func _verificar(ok: bool, mensagem: String) -> void:
	if not ok:
		falhas += 1
		printerr("FALHA: " + mensagem)


func _acomodar(n := 6) -> void:
	for i in n:
		await process_frame


func _assentar() -> void:
	await _acomodar(3)
	if DisplayServer.get_name() != "headless":
		await create_timer(0.4).timeout


func _pasta() -> String:
	var tam := DisplayServer.window_get_size()
	return "res://_arquivo_local/relatorios_validacao/evolucao_v1/%dx%d/" % [tam.x, tam.y]


func _capturar(nome: String) -> void:
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await create_timer(0.45).timeout
		await RenderingServer.frame_post_draw
		var pasta := ProjectSettings.globalize_path(_pasta())
		DirAccess.make_dir_recursive_absolute(pasta)
		root.get_texture().get_image().save_png(pasta + nome + ".png")


## Clique de verdade no centro do controle (mouse) ou toque, entrando pela viewport.
func _clicar(no: Control, toque := false) -> void:
	var c := no.get_global_rect().get_center()
	if toque:
		# Toque entra pelo Input (como no aparelho), em coordenadas da janela; o motor
		# emula o mouse a partir do toque, como no celular.
		var na_janela := root.get_final_transform() * c
		for pressionado in [true, false]:
			var t := InputEventScreenTouch.new()
			t.position = na_janela
			t.pressed = pressionado
			Input.parse_input_event(t)
			await _acomodar(3)
		return
	var mover := InputEventMouseMotion.new()
	mover.position = c
	root.push_input(mover, true)
	await _acomodar(1)
	for pressionado in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = c
		e.global_position = c
		e.pressed = pressionado
		root.push_input(e, true)
		await _acomodar(2)


func _tecla(acao: String) -> void:
	for pressionado in [true, false]:
		var e := InputEventAction.new()
		e.action = acao
		e.pressed = pressionado
		Input.parse_input_event(e)
		await _acomodar(2)


func _palco_rect(no: Control) -> Rect2:
	var palco: Control = _casa.get_node("Palco")
	return Rect2(no.global_position - palco.global_position, no.size)


func _partida(origem: String) -> void:
	_game.state = Simulation.nova_partida({
		"personagem": CatalogoCaminhadaV3B.aparencia_piloto(),
		"pet": {"tipo": "cachorro", "raca": "pug", "nome": "Pug"},
		"origem": origem, "regiao_grupo": "brasil", "regiao_lugar": "Paraíba", "semente": 42,
	})
	_game.state.minuto = 9 * 60
	_game.chegada_pendente = false
	_game.rodando = false


func _abrir_casa() -> void:
	_casa = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(_casa)
	await _assentar()


func _fechar_casa() -> void:
	_game.rodando = false
	if is_instance_valid(_casa):
		_casa.queue_free()
	await _acomodar(6)


## Sem sobreposição entre controles irmãos e todos dentro do pai (rects reais pós-layout).
func _sem_sobreposicao(nos: Array, mensagem: String) -> void:
	for i in nos.size():
		for j in range(i + 1, nos.size()):
			var a: Rect2 = (nos[i] as Control).get_global_rect()
			var b: Rect2 = (nos[j] as Control).get_global_rect()
			_verificar(not a.grow(-0.5).intersects(b.grow(-0.5)), "%s: %s × %s" % [mensagem, nos[i].name, nos[j].name])


func _texto_cabe(rotulo: Label, mensagem: String) -> void:
	var fonte := rotulo.get_theme_font("font")
	var largura := fonte.get_string_size(rotulo.text, HORIZONTAL_ALIGNMENT_LEFT, -1, rotulo.get_theme_font_size("font_size")).x
	_verificar(largura <= rotulo.size.x + 0.5, "%s: \"%s\" cabe (%.0f de %.0f px)" % [mensagem, rotulo.text, largura, rotulo.size.x])


# ---------- Distribuição inicial ----------

func _checar_gate(origem: String) -> void:
	var gate = _casa.gate()
	_verificar(_casa.em_gate() and gate != null, origem + ": distribuição aberta")
	if gate == null:
		return
	_verificar(_palco_rect(gate.get_node("Painel")) == PAINEL_GATE, origem + ": moldura no rect do layout")
	_verificar(gate.z_index > 400 and gate.z_index < int(_casa.get_node("%Pausa").z_index), origem + ": acima da mobília e do HUD, abaixo da pausa")
	_verificar(not _game.rodando, origem + ": relógio parado")
	_verificar(not _casa.get_node("Palco/Botoes").visible, origem + ": HUD escondido")
	var esperado: Array = Progressao.ORIGENS[origem]
	_verificar(gate.texto_saldo() == "Pontos disponíveis: %d / %d" % [esperado[1], esperado[1]], origem + ": saldo real (" + gate.texto_saldo() + ")")
	var painel: Control = gate.get_node("Painel")
	var nivel: Label = painel.find_child("Level", true, false)
	_verificar(nivel.text == "Level %d / 100" % esperado[0], origem + ": level da origem (" + nivel.text + ")")
	var divida: Label = painel.find_child("Divida", true, false)
	var esperado_divida: String = "Sem dívida" if _game.state.dividas.is_empty() else "%s/mês × %d" % [Finance.formatar_curto(int(_game.state.dividas[0]["parcela"]), _game.state.moeda), int(_game.state.dividas[0]["restantes"])]
	_verificar(divida.text == esperado_divida, origem + ": dívida real (" + divida.text + ")")
	_texto_cabe(divida, origem + " dívida")
	for id in Progressao.TODOS:
		var l: LinhaAtributo = gate.linha(id)
		_verificar(l.texto_valor() == "1/100", origem + ": " + id + " começa em 1")
		_verificar(not l.botao().disabled, origem + ": + de " + id + " ativo com saldo")
		_verificar(l.botao().get_global_rect().size.x >= 28.0 and l.botao().get_global_rect().size.y >= 26.0, origem + ": alvo do + ≥ 28×26")
		_verificar(l.get_parent().get_global_rect().encloses(l.get_global_rect()), origem + ": linha " + id + " dentro do grupo")
	_sem_sobreposicao(Progressao.HARD.map(func(i): return gate.linha(i)), origem + " linhas técnicas")
	_sem_sobreposicao(Progressao.PESSOAIS.map(func(i): return gate.linha(i)), origem + " linhas pessoais")
	_sem_sobreposicao([painel.get_node("Personagem"), painel.get_node("Origem"), painel.get_node("GrupoHard"), painel.get_node("GrupoPessoal"), painel.get_node("Comecar"), painel.get_node("Aviso")], origem + " blocos")
	_verificar(gate.botao_comecar().disabled, origem + ": Começar desabilitado com pontos")
	var aviso: Label = painel.get_node("Aviso")
	_verificar(aviso.text == TemaEvolucao.AVISO, origem + ": aviso de permanência")
	_verificar(painel.find_children("*", "Button", true, false).all(func(b): return not str(b.text).contains("−") and str(b.name) != "Menos" and str(b.text) != "Voltar"), origem + ": sem −, Voltar ou Restaurar")


func _bloqueios_no_gate() -> void:
	var s: GameState = _game.state
	var minuto := s.minuto
	var dia := s.dia
	_game._process(3.0)
	_verificar(s.minuto == minuto, "gate: relógio não anda")
	await _tecla("ui_cancel")
	_verificar(_casa.em_gate() and not _casa.get_node("%Pausa").visible, "gate: Esc não fecha nem pausa")
	_casa._abrir_celular()
	await _acomodar(3)
	_verificar(not _casa.has_node("Palco/Celular"), "gate: celular bloqueado")
	_casa._dormir()
	await _acomodar(3)
	_verificar(s.dia == dia and _casa.em_gate(), "gate: dormir bloqueado")


func _distribuir_um(gate, id: String, toque := false) -> void:
	await _clicar(gate.linha(id).botao(), toque)
	await _acomodar(3)


func rodar() -> void:
	create_timer(300).timeout.connect(func():
		printerr("verificar_evolucao estourou o tempo")
		_devolver()
		quit(1))
	_game = root.get_node("Game")
	_tinha_save = FileAccess.file_exists("user://save.json")
	if _tinha_save:
		_save = FileAccess.get_file_as_bytes("user://save.json")
	root.get_node("Settings").reduzir_movimento = false
	root.get_node("Settings").caminhada_casa = true

	# Três origens: gate com valores reais.
	var nomes := {"faculdade": "01-gate-faculdade", "bootcamp": "02-gate-bootcamp", "autodidata": "03-gate-autodidata"}
	for origem in ["faculdade", "bootcamp", "autodidata"]:
		_partida(origem)
		await _abrir_casa()
		_checar_gate(origem)
		await _capturar(nomes[origem])
		await _fechar_casa()

	# Primeira entrada real: chegada pulada leva ao gate.
	_partida("faculdade")
	_game.chegada_pendente = true
	await _abrir_casa()
	_verificar(_casa.em_introducao() and not _casa.em_gate(), "entrada: chegada antes do gate")
	_casa.introducao().pular()
	await _assentar()
	_verificar(not _casa.em_introducao() and _casa.em_gate(), "entrada: pular leva ao gate")
	await _capturar("04-primeira-entrada")
	await _bloqueios_no_gate()
	var gate = _casa.gate()

	# Confirmação irreversível: cancelar não muda nada; confirmar grava.
	var antes: Dictionary = _game.state.progressao.duplicate(true)
	await _distribuir_um(gate, "back")
	_verificar(gate.confirmacao_aberta(), "+ abre a confirmação")
	await _capturar("05-confirmacao")
	await _tecla("ui_cancel")
	_verificar(not gate.confirmacao_aberta() and _casa.em_gate(), "Esc fecha só a confirmação")
	_verificar(_game.state.progressao == antes, "cancelar não muda nada")
	await _distribuir_um(gate, "back", true)
	_verificar(gate.confirmacao_aberta(), "toque também abre a confirmação")
	await _clicar(gate.confirmacao().find_child("Confirmar", true, false))
	await _acomodar(4)
	_verificar(Progressao.valor(_game.state, "back") == 2 and Progressao.saldo(_game.state, "livres") == 9, "confirmar atribui 1 ponto")
	_verificar(gate.linha("back").texto_valor() == "2/100", "linha mostra o valor novo")
	_verificar(not Game_atribuir_repetido(), "mesma operação não debita duas vezes")
	var lido := SaveSystem_ler()
	_verificar(int(lido.get("progressao", {}).get("atributos", {}).get("back", 0)) == 2, "ponto já está no arquivo de save")
	for id in ["back", "back", "ia"]:
		await _distribuir_um(gate, id)
		await _clicar(gate.confirmacao().find_child("Confirmar", true, false))
		await _acomodar(3)
	await _capturar("06-distribuicao-parcial")

	# Interromper no meio: fechar e carregar o save volta ao gate sem resetar nem repetir a chegada.
	var parcial: Dictionary = _game.state.progressao.duplicate(true)
	await _fechar_casa()
	_verificar(_game.continuar(), "carrega o save parcial")
	await _abrir_casa()
	_verificar(_casa.em_gate() and not _casa.em_introducao(), "save parcial volta ao gate, sem chegada")
	_verificar(_game.state.progressao == parcial, "save parcial sem resetar alocações")
	gate = _casa.gate()
	_verificar(gate.texto_saldo() == "Pontos disponíveis: 6 / 10", "saldo parcial (" + gate.texto_saldo() + ")")
	var ordem := ["front", "devops", "qa", "carisma", "humor", "energia"]
	for id in ordem:
		await _distribuir_um(gate, id)
		await _clicar(gate.confirmacao().find_child("Confirmar", true, false))
		await _acomodar(3)
	_verificar(Progressao.saldo(_game.state, "livres") == 0, "orçamento esgotado")
	_verificar(gate.linha("front").botao().disabled, "sem saldo, + desabilitado")
	_verificar(not gate.botao_comecar().disabled, "Começar liberado sem pontos")
	await _capturar("07-distribuicao-esgotada")
	await _clicar(gate.botao_comecar())
	await _assentar()
	_verificar(not _casa.em_gate() and not Progressao.gate_pendente(_game.state), "Começar carreira fecha o gate")
	_verificar(_game.rodando and _casa.get_node("Palco/Botoes").visible, "jogo liberado e HUD de volta")
	_verificar(bool(SaveSystem_ler().get("progressao", {}).get("inicial_concluida", false)), "conclusão gravada no save")

	# Reabrir depois de atribuir: nada de gate de novo, nada de orçamento novo.
	await _fechar_casa()
	_game.continuar()
	await _abrir_casa()
	_verificar(not _casa.em_gate() and Progressao.saldo(_game.state, "livres") == 0, "reabrir não repete o gate nem dá pontos")

	# ---------- App Evolução ----------
	_casa._abrir_celular()
	await _assentar()
	var celular: Control = _casa.get_node("Palco/Celular")
	var home = celular.home()
	home.mostrar_pagina(1)
	await _assentar()
	var icone: Button = null
	for b in home.botoes():
		if str(b.get_meta("app_id", "")) == "evolucao":
			icone = b
	_verificar(icone != null, "ícone Evolução na página 2")
	await _clicar(icone, true)
	await _assentar()
	var app = celular.app()
	_verificar(celular.app_atual() == "evolucao" and celular.painel_aberto(), "Evolução abre no painel")
	_verificar(celular.rect_telefone() == TELEFONE and celular.rect_painel() == PAINEL_APP, "telefone parado e painel no lugar")
	_verificar(app.texto_level() == "LEVEL 5 / 100" and app.texto_xp() == "0 / 500 XP", "cabeçalho real (" + app.texto_level() + " · " + app.texto_xp() + ")")
	_verificar(Progressao.TODOS.all(func(i): return app.linha(i).botao().disabled), "sem pontos, todos os + desabilitados")
	_texto_cabe(app.get_node("Aviso"), "aviso do app")

	# XP de fixture: 500 + 600 + 100 = dois levels de uma vez e 100 na faixa do 7.
	var r: Dictionary = _game.conceder_xp(1200, "fixture-evolucao-1")
	await _acomodar(4)
	_verificar(r["ok"] and r["niveis"] == 2 and Progressao.level(_game.state) == 7, "dois levels de uma vez")
	_verificar(app.texto_level() == "LEVEL 7 / 100" and app.texto_xp() == "100 / 700 XP", "faixa real depois do level up (" + app.texto_xp() + ")")
	var util: float = app.get_node("Cabecalho").find_child("BarraXP", true, false).size.x - 6.0
	_verificar(absf(app.largura_preenchimento() - roundf(util * 100.0 / 700.0)) <= 1.0, "barra usa XP da faixa, não o total")
	_verificar(not _game.conceder_xp(1200, "fixture-evolucao-1")["ok"], "mesmo evento não paga duas vezes")
	app.trocar_pool("tecnicos")
	await _acomodar(3)
	_verificar(Progressao.PESSOAIS.all(func(i): return app.linha(i).botao().disabled), "pool técnico desabilita pessoais")
	_verificar(Progressao.HARD.all(func(i): return not app.linha(i).botao().disabled), "pool técnico libera hard skills")
	await _capturar("08-evolucao-tecnicos")
	await _clicar(app.linha("front").botao())
	await _acomodar(3)
	_verificar(celular.confirmacao_aberta(), "+ no app pede confirmação")
	await _clicar(celular.confirmacao().find_child("Confirmar", true, false))
	await _acomodar(4)
	_verificar(Progressao.valor(_game.state, "front") == 3 and Progressao.saldo(_game.state, "tecnicos") == 1, "técnico atribuído")
	await _clicar(app.botao_pool("livres"))
	await _acomodar(3)
	_verificar(app.pool() == "livres" and not app.linha("carisma").botao().disabled, "pool livre libera pessoais")
	await _capturar("09-evolucao-livres")
	await _clicar(app.linha("carisma").botao())
	await _acomodar(3)
	await _tecla("ui_cancel")
	_verificar(not celular.confirmacao_aberta() and celular.painel_aberto() and Progressao.valor(_game.state, "carisma") == 2, "Esc cancela só a confirmação do app")

	# Skill 100 e level 100 (fixtures de estado) com números longos.
	_game.state.progressao["atributos"]["back"] = 100
	_game.conceder_xp(Progressao.xp_maximo(), "fixture-evolucao-cap")
	app.atualizar()
	await _acomodar(3)
	_verificar(app.linha("back").texto_valor() == "100/100" and app.linha("back").botao().disabled, "skill 100: 100/100 e + desabilitado")
	_texto_cabe(app.linha("back").get_node("HBoxContainer/Valor") if app.linha("back").has_node("HBoxContainer/Valor") else app.linha("back").find_child("Valor", true, false), "100/100")
	_verificar(app.texto_xp() == "Nível máximo" and app.texto_level() == "LEVEL 100 / 100", "level 100 mostra Nível máximo")
	_sem_sobreposicao([app.get_node("Cabecalho"), app.get_node("Seletor"), app.get_node("GrupoHard"), app.get_node("Aviso"), app.get_node("Rodape")], "app blocos")
	await _capturar("10-skill-100-level-100")

	# Retorno do app: Voltar fecha o painel e deixa a home; Fechar celular devolve o HUD.
	await _clicar(app.get_node("Rodape/Voltar"))
	await _assentar()
	_verificar(not celular.painel_aberto() and celular.aberto, "Voltar volta para a home")
	celular.fechar()
	await _assentar()
	_verificar(not _casa.has_node("Palco/Celular") and _casa.get_node("Palco/Botoes").visible, "fechar celular devolve a casa")

	await _fechar_casa()
	_devolver()
	print("Evolução V1 (gate + app): %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)


func Game_atribuir_repetido() -> bool:
	# Repete a última operação já efetivada: o domínio tem de recusar.
	var ultima := "op-%d" % int(_game.state.progressao["operacoes"])
	return _game.atribuir_ponto("back", "livres", ultima)


func SaveSystem_ler() -> Dictionary:
	return root.get_node("SaveSystem").ler()


func _devolver() -> void:
	if _tinha_save:
		var f := FileAccess.open("user://save.json", FileAccess.WRITE)
		if f:
			f.store_buffer(_save)
			f.close()
	elif FileAccess.file_exists("user://save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.json"))
