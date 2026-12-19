extends "res://tests/caso_de_teste.gd"
## Lote V2A: oito físicos de camiseta, resolvedor conjunto e ausência de fallback.


const PRESETS_V2A: Array[String] = [
	"m_magro", "m_medio", "m_musculoso", "m_gordo",
	"f_magro", "f_medio", "f_musculoso", "f_gordo",
]


func _demo(preset: String) -> Dictionary:
	return PostoV1.aparencia_demo(preset)


func test_resolvedor_aceita_os_oito_e_conserva_o_v1() -> void:
	igual(PostoV1.id_ausencia("sem"), "nenhuma", "sem vira nenhuma")
	igual(PostoV1.preset_de(_demo("m")), "m", "V1 homem")
	igual(PostoV1.preset_de(_demo("f")), "f", "V1 mulher")
	igual(PostoV1.peca_do_catalogo("social"), "camisa", "social continua camisa")
	for preset in PRESETS_V2A:
		var dados := _demo(preset)
		igual(PostoV1.preset_de(dados), preset, "preset %s" % preset)
		igual(PostoV1.colecao_de(preset), "v2a", "coleção %s" % preset)
		verdadeiro(PostoV1.pronto(preset), "arquivos %s" % preset)
		igual(str(dados.get("peca", "")), "camiseta", "camiseta %s" % preset)
		igual(str(dados.get("altura", "")), "medio", "altura %s" % preset)
		igual(str(PostoV1.pose(preset).get("barba", "")), "sem", "manifesto sem barba")
		igual(str(PostoV1.pose(preset).get("bigode", "")), "sem", "manifesto sem bigode")
	igual(str(_demo("m_magro").get("cabelo", "")), "cacheado", "homem cacheado")
	igual(str(_demo("f_gordo").get("cabelo", "")), "curto", "mulher curto")
	igual(str(_demo("m_musculoso").get("corpo", "")), "musculoso", "físico musculoso")
	igual(str(_demo("f_magro").get("corpo", "")), "magro", "físico magro")


func test_aparencia_divergente_nao_escolhe_outro_fisico() -> void:
	var alto := _demo("m_medio")
	alto["altura"] = "alto"
	igual(PostoV1.preset_de(alto), "m_medio_alto_camiseta", "altura divergente usa V2")
	var cabelo := _demo("f_medio")
	cabelo["cabelo"] = "longo"
	igual(PostoV1.preset_de(cabelo), "f_medio_medio_camiseta", "cabelo divergente usa V2")
	var oculos := _demo("m_gordo")
	oculos["oculos"] = true
	igual(PostoV1.preset_de(oculos), "m_gordo_medio_camiseta", "óculos entram no V2")
	var barba := _demo("m_magro")
	barba["barba"] = true
	barba["barba_estilo"] = "curta"
	igual(PostoV1.preset_de(barba), "m_magro_medio_camiseta", "barba entra no V2")
	var bigode := _demo("m_medio")
	bigode["barba"] = true
	bigode["barba_estilo"] = "bigode"
	igual(PostoV1.preset_de(bigode), "m_medio_medio_camiseta", "bigode entra no V2")
	var moletom := _demo("m_magro")
	moletom["peca"] = "moletom"
	igual(PostoV1.preset_de(moletom), "m_magro_medio_moletom", "moletom magro usa V2")
	var social := _demo("f_musculoso")
	social["peca"] = "camisa"
	igual(PostoV1.preset_de(social), "f_musculoso_medio_social", "social musculosa usa V2")
	var figura := FiguraPersonagem.new()
	verdadeiro(figura.definir_posto(alto, "base"), "figura aceita altura V2")
	verdadeiro(figura.em_posto(), "posto ativo na altura V2")
	var desconhecido := _demo("m_medio")
	desconhecido["cabelo"] = "baguncado"
	verdadeiro(not figura.definir_posto(desconhecido, "base"), "figura recusa cabelo sem arte")
	verdadeiro(not figura.em_posto(), "continua frontal")
	verdadeiro(figura.definir_posto(_demo("f_gordo"), "base"), "gorda entra")
	verdadeiro(figura.em_posto(), "posto ativo")
	figura.free()


func test_caminhos_v2a_e_mobilia_v1() -> void:
	igual(PostoV1.ORDEM_CAMADAS, ["pele", "cabelo", "roupa", "calca", "calcado"], "camadas")
	igual(PostoV1.ordem_composicao(), ["mesa", "monitor", "caneca", "teclado", "mouse", "personagem", "cadeira"], "estação")
	igual(PostoV1.canvas_composicao(), Vector2i(240, 256), "área")
	igual(PostoV1.posicao_personagem("m_magro"), Vector2i(52, 0), "top-left V2A")
	igual(PostoV1.posicao_personagem("m_magro") + PostoV1.ancora_pes(), PostoV1.ancora_posto(), "pés")
	for preset in PRESETS_V2A:
		var sprite := PostoV1.caminho_sprite(preset, "base")
		verdadeiro(sprite.begins_with("posto_v2a/"), "sprite na raiz V2A %s" % preset)
		verdadeiro(not sprite.begins_with("posto_v1/"), "sprite não usa V1 %s" % preset)
		verdadeiro(FileAccess.file_exists(CatalogoPaper.caminho(sprite)), "arquivo %s" % sprite)
		igual(PostoV1.caminho_mascara(preset, "base", "calcado"), "", "calçado sem mapa")
	var mesa := PostoV1.caminho_mobilia("mesa")
	igual(mesa, "posto_v1/mobilia/mesa.png", "mobília continua no V1")
	verdadeiro(not FileAccess.file_exists(CatalogoPaper.caminho("posto_v2a/mobilia/mesa.png")), "sem mobília duplicada")
	igual(str(PostoV1.manifesto_v2a().get("mobilia_raiz", "")), "res://assets/art/personagem/paper/posto_v1/", "raiz da mobília")


func test_cada_fisico_monta_sprite_ou_camadas() -> void:
	for preset in PRESETS_V2A:
		var pintada := _demo(preset)
		var sprite: Dictionary = PostoTrabalho.montar_personagem(preset, "base", pintada)
		verdadeiro(bool(sprite["usou_sprite"]), "pintada %s" % preset)
		verdadeiro(not bool(sprite["usou_camadas"]), "sem empilhar %s" % preset)
		igual((sprite["ausentes"] as Array).size(), 0, "presente %s" % preset)
		var img: Image = sprite["imagem"]
		igual(img.get_width(), 128, "largura %s" % preset)
		igual(img.get_height(), 256, "altura %s" % preset)
		var colorida := pintada.duplicate(true)
		colorida["cores_personalizadas"] = ["pele", "cor_cabelo", "cor_roupa", "cor_calca"]
		colorida["pele"] = "5a3a24"
		colorida["cor_cabelo"] = "c9a227"
		colorida["cor_roupa"] = "e0475a"
		colorida["cor_calca"] = "34508a"
		var camadas: Dictionary = PostoTrabalho.montar_personagem(preset, "base", colorida)
		verdadeiro(bool(camadas["usou_camadas"]), "cor usa camadas %s" % preset)
		verdadeiro(not bool(camadas["usou_sprite"]), "cor sem sprite %s" % preset)
		var original: Image = sprite["imagem"]
		var pintado: Image = camadas["imagem"]
		verdadeiro(original.get_data() != pintado.get_data(), "recoloração %s" % preset)
	var so_roupa := {"pele": true, "cabelo": false, "roupa": true, "calca": false, "calcado": false}
	var parcial: Dictionary = PostoTrabalho.montar_personagem("f_medio", "base", _demo("f_medio"), so_roupa)
	verdadeiro(bool(parcial["usou_camadas"]), "camada desligada")
	verdadeiro(not bool(parcial["usou_sprite"]), "recorte sem sprite")
	var vazio: Dictionary = PostoTrabalho.montar_personagem("m_alto", "base", _demo("m_medio"))
	verdadeiro((vazio["ausentes"] as Array).size() > 0, "preset inexistente")
	verdadeiro(not bool(vazio["usou_sprite"]), "não cai em outro físico")


func test_digitacao_pausa_e_reduzir_no_v2a() -> void:
	igual(PostoV1.quadro_no_tempo(true, false, 180), "digitar_esq", "esquerda")
	igual(PostoV1.duracao_ciclo_ms(), 570, "ciclo")
	var posto := PostoTrabalho.new()
	verdadeiro(posto.definir(_demo("m_gordo"), true), "gordo entra")
	igual(posto.preset_atual(), "m_gordo", "preset gordo")
	igual(posto.quadro_atual(), "base", "começa na base")
	posto.avancar(0.18)
	igual(posto.quadro_atual(), "digitar_esq", "avança")
	posto.notification(Node.NOTIFICATION_PAUSED)
	posto.avancar(0.40)
	igual(posto.quadro_atual(), "digitar_esq", "pausa congela")
	posto.notification(Node.NOTIFICATION_UNPAUSED)
	posto.reduzir_forcado = true
	posto.avancar(0.40)
	igual(posto.quadro_atual(), "base", "reduzir volta à base")
	posto.reduzir_forcado = false
	posto.definir_digitando(false)
	igual(posto.quadro_atual(), "base", "parado é base")
	posto.free()
	var v1 := PostoTrabalho.new()
	verdadeiro(v1.definir(_demo("m"), true), "V1 continua")
	igual(v1.preset_atual(), "m", "preset V1")
	v1.free()
