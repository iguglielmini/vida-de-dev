extends SceneTree
var falhas := 0
var game: Node
var save: Node
var cena: Control
func _init() -> void:
	rodar.call_deferred()
func verificar(ok: bool, mensagem: String) -> void:
	if not ok:
		falhas += 1
		printerr("FALHA: " + mensagem)
func acomodar() -> void:
	for i in 8:
		await process_frame
func captura(nome: String) -> void:
	await acomodar()
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/calendario-%s.png" % nome)
func antigo(dia: int) -> Dictionary:
	var s := Simulation.nova_partida({"semente": 42})
	s.dia = dia
	s.emprego = {"candidatura": "a", "empresa": "Codeify IT Services", "contrato": "PJ remoto", "salario": 270000, "inicio_dia": 11, "pagamento": "dia_10", "folha_ate_mes": 0}
	s.folhas = [{"candidatura": "a", "empresa": "Codeify IT Services", "mes": 0, "inicio": 11, "fim": 30, "salario": 270000, "bruto": 180000, "liquido": 180000, "adiantamento": 0, "dia_saldo": 40, "pagamento": "dia_10", "pago_saldo": 0}]
	var d := s.to_dict()
	d["schema_version"] = 10
	return d
func rodar() -> void:
	create_timer(40).timeout.connect(func(): quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nvar dados: Dictionary = {}\nfunc escrever(d: Dictionary) -> Error:\n\tdados = d.duplicate(true)\n\treturn OK\nfunc ler() -> Dictionary:\n\treturn dados.duplicate(true)\n"
	verificar(memoria.reload() == OK, "save isolado em memória")
	save = root.get_node("SaveSystem")
	save.set_script(memoria)
	game = root.get_node("Game")
	root.get_node("Settings").reduzir_movimento = true
	root.size = Vector2i(844, 390)
	save.escrever(antigo(27))
	verificar(game.continuar(), "carrega v10")
	verificar(game.state.saldo == 150000, "não antecipa salário")
	verificar(game.state.folhas[0]["dia_saldo"] == 41, "preserva promessa de 10 fevereiro")
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	cena = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await acomodar()
	game.rodando = false
	verificar(cena.get_node("%Data").text.contains("jan 2024"), "HUD mostra mês e ano")
	await captura("casa")
	var celular: Control = load("res://scenes/celular/celular.tscn").instantiate()
	cena.get_node("Palco").add_child(celular)
	celular.abrir_app("banco")
	celular._app._mudar_aba(3)
	await captura("recebimentos")
	verificar(celular._dia.text.contains("jan 2024"), "celular mostra mês e ano")
	var textos := ""
	for l in celular._app.find_children("*", "Label", true, false):
		textos += l.text + "\n"
	verificar(textos.contains("10 Fevereiro 2024"), "data completa do pagamento")
	verificar(textos.contains("Faltam 14 dias"), "contagem regressiva")
	verificar(textos.contains("R$ 1.800,00"), "migração mantém o valor prometido")
	game.state.dia = 41
	game.rodando = true
	game._process(1.0)
	game.rodando = false
	verificar(game.state.saldo == 330000, "relógio credita na data certa")
	verificar(save.dados["saldo"] == 330000, "depósito é salvo imediatamente")
	var movimentos: int = game.state.extrato.size()
	verificar(game.continuar(), "reabre após crédito")
	verificar(game.state.saldo == 330000 and game.state.extrato.size() == movimentos, "não duplica ao continuar")
	save.escrever(antigo(45))
	verificar(game.continuar(), "carrega save com pagamento vencido")
	verificar(game.state.saldo == 330000, "continuar recupera vencido sem dormir")
	game.state.dia = Calendario.absoluto(2024, 5, 1)
	game.state.minuto = 600
	Trabalho.preparar(game.state)
	celular.abrir_app("agenda")
	await captura("feriado")
	verificar(celular._app._texto.text.contains("Dia do Trabalho"), "agenda informa feriado do país")
	verificar(celular._app._entrar.disabled, "daily desativada no feriado")
	verificar(Rect2(Vector2.ZERO, Vector2(536, 204)).encloses(Rect2(celular._app._entrar.position, celular._app._entrar.size)), "botão cabe no celular")
	celular.queue_free()
	cena.queue_free()
	await process_frame
	print("Calendário, feriados e crédito ao continuar: %d falhas" % falhas)
	quit(0 if falhas == 0 else 1)
