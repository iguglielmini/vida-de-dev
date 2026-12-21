extends SceneTree
## Fluxo Novo Jogo V2: nomes, etapas, fallback, animação e capturas.
## godot --headless -s tests/verificar_novo_jogo_v2.gd
## Com janela: godot -s tests/verificar_novo_jogo_v2.gd -- --capturas

var falhas := 0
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
		var pasta := "res://_arquivo_local/relatorios_validacao/novo_jogo_v21"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(pasta))
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(pasta + "/%s.png" % nome))
		root.get_texture().get_image().save_png("/tmp/novo-jogo-v2-%s.png" % nome)
		var pasta_popup := "res://_arquivo_local/relatorios_validacao/popup_notificacao"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(pasta_popup))
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(pasta_popup + "/%s.png" % nome))
		root.get_texture().get_image().save_png("/tmp/popup-notificacao-%s.png" % nome)


func _fechar_popup() -> void:
	if cena._popup == null or not cena._popup.aberto():
		return
	cena._popup.fechar()
	for i in 24:
		await process_frame
		if not cena._popup.aberto():
			return
	verificar(false, "popup não fechou")


func _sem_erro_na_vitrine() -> void:
	for rotulo in cena.find_children("*", "Label", true, false):
		var texto := str(rotulo.text)
		if texto == ValidacaoNovoJogo.MSG_NOME_DEV or texto == ValidacaoNovoJogo.MSG_NOME_PET:
			if rotulo.is_visible_in_tree() and not cena._popup.is_ancestor_of(rotulo):
				verificar(false, "mensagem de erro fora do popup: " + texto)


func _abrir() -> void:
	if cena != null and is_instance_valid(cena):
		cena.queue_free()
		await acomodar()
	cena = load("res://scenes/novo_jogo/novo_jogo.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await acomodar()


func _botao(texto: String) -> Button:
	var parcial: Button = null
	for botao in cena.find_children("*", "Button", true, false):
		if botao.text == texto:
			return botao
		if parcial == null and (botao.text.ends_with(texto) or texto in botao.text):
			parcial = botao
	return parcial


func _clicar(texto: String) -> void:
	var botao := _botao(texto)
	if botao == null:
		verificar(false, "botão ausente: " + texto)
		return
	botao.pressed.emit()


func rodar() -> void:
	create_timer(120).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	root.get_node("Settings").reduzir_movimento = false
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	await _abrir()
	verificar(cena._indice == 0, "começa no personagem")
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 0, "nome vazio bloqueia avanço")
	verificar(cena._popup.aberto(), "popup do nome do dev")
	verificar(cena._popup.titulo_atual() == ValidacaoNovoJogo.TITULO_NOME_DEV, "título Opa, Dev!")
	verificar(cena._popup.mensagem_atual() == ValidacaoNovoJogo.MSG_NOME_DEV, "mensagem do Slack")
	_sem_erro_na_vitrine()
	await captura("popup-nome-dev")
	await _fechar_popup()
	verificar(cena._etapa._campo.theme_type_variation == "CampoErro", "campo do dev destacado")
	verificar(cena.get_viewport().gui_get_focus_owner() == cena._etapa._campo, "foco volta ao nome do dev")
	verificar(cena.escolhas["personagem"]["nome"] == "", "nome vazio preservado")
	cena.escolhas["personagem"]["nome"] = "   "
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 0, "espaços bloqueiam avanço")
	verificar(cena._popup.aberto(), "popup de espaços")
	await _fechar_popup()
	cena.escolhas["personagem"]["nome"] = "Lia"
	cena._etapa._campo.text = "Lia"
	cena._etapa._mudar_nome("Lia")
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 1, "nome válido avança")
	await captura("02a-pet-cachorros")

	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 1, "pet sem nome bloqueia")
	verificar(cena._popup.aberto(), "popup do nome do pet")
	verificar(cena._popup.titulo_atual() == ValidacaoNovoJogo.TITULO_NOME_PET, "título do pet")
	verificar(cena._popup.mensagem_atual() == ValidacaoNovoJogo.MSG_NOME_PET, "mensagem do pet")
	_sem_erro_na_vitrine()
	await captura("popup-nome-pet")
	await _fechar_popup()
	verificar(cena._etapa._campo.theme_type_variation == "CampoErro", "campo do pet destacado")
	verificar(cena.escolhas["personagem"]["nome"] == "Lia", "nome do dev preservado no popup do pet")
	cena.escolhas["pet"]["nome"] = "Deploy"
	cena._etapa._mudar_nome("Deploy")
	_clicar("Gato")
	await acomodar()
	verificar(cena.escolhas["pet"]["tipo"] == "gato", "troca para gato")
	verificar(cena.escolhas["pet"]["raca"] == "laranja", "primeira raça de gato")
	verificar(cena.escolhas["pet"]["nome"] == "Deploy", "nome preservado")
	await captura("02b-pet-gatos")
	_clicar("Peixe")
	await acomodar()
	verificar(cena.escolhas["pet"]["raca"] == "peixe", "peixe")
	cena.escolhas["pet"]["nome"] = ""
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 1, "peixe sem nome bloqueia")
	verificar(cena._popup.aberto(), "popup do peixe sem nome")
	await _fechar_popup()
	cena.escolhas["pet"]["nome"] = "Nemo"
	cena._etapa._mudar_nome("Nemo")
	await captura("02c-pet-peixe")
	_clicar("Sem pet")
	await acomodar()
	verificar(cena.escolhas["pet"].is_empty(), "sem pet")
	verificar(not cena._etapa._vitrine._pet.visible, "sem pet sem textura")
	await captura("02d-sem-pet")
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 2, "sem pet avança sem nome de pet")
	await captura("03-origem")
	cena.escolhas["origem"] = ""
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 2, "origem vazia bloqueia")
	verificar(cena._popup.aberto(), "popup da origem")
	verificar(cena._popup.titulo_atual() == ValidacaoNovoJogo.TITULO_ORIGEM, "título da origem")
	verificar(cena._popup.mensagem_atual() == ValidacaoNovoJogo.MSG_ORIGEM, "mensagem da origem")
	await captura("popup-origem")
	await _fechar_popup()
	cena.escolhas["origem"] = "bootcamp"
	cena._etapa._escolher("bootcamp")
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 3, "origem válida avança")
	cena.escolhas["regiao_grupo"] = ""
	cena.escolhas["regiao_lugar"] = ""
	cena._seguinte()
	await acomodar()
	verificar(cena._indice == 3, "região vazia bloqueia")
	verificar(cena._popup.aberto(), "popup da região")
	verificar(cena._popup.titulo_atual() == ValidacaoNovoJogo.TITULO_REGIAO, "título da região")
	verificar(cena._popup.mensagem_atual() == ValidacaoNovoJogo.MSG_REGIAO, "mensagem da região")
	await captura("popup-regiao")
	await _fechar_popup()
	cena.escolhas["regiao_grupo"] = "brasil"
	cena.escolhas["regiao_lugar"] = "Paraíba"
	cena._mostrar(2)
	await acomodar()

	_clicar("Personagem")
	await acomodar()
	verificar(cena._indice == 0, "volta ao personagem")
	verificar(cena.escolhas["personagem"]["nome"] == "Lia", "nome do dev preservado")
	verificar(cena.escolhas["pet"].is_empty(), "sem pet preservado")
	cena._mostrar(0)
	await acomodar()
	await captura("01a-personagem-corpo")
	_clicar("Rosto")
	await acomodar()
	await captura("01b-personagem-rosto")
	_clicar("Roupa")
	await acomodar()
	await captura("01c-personagem-roupa")

	cena.escolhas["pet"] = {"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"}
	cena._mostrar(1)
	await acomodar()
	verificar(cena._etapa._vitrine._figura.usa_paper() or cena._etapa._vitrine.usa_pose_contato(), "prévia viva")
	verificar(cena._etapa._vitrine.retangulo_nome().size == Vector2.ZERO, "palco sem campo de nome do pet")
	verificar(cena._etapa._campo != null and cena._etapa._campo.get_parent() == cena._etapa._linha_nome, "nome do pet no painel")
	verificar(cena._etapa._vitrine.fumaca_na_caneca(), "fumaça na caneca")
	verificar(cena._etapa._vitrine.personagem_no_chao(), "pés no chão do palco")
	verificar(cena._etapa._vitrine.fumaca_atras_do_personagem(), "fumaça atrás do personagem")
	cena._etapa._vitrine.repetir_interacao()
	await acomodar()
	cena._etapa._vitrine.cancelar_animacao()
	verificar(not cena._etapa._vitrine.interagindo(), "cancelar animação")

	cena.escolhas["personagem"]["corpo"] = "gordo"
	cena._etapa._atualizar()
	await acomodar()
	verificar(not cena._etapa._vitrine.usa_pose_contato(), "gordo fica no frontal")
	verificar(cena._etapa._vitrine._figura.visible, "figura frontal no fallback")
	cena.escolhas["personagem"]["corpo"] = "medio"

	cena.escolhas["personagem"]["sexo"] = "m"
	cena.escolhas["personagem"]["corpo"] = "musculoso"
	cena.escolhas["personagem"]["altura"] = "alto"
	cena.escolhas["personagem"]["peca"] = "moletom"
	cena.escolhas["personagem"]["cabelo"] = "curto"
	cena.escolhas["personagem"]["barba"] = true
	cena.escolhas["personagem"]["barba_estilo"] = "longa"
	cena.escolhas["personagem"]["cores_personalizadas"] = []
	cena.escolhas["pet"] = {"tipo": "cachorro", "raca": "pug", "nome": "Pudim"}
	cena._mostrar(1)
	await acomodar()
	verificar(cena._etapa._vitrine.usa_pose_contato(), "piloto pug no palco")
	verificar(cena._etapa._vitrine.pet_no_chao(), "patas do pug no chão")
	cena.escolhas["pet"] = {"tipo": "cachorro", "raca": "golden", "nome": "Sol"}
	cena._etapa._atualizar()
	await acomodar()
	verificar(not cena._etapa._vitrine.usa_pose_contato(), "golden sem pose de pug")
	cena.escolhas["pet"] = {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"}
	cena._etapa._atualizar()
	await acomodar()
	verificar(cena._etapa._vitrine.aquarios_visiveis() == 1, "um aquário no piloto")
	cena.escolhas["pet"] = {"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"}
	cena.escolhas["personagem"]["corpo"] = "medio"
	cena.escolhas["personagem"]["altura"] = "medio"
	cena.escolhas["personagem"]["peca"] = "camiseta"
	cena.escolhas["personagem"]["barba"] = false
	cena.escolhas["personagem"]["barba_estilo"] = "nenhuma"

	root.get_node("Settings").reduzir_movimento = true
	cena._etapa._atualizar()
	await acomodar()
	verificar(not cena._etapa._vitrine.interagindo(), "reduzir não anima contato")
	await captura("reduzir-movimento")
	cena.escolhas["pet"]["nome"] = ""
	cena._seguinte()
	await acomodar()
	verificar(cena._popup.aberto(), "popup com reduzir movimento")
	await captura("popup-reduzir-movimento")
	await _fechar_popup()
	cena.escolhas["pet"]["nome"] = "Deploy"
	root.get_node("Settings").reduzir_movimento = false

	cena._mostrar(3)
	await acomodar()
	await captura("04-regiao")
	cena.escolhas["origem"] = "autodidata"
	cena.escolhas["regiao_lugar"] = "Paraíba"
	cena._mostrar(4)
	await acomodar()
	await captura("05-confirmar")
	cena._seguinte()
	await acomodar()
	verificar(root.get_node("Game").state != null, "confirmação válida cria partida")
	verificar(root.get_node("Game").state.nome == "Lia", "nome da partida")

	if cena != null and is_instance_valid(cena):
		cena.queue_free()
	print("Novo Jogo V2: %d falhas." % falhas)
	quit(1 if falhas > 0 else 0)
