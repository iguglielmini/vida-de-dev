extends "res://tests/caso_de_teste.gd"
## Prova a arquitetura do paper doll sem arte de personagem.


func test_canvas_e_pes() -> void:
	igual(ContratoPersonagem.largura(), 128, "largura")
	igual(ContratoPersonagem.altura(), 256, "altura")
	igual(ContratoPersonagem.pes(), Vector2i(64, 244), "pés")


func test_caminhos_obrigatorios_sao_unicos() -> void:
	var vistos := {}
	for relativo in ContratoPersonagem.obrigatorios():
		verdadeiro(not vistos.has(relativo), str(relativo))
		vistos[relativo] = true
	igual(vistos.size(), 26, "conjunto da prova")


func test_prova_aguarda_os_pngs() -> void:
	verdadeiro(not CatalogoPaper.prova_pronta(), "ainda sem arte")
	igual(CatalogoPaper.ausentes().size(), 26, "nenhum obrigatório presente")
	igual(CatalogoPaper.opcoes_peca("m", "medio", "medio").size(), 0, "sem peça falsa")
	igual(CatalogoPaper.opcoes_cabelo("f").size(), 1, "careca é ausência")


func test_ids_nao_compartilham_arquivo() -> void:
	var longo := CatalogoPaper.cabelo_frente("m", "longo")
	var curto := CatalogoPaper.cabelo_frente("m", "curto")
	var cacheado := CatalogoPaper.cabelo_frente("f", "cacheado")
	verdadeiro(longo != curto and curto != cacheado, "cabelos")
	igual(CatalogoPaper.cabelo_frente("m", "careca"), "", "careca")
	igual(CatalogoPaper.cabelo_tras("f", "careca"), "", "careca atrás")
	igual(CatalogoPaper.oculos(false), "", "sem óculos")
	igual(CatalogoPaper.barba("f", true), "", "barba feminina")
	igual(CatalogoPaper.barba("m", false), "", "sem barba")
	var magro := CatalogoPaper.corpo("m", "magro", "medio")
	var medio := CatalogoPaper.corpo("m", "medio", "medio")
	verdadeiro(magro != medio, "corpos")
	verdadeiro(not CatalogoPaper.existe(magro), "magro sem fallback")


func test_cabelo_ausente_nao_usa_outro() -> void:
	var aparencia := {
		"sexo": "m", "corpo": "medio", "altura": "medio",
		"cabelo": "longo", "peca": "camiseta", "oculos": true, "barba": true,
	}
	var resultado: Dictionary = PaperDoll.montar(aparencia)
	var ausentes: Array = resultado["ausentes"]
	var usados: Array = resultado["usados"]
	verdadeiro(ausentes.has("cabelos/frente/m_longo.png"), "longo pedido")
	verdadeiro(ausentes.has("roupas/camiseta_m_medio_medio.png"), "camiseta pedida")
	verdadeiro(ausentes.has("acessorios/oculos.png"), "óculos pedido")
	verdadeiro(ausentes.has("barbas/m_curta.png"), "barba pedida")
	verdadeiro(not usados.has("cabelos/frente/m_curto.png"), "não cai no curto")
	verdadeiro(not usados.has("roupas/moletom_m_medio_medio.png"), "não cai no moletom")


func test_pes_fixos_e_cabeca_sobe() -> void:
	var baixo: Dictionary = ContratoPersonagem.ancoras("m", "medio", "baixo")
	var alto: Dictionary = ContratoPersonagem.ancoras("f", "gordo", "alto")
	igual(baixo["pes"], alto["pes"], "pés")
	var cabeca_baixo: Vector2i = baixo["cabeca"]
	var cabeca_media: Vector2i = ContratoPersonagem.ancoras("m", "medio", "medio")["cabeca"]
	var cabeca_alta: Vector2i = ContratoPersonagem.ancoras("m", "medio", "alto")["cabeca"]
	verdadeiro(cabeca_alta.y < cabeca_media.y and cabeca_media.y < cabeca_baixo.y, "altura")
	var magro: Vector2i = ContratoPersonagem.ancoras("m", "magro", "medio")["ombro_direito"]
	var gordo: Vector2i = ContratoPersonagem.ancoras("m", "gordo", "medio")["ombro_direito"]
	verdadeiro(gordo.x > magro.x, "ombro do gordo")


func test_ancoras_cabem_no_canvas() -> void:
	for sexo in ["m", "f"]:
		for corpo in ["magro", "medio", "musculoso", "gordo"]:
			for altura_id in ["baixo", "medio", "alto"]:
				var mapa: Dictionary = ContratoPersonagem.ancoras(sexo, corpo, altura_id)
				for chave in mapa:
					var ponto: Vector2i = mapa[chave]
					verdadeiro(ponto.x >= 0 and ponto.x < ContratoPersonagem.largura(), chave)
					verdadeiro(ponto.y >= 0 and ponto.y < ContratoPersonagem.altura(), chave)


func test_oculos_cobre_o_cabelo_e_tamanho_errado_fica_de_fora() -> void:
	var ordem: Array = ContratoPersonagem.ordem()
	verdadeiro(ordem.find("cabelo_tras") < ordem.find("corpo"), "cabelo atrás")
	verdadeiro(ordem.find("cabelo_frente") < ordem.find("oculos"), "óculos na frente")
	var w := ContratoPersonagem.largura()
	var h := ContratoPersonagem.altura()
	var cabelo := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var oculos := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	cabelo.set_pixel(8, 8, Color(1, 0, 0, 1))
	oculos.set_pixel(8, 8, Color(0, 1, 0, 1))
	var junto := PaperDoll.compor({"cabelo_frente": cabelo, "oculos": oculos})
	var pixel := junto.get_pixel(8, 8)
	verdadeiro(pixel.g > pixel.r, "óculos cobre")
	var outro := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	outro.set_pixel(20, 20, Color(0, 0, 1, 1))
	var troca := PaperDoll.compor({"cabelo_frente": outro})
	verdadeiro(junto.get_pixel(8, 8) != troca.get_pixel(8, 8), "cabelos diferentes")
	var miudo := Image.create_empty(2, 2, false, Image.FORMAT_RGBA8)
	miudo.fill(Color(0, 1, 0, 1))
	var sem := PaperDoll.compor({"roupa": miudo})
	verdadeiro(sem.get_pixel(0, 0).a == 0.0, "não estica PNG")


func test_laboratorio_compila() -> void:
	var script: GDScript = load("res://scenes/dev/character_lab.gd")
	verdadeiro(script != null and script.can_instantiate(), "Character Lab")


func test_template_segue_o_canvas() -> void:
	var textura: Texture2D = load("res://assets/art/personagem/paper/template_medio.png")
	var img := textura.get_image()
	igual(img.get_width(), ContratoPersonagem.largura(), "template largura")
	igual(img.get_height(), ContratoPersonagem.altura(), "template altura")
