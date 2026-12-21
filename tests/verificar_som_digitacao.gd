extends SceneTree
## Abertura e desligar acompanham a digitação com SomDigitacao.
## godot --headless -s tests/verificar_som_digitacao.gd

var falhas := 0


func _init() -> void:
	rodar.call_deferred()


func verificar(ok: bool, mensagem: String) -> void:
	if not ok:
		falhas += 1
		printerr("FALHA: " + mensagem)


func acomodar(n := 8) -> void:
	for i in n:
		await process_frame


func rodar() -> void:
	var configs := root.get_node_or_null("Settings")
	if configs != null:
		configs.reduzir_movimento = false
	var som := root.get_node_or_null("Som")
	verificar(som != null, "autoload Som")
	if som != null:
		som.tocar_titulo()
		verificar(som.faixa_atual() == "titulo", "trilha do título")
		som.clique()
		som.parar_musica()
		verificar(som.faixa_atual() == "", "trilha para")
	var abertura: Control = load("res://scenes/abertura/abertura.tscn").instantiate()
	root.add_child(abertura)
	await acomodar(12)
	var som_abertura: SomDigitacao = null
	for filho in abertura.get_children():
		if filho is SomDigitacao:
			som_abertura = filho
	verificar(som_abertura != null, "abertura monta SomDigitacao")
	if som_abertura != null:
		verificar(som_abertura.pronto(), "abertura carrega os WAV")
		verificar(som_abertura._ativo, "abertura acompanha a digitação")
		verificar(som_abertura.disparos() > 0, "abertura dispara clique")
	if som != null:
		verificar(som.faixa_atual() == "titulo", "abertura mantém a trilha")
	abertura.queue_free()
	await acomodar(2)

	var efeito := EfeitoDesligar.new()
	root.add_child(efeito)
	await acomodar(2)
	var som_saida: SomDigitacao = null
	for filho in efeito.get_children():
		if filho is SomDigitacao:
			som_saida = filho
	verificar(som_saida != null, "desligar monta SomDigitacao")
	if som_saida != null:
		verificar(som_saida.pronto(), "desligar carrega os WAV")
	efeito.queue_free()
	await acomodar(2)

	if falhas == 0:
		print("Digitação com som: 0 falhas")
	else:
		printerr("Digitação com som: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
