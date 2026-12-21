extends SceneTree
## Piloto candidato de caminhada V3A no Character Lab.
## godot --headless -s tests/verificar_caminhada_v3a.gd
## Com janela: godot -s tests/verificar_caminhada_v3a.gd -- --capturas

var falhas := 0
var lab: Control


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
		var pasta := "res://_arquivo_local/relatorios_validacao/personagem_v3a"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(pasta))
		var img := root.get_texture().get_image()
		img.save_png(ProjectSettings.globalize_path(pasta + "/%s.png" % nome))
		img.save_png("/tmp/caminhada-v3a-%s.png" % nome)


func gravar_quadro(pasta: String, indice: int) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(pasta.path_join("quadro_%04d.png" % indice))


func esperar_chegar(limite_ms: int) -> void:
	var inicio := Time.get_ticks_msec()
	while lab.caminhada_andando() and Time.get_ticks_msec() - inicio < limite_ms:
		await process_frame


func rodar() -> void:
	create_timer(120).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	root.get_node("Settings").reduzir_movimento = false
	var cena: PackedScene = load("res://scenes/dev/character_lab.tscn")
	lab = cena.instantiate()
	root.add_child(lab)
	await acomodar()
	lab.ativar_caminhada(true)
	await acomodar()
	verificar(CatalogoCaminhadaV3A.preset_de(lab._aparencia) == "m_medio_medio_camiseta_curto", "lab abre no piloto masculino")
	verificar(lab._figura_caminhada != null, "figura no palco")
	verificar(lab._figura_caminhada.usa_paper(), "repouso usa paper doll")
	verificar(not lab._figura_caminhada.em_caminhada(), "parado sem pose de caminhada")
	await captura("repouso-m")

	var origem: Vector2 = lab.pe_caminhada()
	for direcao in ["direita", "esquerda", "frente", "costas"]:
		lab.andar_caminhada(direcao)
		await process_frame
		await process_frame
		verificar(lab.caminhada_andando(), direcao + " começa a andar")
		verificar(lab._figura_caminhada.em_caminhada(), direcao + " mostra passada")
		verificar(lab.pe_caminhada().distance_to(origem) > 0.4, direcao + " desloca o pé")
		await captura("andar-%s-m" % direcao)
		await esperar_chegar(4000)
		verificar(not lab.caminhada_andando(), direcao + " chega e para")
		verificar(not lab._figura_caminhada.em_caminhada(), direcao + " volta ao repouso frontal")
		origem = lab.pe_caminhada()
	await captura("chegada-m")

	lab.escolher_preset_caminhada("f")
	await acomodar()
	verificar(CatalogoCaminhadaV3A.preset_de(lab._aparencia) == "f_medio_medio_camiseta_curto", "piloto feminino")
	lab.andar_caminhada("direita")
	await process_frame
	await process_frame
	verificar(lab._figura_caminhada.em_caminhada(), "feminino anda")
	await captura("andar-direita-f")
	await esperar_chegar(4000)
	await captura("repouso-f")

	lab.definir_pausa_caminhada(true)
	var pe_pausa: Vector2 = lab.pe_caminhada()
	lab.andar_caminhada("esquerda")
	await acomodar()
	verificar(lab.pe_caminhada().distance_to(pe_pausa) < 0.05, "pausa segura o deslocamento")
	lab.definir_pausa_caminhada(false)
	await esperar_chegar(4000)

	lab.definir_reduzir_caminhada(true)
	lab.andar_caminhada("direita")
	await process_frame
	await process_frame
	verificar(lab.caminhada_andando(), "reduzir ainda desloca")
	verificar(lab.quadro_caminhada() == 0, "reduzir congela o quadro")
	await captura("reduzir-m")
	await esperar_chegar(4000)
	lab.definir_reduzir_caminhada(false)

	lab._aparencia["peca"] = "moletom"
	lab.ativar_caminhada(true)
	lab.andar_caminhada("direita")
	await acomodar()
	verificar(not lab._figura_caminhada.em_caminhada(), "moletom não ganha pose de caminhada")
	verificar(str(lab._aparencia["peca"]) == "moletom", "não troca a roupa")
	await captura("fallback-moletom")

	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		lab.escolher_preset_caminhada("m")
		await acomodar()
		var raiz_gif := ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/personagem_v3a/quadros")
		for direcao in ["direita", "esquerda", "frente", "costas"]:
			var pasta_gif := raiz_gif.path_join(direcao)
			DirAccess.make_dir_recursive_absolute(pasta_gif)
			lab.andar_caminhada(direcao)
			var indice := 0
			var inicio := Time.get_ticks_msec()
			while lab.caminhada_andando() and Time.get_ticks_msec() - inicio < 4000:
				await gravar_quadro(pasta_gif, indice)
				indice += 1
			await gravar_quadro(pasta_gif, indice)
			print("quadros gif ", direcao, "=", indice + 1)

	if falhas == 0:
		print("verificar_caminhada_v3a: 0 falhas")
	else:
		printerr("verificar_caminhada_v3a: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
