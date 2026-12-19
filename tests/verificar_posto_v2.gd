extends SceneTree
## Capturas do Posto V2 e dos cabelos frontais. Com janela: -- --capturas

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
		root.get_texture().get_image().save_png("/tmp/posto-v2-%s.png" % nome)


func captura_figura(aparencia: Dictionary, nome: String, posto: bool = false) -> Image:
	var vp := SubViewport.new()
	vp.size = Vector2i(240, 256) if posto else Vector2i(128, 256)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var imagem := Image.new()
	if posto:
		var estacao := PostoTrabalho.new()
		vp.add_child(estacao)
		await acomodar()
		estacao.definir(aparencia, false)
		await acomodar()
		if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			imagem = vp.get_texture().get_image()
			imagem.save_png("/tmp/posto-v2-%s.png" % nome)
	else:
		var figura := FiguraPersonagem.new()
		vp.add_child(figura)
		await acomodar()
		figura.definir(aparencia)
		await acomodar()
		if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			imagem = vp.get_texture().get_image()
			imagem.save_png("/tmp/posto-v2-%s.png" % nome)
	vp.queue_free()
	await process_frame
	return imagem


func _aparencia(sexo: String, corpo: String, altura: String, peca: String, cabelo: String) -> Dictionary:
	return {
		"sexo": sexo, "corpo": corpo, "altura": altura, "peca": peca, "cabelo": cabelo,
		"oculos": false, "barba": false, "barba_estilo": "nenhuma",
		"pele": "f2b48a", "cor_cabelo": "3b2418", "cor_roupa": "e0475a", "cor_calca": "34508a",
		"cores_personalizadas": [],
	}


func rodar() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	root.get_node("Settings").reduzir_movimento = true
	var cena: PackedScene = load("res://scenes/dev/character_lab.tscn")
	lab = cena.instantiate()
	root.add_child(lab)
	await acomodar()
	lab.ativar_posto(true)
	lab.escolher_preset_posto("m")
	verificar(lab._posto.preset_atual() == "m", "legado V1 no laboratório")
	lab._aparencia["cabelo"] = "longo"
	lab._atualizar()
	await captura("lab-v1-longo")
	verificar(lab._posto.preset_atual() == "m_medio_medio_moletom", "longo no V1 vira V2 modular")
	lab._aparencia["cabelo"] = "baguncado"
	lab._atualizar()
	verificar(lab._posto.preset_atual() == "", "cabelo sem arte não troca de preset")
	lab.escolher_preset_posto("m_medio")
	verificar(lab._posto.preset_atual() == "m_medio", "legado V2A continua")
	lab.visible = false
	for sexo in ["m", "f"]:
		for cabelo in ["longo", "cacheado"]:
			var frente := _aparencia(sexo, "medio", "medio", "camiseta", cabelo)
			await captura_figura(frente, "frente-%s-%s" % [sexo, cabelo], false)
			var costas := frente.duplicate(true)
			await captura_figura(costas, "costas-%s-%s" % [sexo, cabelo], true)
			verificar(PostoV1.preset_de(costas) != "", "costas %s %s" % [sexo, cabelo])
	for fisico in ["magro", "medio", "musculoso", "gordo"]:
		await captura_figura(_aparencia("m", fisico, "medio", "camiseta", "cacheado"), "fisico-m-%s" % fisico, true)
		await captura_figura(_aparencia("f", fisico, "medio", "camiseta", "curto"), "fisico-f-%s" % fisico, true)
	for altura in ["baixo", "medio", "alto"]:
		await captura_figura(_aparencia("f", "medio", altura, "moletom", "longo"), "altura-f-%s" % altura, true)
	for peca in ["camiseta", "moletom", "camisa"]:
		await captura_figura(_aparencia("m", "gordo", "alto", peca, "curto"), "roupa-m-%s" % peca, true)
	var barba := _aparencia("m", "medio", "medio", "camisa", "longo")
	barba["barba"] = true
	barba["barba_estilo"] = "longa"
	barba["oculos"] = true
	await captura_figura(barba, "acessorios-m", true)
	var cor := _aparencia("f", "musculoso", "baixo", "camiseta", "cacheado")
	cor["cores_personalizadas"] = ["pele", "cor_cabelo", "cor_roupa", "cor_calca"]
	cor["pele"] = "5a3a24"
	cor["cor_cabelo"] = "c9a227"
	cor["cor_roupa"] = "3d8b6e"
	cor["cor_calca"] = "34508a"
	await captura_figura(cor, "cores-f", true)
	root.get_node("Settings").reduzir_movimento = false
	var posto := PostoTrabalho.new()
	root.add_child(posto)
	posto.definir(_aparencia("m", "magro", "alto", "moletom", "cacheado"), true)
	posto.set_process(false)
	posto.avancar(0.18)
	verificar(posto.quadro_atual() == "digitar_esq", "digitação V2")
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/posto-v2-digitando.png")
	posto.queue_free()
	await _capturar_digitacao()
	if falhas == 0:
		print("verificar_posto_v2: ok")
	quit(1 if falhas > 0 else 0)


func _capturar_digitacao() -> void:
	if not OS.get_cmdline_user_args().has("--capturas") or DisplayServer.get_name() == "headless":
		return
	var vp := SubViewport.new()
	vp.size = Vector2i(240, 256)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var posto := PostoTrabalho.new()
	vp.add_child(posto)
	await acomodar()
	posto.set_process(false)
	posto.definir(_aparencia("m", "magro", "alto", "moletom", "cacheado"), true)
	var passos := [0.0, 0.18, 0.12, 0.15, 0.12]
	var quadros := ["base", "digitar_esq", "base", "digitar_dir", "base"]
	for i in passos.size():
		if passos[i] > 0.0:
			posto.avancar(passos[i])
		await process_frame
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png("/tmp/posto-v2-digitacao-%d.png" % i)
		verificar(posto.quadro_atual() == quadros[i], "quadro da digitação %d" % i)
	vp.queue_free()
	await acomodar()
