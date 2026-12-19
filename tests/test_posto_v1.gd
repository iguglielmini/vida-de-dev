extends "res://tests/caso_de_teste.gd"
## Piloto de posto: resolvedor, camadas, quadros, cor, falta, pausa e redução.


func _preset_m() -> Dictionary:
	return PostoV1.aparencia_demo("m")


func _preset_f() -> Dictionary:
	return PostoV1.aparencia_demo("f")


func test_resolvedor_aceita_so_os_dois_presets() -> void:
	igual(PostoV1.peca_do_catalogo("social"), "camisa", "social vira camisa")
	igual(PostoV1.peca_do_catalogo("moletom"), "moletom", "moletom permanece")
	igual(PostoV1.preset_de(_preset_m()), "m", "homem médio moletom cacheado")
	igual(PostoV1.preset_de(_preset_f()), "f", "mulher média social curto")
	igual(str(PostoV1.pose("f").get("roupa", "")), "social", "manifesto usa social")
	igual(str(_preset_f().get("peca", "")), "camisa", "catálogo usa camisa")
	var outro := _preset_m()
	outro["cabelo"] = "curto"
	igual(PostoV1.preset_de(outro), "m_medio_medio_moletom", "cabelo divergente usa a geometria V2")
	outro = _preset_m()
	outro["peca"] = "camiseta"
	igual(PostoV1.preset_de(outro), "m_medio", "camiseta média masculina é o lote V2A")
	outro = _preset_m()
	outro["peca"] = "camisa"
	igual(PostoV1.preset_de(outro), "m_medio_medio_social", "roupa divergente do V1 usa V2")
	outro = _preset_m()
	outro["corpo"] = "magro"
	igual(PostoV1.preset_de(outro), "m_magro_medio_moletom", "corpo divergente usa V2")
	outro = _preset_m()
	outro["altura"] = "alto"
	igual(PostoV1.preset_de(outro), "m_medio_alto_moletom", "altura divergente usa V2")
	outro = _preset_f()
	outro["peca"] = "moletom"
	igual(PostoV1.preset_de(outro), "f_medio_medio_moletom", "não troca social por moletom")
	outro = _preset_m()
	outro["oculos"] = true
	igual(PostoV1.preset_de(outro), "m_medio_medio_moletom", "óculos entram no V2 modular")
	outro = _preset_m()
	outro["barba"] = true
	outro["barba_estilo"] = "curta"
	igual(PostoV1.preset_de(outro), "m_medio_medio_moletom", "barba entra no V2 modular")
	outro = _preset_m()
	outro["cabelo"] = "baguncado"
	igual(PostoV1.preset_de(outro), "", "cabelo sem arte continua fora")
	verdadeiro(PostoV1.pronto("m"), "arquivos do preset m")
	verdadeiro(PostoV1.pronto("f"), "arquivos do preset f")


func test_ordem_das_camadas_e_da_composicao() -> void:
	igual(PostoV1.ORDEM_CAMADAS, ["pele", "cabelo", "roupa", "calca", "calcado"], "camadas")
	igual(PostoV1.ordem_composicao(), ["mesa", "monitor", "caneca", "teclado", "mouse", "personagem", "cadeira"], "estação")
	igual(PostoV1.canvas_composicao(), Vector2i(240, 256), "área da estação")
	igual(PostoV1.canvas_personagem(), Vector2i(128, 256), "canvas corporal")
	igual(PostoV1.posicao_personagem("m"), Vector2i(52, 0), "top-left")
	igual(PostoV1.ancora_posto(), Vector2i(116, 244), "âncora do posto")
	igual(PostoV1.posicao_personagem("m") + PostoV1.ancora_pes(), PostoV1.ancora_posto(), "pés no posto")
	var mesa: Dictionary = PostoV1.mobilia()["mesa"]
	igual(Vector2i(int(mesa["tamanho"][0]), int(mesa["tamanho"][1])), Vector2i(177, 108), "mesa nativa")
	igual(int(mesa["posicao_top_left"][0]), 35, "mesa x")
	igual(int(mesa["posicao_top_left"][1]), 137, "mesa y")


func test_sprite_completo_ou_camadas_nunca_os_dois() -> void:
	var pintada := _preset_m()
	var sprite: Dictionary = PostoTrabalho.montar_personagem("m", "base", pintada)
	verdadeiro(bool(sprite["usou_sprite"]), "pintada usa o sprite")
	verdadeiro(not bool(sprite["usou_camadas"]), "pintada não empilha")
	igual((sprite["ausentes"] as Array).size(), 0, "sprite presente")
	var img_sprite: Image = sprite["imagem"]
	igual(img_sprite.get_width(), 128, "largura")
	igual(img_sprite.get_height(), 256, "altura")
	var colorida := pintada.duplicate(true)
	colorida["cores_personalizadas"] = ["pele"]
	colorida["pele"] = "5a3a24"
	var camadas: Dictionary = PostoTrabalho.montar_personagem("m", "base", colorida)
	verdadeiro(bool(camadas["usou_camadas"]), "cor usa camadas")
	verdadeiro(not bool(camadas["usou_sprite"]), "cor não desenha o sprite junto")
	var so_roupa := {"pele": true, "cabelo": false, "roupa": true, "calca": false, "calcado": false}
	var parcial: Dictionary = PostoTrabalho.montar_personagem("m", "base", pintada, so_roupa)
	verdadeiro(bool(parcial["usou_camadas"]), "camada desligada usa recorte")
	verdadeiro(not bool(parcial["usou_sprite"]), "recorte não soma o sprite")


func test_alternancia_de_quadros_segue_o_manifesto() -> void:
	igual(PostoV1.quadro_no_tempo(false, false, 0), "base", "parado")
	igual(PostoV1.quadro_no_tempo(true, true, 200), "base", "reduzir fica na base")
	igual(PostoV1.quadro_no_tempo(true, false, 0), "base", "início")
	igual(PostoV1.quadro_no_tempo(true, false, 179), "base", "ainda base")
	igual(PostoV1.quadro_no_tempo(true, false, 180), "digitar_esq", "esquerda")
	igual(PostoV1.quadro_no_tempo(true, false, 300), "base", "volta")
	igual(PostoV1.quadro_no_tempo(true, false, 450), "digitar_dir", "direita")
	igual(PostoV1.quadro_no_tempo(true, false, 570), "base", "ciclo")
	igual(PostoV1.duracao_ciclo_ms(), 570, "180+120+150+120")
	var posto := PostoTrabalho.new()
	posto.definir(_preset_m(), true)
	igual(posto.quadro_atual(), "base", "começa na base")
	posto.avancar(0.18)
	igual(posto.quadro_atual(), "digitar_esq", "avança para a esquerda")
	posto.definir_digitando(false)
	igual(posto.quadro_atual(), "base", "parar volta à base")
	posto.free()


func test_recoloracao_muda_pixel_e_pintada_conserva() -> void:
	var pintada := _preset_f()
	var original: Image = PostoTrabalho.montar_personagem("f", "base", pintada)["imagem"]
	var pedido := pintada.duplicate(true)
	pedido["cores_personalizadas"] = ["cor_roupa", "cor_cabelo", "pele", "cor_calca"]
	pedido["cor_roupa"] = "e0475a"
	pedido["cor_cabelo"] = "c9a227"
	pedido["pele"] = "5a3a24"
	pedido["cor_calca"] = "34508a"
	var pintado: Image = PostoTrabalho.montar_personagem("f", "base", pedido)["imagem"]
	verdadeiro(original.get_data() != pintado.get_data(), "recoloração altera pixels")
	var de_novo: Image = PostoTrabalho.montar_personagem("f", "base", pintada)["imagem"]
	igual(de_novo.get_data(), original.get_data(), "pintada volta ao PNG")
	var calcado := PaperDoll.carregar(PostoV1.caminho_camada("f", "base", "calcado"))
	verdadeiro(calcado.get_width() == 128, "calçado existe")
	igual(PostoV1.caminho_mascara("f", "base", "calcado"), "", "calçado sem máscara")


func test_asset_ausente_nao_cai_em_outro_preset() -> void:
	igual(PostoV1.preset_de({"sexo": "m", "corpo": "medio", "altura": "medio", "peca": "moletom", "cabelo": "cacheado"}), "m", "sem acessório")
	var faltas := PostoV1.ausentes("z")
	verdadeiro(faltas.size() > 0, "preset inexistente")
	var vazio: Dictionary = PostoTrabalho.montar_personagem("z", "base", _preset_m())
	verdadeiro((vazio["ausentes"] as Array).size() > 0, "montagem recusa preset ausente")
	verdadeiro(not bool(vazio["usou_sprite"]), "não usa sprite de outro preset")
	var figura := FiguraPersonagem.new()
	var divergente := _preset_m()
	divergente["cabelo"] = "longo"
	verdadeiro(figura.definir_posto(divergente, "base"), "cabelo longo entra no V2")
	verdadeiro(figura.em_posto(), "posto ativo no cabelo longo")
	divergente["cabelo"] = "baguncado"
	verdadeiro(not figura.definir_posto(divergente, "base"), "figura recusa cabelo sem arte")
	verdadeiro(not figura.em_posto(), "continua fora do posto")
	figura.definir(_preset_m())
	verdadeiro(figura.definir_posto(_preset_m(), "base"), "preset m entra")
	verdadeiro(figura.em_posto(), "posto ativo")
	figura.definir(_preset_m())
	verdadeiro(not figura.em_posto(), "definir volta ao frontal")
	figura.free()


func test_pausa_congela_e_reduzir_mostra_base() -> void:
	var posto := PostoTrabalho.new()
	posto.definir(_preset_m(), true)
	posto.avancar(0.18)
	igual(posto.quadro_atual(), "digitar_esq", "digitando antes da pausa")
	posto.notification(Node.NOTIFICATION_PAUSED)
	posto.avancar(0.40)
	igual(posto.quadro_atual(), "digitar_esq", "pausa congela o quadro")
	posto.notification(Node.NOTIFICATION_UNPAUSED)
	posto.reduzir_forcado = true
	posto.avancar(0.40)
	igual(posto.quadro_atual(), "base", "reduzir movimento volta à base")
	posto.reduzir_forcado = false
	posto.definir_digitando(false)
	igual(posto.quadro_atual(), "base", "parado é base")
	posto.free()
