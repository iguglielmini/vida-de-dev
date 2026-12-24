extends SceneTree
## Integração visual candidata das moradias V1.
## godot --headless -s tests/verificar_moradias_v1.gd
## Com janela: godot -s tests/verificar_moradias_v1.gd -- --capturas

var falhas := 0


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
		var pasta := "res://_arquivo_local/relatorios_validacao/moradias_v1"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(pasta))
		var img := root.get_texture().get_image()
		img.save_png(ProjectSettings.globalize_path(pasta + "/%s.png" % nome))
		img.save_png("/tmp/moradias-v1-%s.png" % nome)


func gravar_quadro(pasta: String, nome: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(pasta.path_join(nome + ".png"))


func rodar() -> void:
	create_timer(60).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	var game := root.get_node("Game")
	game.state = Simulation.nova_partida({
		"semente": 7,
		"regiao_grupo": "brasil",
		"regiao_lugar": "Paraíba",
		"pet": {"tipo": "cachorro", "raca": "pug", "nome": "Pug"},
	})
	game.rodando = false
	root.get_node("Settings").reduzir_movimento = true

	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	await acomodar()
	var quarto: Control = casa.get_node("%Quarto")
	var moradores: Control = casa.get_node("%Moradores")
	verificar(quarto != null, "casa usa compositor")
	verificar(quarto.moradia == "quitinete", "casa continua quitinete")
	verificar(quarto.regiao_atual() == "paraiba", "janela da Paraíba")
	verificar(quarto.periodo_atual() == "manha", "07:00 é manhã")
	verificar(moradores._figura != null, "personagem paper doll")
	verificar(moradores._pet != null, "pet na casa")
	verificar(casa.get_node_or_null("Palco/Quarto") != null, "quarto presente")
	await captura("casa-quitinete-inicial-paraiba-manha")
	game.state.minuto = 12 * 60
	game.tempo_mudou.emit(game.state)
	await acomodar()
	verificar(quarto.periodo_atual() == "dia", "meio-dia")
	await captura("casa-quitinete-inicial-paraiba-dia")
	game.state.regiao_lugar = "Rio de Janeiro"
	game.tempo_mudou.emit(game.state)
	await acomodar()
	verificar(quarto.regiao_atual() == "", "rio não vira outra região")
	await captura("casa-quitinete-rio-fallback")
	casa.queue_free()
	await acomodar()

	game.state.regiao_lugar = "Paraíba"
	game.state.minuto = 12 * 60
	var lab: Control = load("res://scenes/dev/laboratorio_moradias.tscn").instantiate()
	root.add_child(lab)
	await acomodar()
	lab._trocar_regiao("brasil", "Paraíba")
	lab._minuto = 12 * 60
	lab._layout = CatalogoMoradiasV1.layout_inicial()
	lab._pet = "pug"
	lab._aplicar()
	lab.ocultar_controles()
	await acomodar()
	verificar(lab.get_node("Palco/Compositor") != null, "lab compositor")
	verificar(lab.get_node("Palco/Moradores") != null, "lab moradores")
	verificar(lab._compositor.regiao_atual() == "paraiba", "lab usa Paraíba")
	await captura("lab-quitinete-inicial")

	lab._trocar_moradia("apartamento")
	lab._layout = CatalogoMoradiasV1.layout_melhorado()
	lab._aplicar()
	lab.ocultar_controles()
	await captura("lab-apartamento-melhorada")

	lab._trocar_moradia("casa")
	lab._aplicar()
	lab.ocultar_controles()
	await captura("lab-casa-melhorada")

	lab._trocar_moradia("quitinete")
	lab._layout = CatalogoMoradiasV1.layout_melhorado()
	lab._minuto = 12 * 60
	lab._aplicar()
	lab.ocultar_controles()
	await captura("lab-quitinete-melhorada")

	lab._layout = CatalogoMoradiasV1.layout_inicial()
	for periodo in [["manha", 7 * 60 + 30], ["dia", 12 * 60], ["tarde", 17 * 60 + 30], ["noite", 21 * 60]]:
		lab._minuto = int(periodo[1])
		lab._aplicar()
		lab.ocultar_controles()
		await captura("lab-quitinete-" + str(periodo[0]))

	lab._minuto = 12 * 60
	lab._layout = CatalogoMoradiasV1.layout_inicial()
	lab._layout["cama"] = 4
	lab._aplicar()
	lab.ocultar_controles()
	await captura("lab-quitinete-cama-premium")

	lab._layout["computador"] = 4
	lab._layout["geladeira"] = 4
	lab._layout["cadeira"] = 4
	lab._aplicar()
	lab.ocultar_controles()
	await captura("lab-quitinete-niveis-altos")

	lab._trocar_regiao("brasil", "São Paulo")
	lab._aplicar()
	lab.ocultar_controles()
	await captura("lab-quitinete-sao-paulo")

	lab._trocar_regiao("brasil", "Amazonas")
	lab._aplicar()
	lab.ocultar_controles()
	await captura("lab-quitinete-amazonas")

	lab._trocar_regiao("brasil", "Rio de Janeiro")
	lab._aplicar()
	verificar(lab._compositor.regiao_atual() == "", "lab rio sem paisagem inventada")
	lab.ocultar_controles()
	await captura("lab-quitinete-rio-fallback")

	lab._trocar_regiao("brasil", "Paraíba")
	lab._layout = CatalogoMoradiasV1.layout_inicial()
	lab._ancoras = true
	lab._circulacao = true
	lab._aplicar()
	lab.ocultar_controles()
	await captura("lab-quitinete-ancoras")

	lab._ancoras = false
	lab._circulacao = false
	lab._mostrar_piloto = true
	lab._acao_piloto = "ociosidade"
	lab._quadro_piloto = 0
	lab._aplicar()
	lab.ocultar_controles()
	await captura("lab-piloto-ociosidade")

	lab._pet = ""
	lab._mostrar_piloto = false
	lab._aplicar()
	verificar(lab._moradores._pet == null, "sem pet não instancia compositor")
	await captura("lab-sem-pet")

	lab._pet = "peixe"
	lab._aplicar()
	verificar(lab._moradores._tipo_pet == "peixe", "peixe no lab")
	await captura("lab-peixe")

	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		var pasta_gif := ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/moradias_v1/quadros")
		DirAccess.make_dir_recursive_absolute(pasta_gif)
		lab._trocar_regiao("brasil", "Paraíba")
		lab._layout = CatalogoMoradiasV1.layout_inicial()
		lab._minuto = 12 * 60
		lab._mostrar_piloto = true
		lab._reduzir = false
		lab._pet = "pug"
		for acao in ["ociosidade", "andar_direita", "andar_frente"]:
			lab._acao_piloto = acao
			for q in 4:
				lab._quadro_piloto = q
				lab._aplicar()
				lab.ocultar_controles()
				await acomodar()
				await gravar_quadro(pasta_gif, "%s_%02d" % [acao, q])
		lab._mostrar_piloto = false
		for i in 3:
			lab._layout["porta"] = i
			lab._aplicar()
			lab.ocultar_controles()
			await acomodar()
			await gravar_quadro(pasta_gif, "porta_%02d" % i)

	lab.queue_free()
	print("Moradias V1: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
