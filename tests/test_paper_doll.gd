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
	igual(vistos.size(), 27, "conjunto da prova")


func test_prova_aguarda_os_pngs() -> void:
	verdadeiro(not CatalogoPaper.prova_pronta(), "ainda incompleta")
	igual(CatalogoPaper.ausentes().size(), 24, "falta o restante")
	verdadeiro(CatalogoPaper.existe("cabelos/frente/m_curto.png"), "curto chegou")
	var pecas: Array = CatalogoPaper.opcoes_peca("m", "medio", "medio")
	igual(pecas.size(), 3, "as três peças aparecem")
	verdadeiro(not bool(pecas[0][2]), "camiseta sem arquivo não fica disponível")
	var feminino: Array = CatalogoPaper.opcoes_cabelo("f")
	igual(feminino.size(), 4, "os quatro cortes aparecem")
	verdadeiro(bool(feminino[0][2]), "careca é ausência válida")
	verdadeiro(not bool(feminino[1][2]), "curto feminino falta")
	verdadeiro(bool(CatalogoPaper.opcoes_cabelo("m")[1][2]), "curto masculino existe")


func test_combinacao_pede_so_o_que_falta() -> void:
	var base := Catalogo.personagem_padrao()
	verdadeiro(not CatalogoPaper.combinacao_pronta(base), "o padrão ainda não fecha")
	var faltas := CatalogoPaper.faltas_da_combinacao(base)
	verdadeiro(faltas.has("corpos/m_medio_medio.png"), "pede o corpo")
	verdadeiro(faltas.has("roupas/moletom_m_medio_medio.png"), "pede a roupa")
	verdadeiro(faltas.has("calcas/m_medio_medio.png"), "pede a calça")
	verdadeiro(faltas.has("calcados/m_medio_medio.png"), "pede o calçado")
	verdadeiro(not faltas.has("cabecas/m.png"), "a cabeça já existe")
	verdadeiro(faltas.has("corte baguncado"), "corte antigo não vira arquivo inventado")
	verdadeiro(not faltas.has("cabelos/frente/m_baguncado.png"), "sem caminho falso")
	var careca := base.duplicate()
	careca["cabelo"] = "careca"
	verdadeiro(not CatalogoPaper.faltas_da_combinacao(careca).has("cabelos/frente/m_careca.png"), "careca não pede arquivo")
	var curto := base.duplicate()
	curto["cabelo"] = "curto"
	verdadeiro(not CatalogoPaper.faltas_da_combinacao(curto).has("cabelos/frente/m_curto.png"), "curto já existe")
	var com_oculos := curto.duplicate()
	com_oculos["oculos"] = true
	verdadeiro(CatalogoPaper.faltas_da_combinacao(com_oculos).has("acessorios/oculos.png"), "óculos ligado entra na conta")
	verdadeiro(not CatalogoPaper.opcoes_corpo("m", "medio")[1][2], "médio sem corpo fica indisponível")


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


func test_recolor_do_cabelo_curto() -> void:
	var base := {
		"sexo": "m", "corpo": "medio", "altura": "medio", "cabelo": "curto",
		"peca": "camiseta", "oculos": false, "barba": false, "cor_cabelo": "3b2418",
	}
	var escuro: Dictionary = PaperDoll.montar(base)
	var preto: Dictionary = PaperDoll.montar(base.merged({"cor_cabelo": "1a1423"}, true))
	var loiro: Dictionary = PaperDoll.montar(base.merged({"cor_cabelo": "e8c060"}, true))
	var ruivo: Dictionary = PaperDoll.montar(base.merged({"cor_cabelo": "c0652a"}, true))
	var grisalho: Dictionary = PaperDoll.montar(base.merged({"cor_cabelo": "a8a8bc"}, true))
	verdadeiro(escuro["usados"].has("cabelos/frente/m_curto.png"), "usa o curto")
	var imagem: Image = escuro["imagem"]
	var opacos := 0
	var mudou := 0
	for y in imagem.get_height():
		for x in imagem.get_width():
			if imagem.get_pixel(x, y).a == 0.0:
				continue
			opacos += 1
			if imagem.get_pixel(x, y) != (preto["imagem"] as Image).get_pixel(x, y):
				mudou += 1
	var base_px := (escuro["imagem"] as Image).get_pixel(64, 30)
	igual(int(round(base_px.r * 255.0)), 59, "tom médio")
	igual(int(round(base_px.g * 255.0)), 36, "tom médio")
	igual(int(round(base_px.b * 255.0)), 24, "tom médio")
	var preto_px := (preto["imagem"] as Image).get_pixel(64, 30)
	igual(int(round(preto_px.r * 255.0)), 26, "preto")
	igual(int(round(preto_px.g * 255.0)), 20, "preto")
	igual(int(round(preto_px.b * 255.0)), 35, "preto")
	verdadeiro(opacos > 100, "cabelo visível")
	verdadeiro(mudou > 100, "preto muda o cabelo")
	verdadeiro((loiro["imagem"] as Image).get_pixel(64, 30) != (ruivo["imagem"] as Image).get_pixel(64, 30), "loiro e ruivo")
	verdadeiro((grisalho["imagem"] as Image).get_pixel(64, 30).a > 0.0, "grisalho no topo")
	var careca: Dictionary = PaperDoll.montar(base.merged({"cabelo": "careca"}, true))
	verdadeiro(careca["usados"].has("cabecas/m.png"), "careca mantém a cabeça")
	verdadeiro(not careca["usados"].has("cabelos/frente/m_curto.png"), "careca tira o cabelo")
	verdadeiro((careca["imagem"] as Image).get_pixel(57, 48).a > 0.0, "o rosto continua")
	var mulher: Dictionary = PaperDoll.montar(base.merged({"sexo": "f"}, true))
	verdadeiro(mulher["ausentes"].has("cabelos/frente/f_curto.png"), "feminino pede o próprio arquivo")
	verdadeiro(not mulher["usados"].has("cabelos/frente/m_curto.png"), "feminino não usa o masculino")


func test_contorno_do_cabelo_nao_acompanha_a_cor() -> void:
	var mapa := PaperDoll.carregar("cabelos/frente/m_curto_mapa.png")
	var pintado := PaperDoll.carregar("cabelos/frente/m_curto.png")
	var x_contorno := -1
	var y_contorno := -1
	for y in mapa.get_height():
		for x in mapa.get_width():
			if mapa.get_pixel(x, y).a == 0.0:
				continue
			if int(round(mapa.get_pixel(x, y).g * 255.0)) != 0:
				continue
			x_contorno = x
			y_contorno = y
			break
		if x_contorno >= 0:
			break
	verdadeiro(x_contorno >= 0, "o contorno fica em G 0")
	var loiro: Dictionary = PaperDoll.montar({
		"sexo": "m", "corpo": "medio", "altura": "medio", "cabelo": "curto",
		"peca": "camiseta", "oculos": false, "barba": false, "cor_cabelo": "e8c060",
	})
	var pixel := (loiro["imagem"] as Image).get_pixel(x_contorno, y_contorno)
	var original := pintado.get_pixel(x_contorno, y_contorno)
	igual(int(round(pixel.r * 255.0)), int(round(original.r * 255.0)), "vermelho do contorno")
	igual(int(round(pixel.g * 255.0)), int(round(original.g * 255.0)), "verde do contorno")
	igual(int(round(pixel.b * 255.0)), int(round(original.b * 255.0)), "azul do contorno")


func test_contrato_v2_encaixa_as_cabecas() -> void:
	igual(int(ContratoPersonagem.dados()["versao"]), 2, "versão")
	var homem: Dictionary = ContratoPersonagem.ancoras("m", "medio", "medio")
	var mulher: Dictionary = ContratoPersonagem.ancoras("f", "medio", "medio")
	igual(homem["olho_esquerdo"], Vector2i(57, 48), "pupila esquerda")
	igual(homem["olho_direito"], Vector2i(72, 48), "pupila direita")
	igual(homem["olho_direito"].x - homem["olho_esquerdo"].x, 15, "distância masculina")
	igual(mulher["olho_esquerdo"], Vector2i(57, 48), "pupila feminina esquerda")
	igual(mulher["olho_direito"], Vector2i(71, 48), "pupila feminina direita")
	igual(mulher["olho_direito"].x - mulher["olho_esquerdo"].x, 14, "distância feminina")
	igual(homem["pescoco"], Vector2i(64, 77), "pescoço masculino")
	igual(mulher["pescoco"], Vector2i(64, 74), "pescoço feminino")
	igual(homem["pes"], Vector2i(64, 244), "pés")
	igual(CatalogoPaper.oculos(true, "f"), "acessorios/oculos_f.png", "óculos feminino")
	igual(CatalogoPaper.oculos(true, "m"), "acessorios/oculos.png", "óculos masculino")
	var base := {
		"sexo": "m", "corpo": "medio", "altura": "medio", "cabelo": "careca",
		"peca": "camiseta", "oculos": false, "barba": false, "pele": "f2b48a",
	}
	var media: Dictionary = PaperDoll.montar(base)
	var clara: Dictionary = PaperDoll.montar(base.merged({"pele": "f2d0b0"}, true))
	var escura: Dictionary = PaperDoll.montar(base.merged({"pele": "5a3a24"}, true))
	verdadeiro(media["usados"].has("cabecas/m.png"), "cabeça masculina")
	var imagem: Image = media["imagem"]
	var outra: Image = escura["imagem"]
	var pupila := imagem.get_pixel(57, 48)
	igual(pupila, outra.get_pixel(57, 48), "pupila não recolore")
	verdadeiro(pupila.a > 0.0, "pupila opaca")
	verdadeiro(imagem.get_pixel(64, 70) != outra.get_pixel(64, 70), "pescoço recolore")
	verdadeiro((clara["imagem"] as Image).get_pixel(64, 52) != outra.get_pixel(64, 52), "testa recolore")
	var dela: Dictionary = PaperDoll.montar(base.merged({"sexo": "f", "pele": "e9a070"}, true))
	verdadeiro(dela["usados"].has("cabecas/f.png"), "cabeça feminina")
	verdadeiro(not dela["usados"].has("cabecas/m.png"), "não usa a cabeça masculina")
	var alto: Dictionary = ContratoPersonagem.ancoras("m", "medio", "alto")
	igual(alto["olho_esquerdo"], Vector2i(57, 32), "altura sobe o olho")
	igual(alto["pes"], Vector2i(64, 244), "altura não mexe no pé")


func test_laboratorio_compila() -> void:
	var script: GDScript = load("res://scenes/dev/character_lab.gd")
	verdadeiro(script != null and script.can_instantiate(), "Character Lab")


func test_template_segue_o_canvas() -> void:
	var textura: Texture2D = load("res://assets/art/personagem/paper/template_medio.png")
	var img := textura.get_image()
	igual(img.get_width(), ContratoPersonagem.largura(), "template largura")
	igual(img.get_height(), ContratoPersonagem.altura(), "template altura")
