extends "res://tests/caso_de_teste.gd"
## Posto V2: 72 geometrias, legado intacto, modular e fallback.


const SEXOS: Array[String] = ["m", "f"]
const FISICOS: Array[String] = ["magro", "medio", "musculoso", "gordo"]
const ALTURAS: Array[String] = ["baixo", "medio", "alto"]
const PECAS: Array[String] = ["camiseta", "moletom", "camisa"]
const CABELOS: Array[String] = ["careca", "curto", "longo", "cacheado"]


func _base(sexo: String, corpo: String, altura: String, peca: String, cabelo: String) -> Dictionary:
	return {
		"sexo": sexo,
		"corpo": corpo,
		"altura": altura,
		"peca": peca,
		"cabelo": cabelo,
		"oculos": false,
		"barba": false,
		"barba_estilo": "nenhuma",
	}


func test_legado_continua_nos_dez_defaults() -> void:
	igual(PostoV1.preset_de(PostoV1.aparencia_demo("m")), "m", "V1 homem")
	igual(PostoV1.preset_de(PostoV1.aparencia_demo("f")), "f", "V1 mulher")
	for preset in ["m_magro", "m_medio", "m_musculoso", "m_gordo", "f_magro", "f_medio", "f_musculoso", "f_gordo"]:
		igual(PostoV1.preset_de(PostoV1.aparencia_demo(preset)), preset, "V2A %s" % preset)
		igual(PostoV1.colecao_de(preset), "v2a", "coleção V2A")
	var pintada_v1: Dictionary = PostoTrabalho.montar_personagem("m", "base", PostoV1.aparencia_demo("m"))
	var sprite_v1 := PaperDoll.carregar(PostoV1.caminho_sprite("m", "base"))
	igual((pintada_v1["imagem"] as Image).get_data(), sprite_v1.get_data(), "V1 pintada idêntica")
	var pintada_v2a: Dictionary = PostoTrabalho.montar_personagem("f_gordo", "base", PostoV1.aparencia_demo("f_gordo"))
	var sprite_v2a := PaperDoll.carregar(PostoV1.caminho_sprite("f_gordo", "base"))
	igual((pintada_v2a["imagem"] as Image).get_data(), sprite_v2a.get_data(), "V2A pintada idêntica")


func test_setenta_e_duas_geometrias_resolvem() -> void:
	var vistas := {}
	for sexo in SEXOS:
		for fisico in FISICOS:
			for altura in ALTURAS:
				for peca in PECAS:
					var cabelo := "cacheado" if sexo == "m" else "curto"
					var dados := _base(sexo, fisico, altura, peca, cabelo)
					var preset := PostoV1.preset_de(dados)
					verdadeiro(preset != "", "preset %s %s %s %s" % [sexo, fisico, altura, peca])
					verdadeiro(PostoV1.pronto(preset), "arquivos %s" % preset)
					vistas[preset] = true
					igual(PostoV1.posicao_personagem(preset), Vector2i(52, 0), "top-left %s" % preset)
	igual(vistas.size() >= 72, true, "pelo menos 72 ids, com os 10 legados no default")
	igual(PostoV1.poses_v2().size(), 72, "manifesto V2 tem 72 poses")


func test_modular_cabelo_e_acessorio() -> void:
	var longo := PostoV1.aparencia_demo("m")
	longo["cabelo"] = "longo"
	igual(PostoV1.preset_de(longo), "m_medio_medio_moletom", "longo no moletom V1")
	verdadeiro(PostoV1.usa_modular("m_medio_medio_moletom", longo), "longo é modular")
	var montado: Dictionary = PostoTrabalho.montar_personagem("m_medio_medio_moletom", "base", longo)
	igual((montado["ausentes"] as Array).size(), 0, "longo monta")
	verdadeiro(bool(montado["usou_camadas"]), "modular usa camadas")
	verdadeiro(not bool(montado["usou_sprite"]), "modular sem sprite completo")
	var oculos := PostoV1.aparencia_demo("f_medio")
	oculos["oculos"] = true
	igual(PostoV1.preset_de(oculos), "f_medio_medio_camiseta", "óculos femininos")
	var com_oculos: Dictionary = PostoTrabalho.montar_personagem("f_medio_medio_camiseta", "base", oculos)
	igual((com_oculos["ausentes"] as Array).size(), 0, "óculos montam")
	var longa := PostoV1.aparencia_demo("m_gordo")
	longa["barba"] = true
	longa["barba_estilo"] = "longa"
	var barba: Dictionary = PostoTrabalho.montar_personagem(PostoV1.preset_de(longa), "base", longa)
	igual((barba["ausentes"] as Array).size(), 0, "barba longa monta")
	var careca := _base("f", "magro", "baixo", "camisa", "raspado")
	igual(PostoV1.preset_de(careca), "f_magro_baixo_social", "raspado vira careca")
	var mulher_barba := _base("f", "medio", "medio", "camiseta", "curto")
	mulher_barba["barba"] = true
	mulher_barba["barba_estilo"] = "curta"
	igual(PostoV1.preset_de(mulher_barba), "", "barba feminina sem arte")
	var cavanhaque := PostoV1.aparencia_demo("m")
	cavanhaque["barba"] = true
	cavanhaque["barba_estilo"] = "cavanhaque"
	igual(PostoV1.preset_de(cavanhaque), "", "cavanhaque sem arte")
	igual(PostoV1.preset_de(_base("m", "medio", "medio", "camiseta", "baguncado")), "", "baguncado fora")


func test_default_v2_pintada_e_digitacao() -> void:
	var dados := _base("m", "magro", "baixo", "moletom", "cacheado")
	var preset := PostoV1.preset_de(dados)
	igual(preset, "m_magro_baixo_moletom", "geometria nova")
	igual(PostoV1.colecao_de(preset), "v2", "coleção V2")
	verdadeiro(not PostoV1.usa_modular(preset, dados), "default não é modular")
	var pintada: Dictionary = PostoTrabalho.montar_personagem(preset, "base", dados)
	verdadeiro(bool(pintada["usou_sprite"]), "pintada usa sprite")
	igual((pintada["ausentes"] as Array).size(), 0, "default presente")
	var posto := PostoTrabalho.new()
	verdadeiro(posto.definir(dados, true), "posto V2 entra")
	igual(posto.quadro_atual(), "base", "começa na base")
	posto.avancar(0.18)
	igual(posto.quadro_atual(), "digitar_esq", "digitação V2")
	posto.reduzir_forcado = true
	posto.avancar(0.40)
	igual(posto.quadro_atual(), "base", "reduzir volta à base")
	posto.free()
	igual(PostoV1.caminho_mobilia("mesa"), "posto_v1/mobilia/mesa.png", "mobília V1")
	verdadeiro(PostoV1.caminho_sprite(preset, "base").begins_with("posto_v2/"), "sprite novo na raiz V2")
	verdadeiro(PostoV1.caminho_pele_sem_cabeca("m_medio_medio_camiseta", "base").begins_with("posto_v2/"), "pele sem cabeça sempre no V2")
