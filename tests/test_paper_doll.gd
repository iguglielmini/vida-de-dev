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
	verdadeiro(CatalogoPaper.prova_pronta(), "obrigatórios da prova fecham")
	igual(CatalogoPaper.ausentes().size(), 0, "sem obrigatório ausente")
	verdadeiro(CatalogoPaper.existe("cabelos/frente/m_curto.png"), "curto chegou")
	verdadeiro(CatalogoPaper.existe("cabelos_frontais_v2/frente/m_longo.png"), "longo revisado no contrato")
	verdadeiro(CatalogoPaper.existe("colecao_aprovada/cabelos/frente/m_longo.png"), "rollback do longo permanece")
	var pecas: Array = CatalogoPaper.opcoes_peca("m", "medio", "medio")
	igual(pecas.size(), 3, "as três peças aparecem")
	verdadeiro(bool(pecas[0][2]), "camiseta tem arquivo")
	verdadeiro(bool(pecas[1][2]), "moletom tem arquivo")
	verdadeiro(bool(pecas[2][2]), "camisa tem arquivo")
	var feminino: Array = CatalogoPaper.opcoes_cabelo("f")
	igual(feminino.size(), 4, "os quatro cortes aparecem")
	verdadeiro(bool(feminino[0][2]), "careca é ausência válida")
	verdadeiro(bool(feminino[1][2]), "curto feminino chegou")
	verdadeiro(bool(CatalogoPaper.opcoes_cabelo("m")[1][2]), "curto masculino existe")


func test_combinacao_pede_so_o_que_falta() -> void:
	var base := Catalogo.personagem_padrao()
	verdadeiro(not CatalogoPaper.combinacao_pronta(base), "o padrão ainda não fecha")
	var faltas := CatalogoPaper.faltas_da_combinacao(base)
	verdadeiro(not faltas.has("corpos/m_medio_medio.png"), "corpo médio chegou")
	verdadeiro(not faltas.has("roupas/moletom_m_medio_medio.png"), "moletom chegou")
	verdadeiro(not faltas.has("calcas/m_medio_medio.png"), "calça chegou")
	verdadeiro(not faltas.has("calcados/m_medio_medio.png"), "calçado chegou")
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
	verdadeiro(not CatalogoPaper.faltas_da_combinacao(com_oculos).has(CatalogoPaper.oculos(true, "m")), "óculos chegou")
	verdadeiro(CatalogoPaper.combinacao_pronta(com_oculos), "curto com moletom e óculos fecha")
	verdadeiro(bool(CatalogoPaper.opcoes_corpo("m", "medio")[1][2]), "médio tem arquivo")
	verdadeiro(bool(CatalogoPaper.opcoes_corpo("m", "medio")[0][2]), "magro tem arquivo")
	verdadeiro(bool(CatalogoPaper.opcoes_cabelo("m")[2][2]), "longo tem as duas camadas")


func test_combinacao_media_fecha_e_recolore_em_separado() -> void:
	var base := Catalogo.personagem_padrao()
	base["cabelo"] = "curto"
	base["peca"] = "camiseta"
	verdadeiro(CatalogoPaper.combinacao_pronta(base), "homem médio fecha")
	var mulher := base.duplicate()
	mulher["sexo"] = "f"
	verdadeiro(CatalogoPaper.combinacao_pronta(mulher), "mulher média fecha")
	var montado: Dictionary = PaperDoll.montar(base)
	verdadeiro((montado["ausentes"] as Array).is_empty(), "homem sem camada faltando")
	var imagem: Image = montado["imagem"]
	var escura: Image = PaperDoll.montar(base.merged({"pele": "5a3a24"}, true))["imagem"]
	var clara_roupa: Image = PaperDoll.montar(base.merged({"cor_roupa": "f2c14e"}, true))["imagem"]
	var calca: Image = PaperDoll.montar(base.merged({"cor_calca": "2a2a35"}, true))["imagem"]
	var loiro: Image = PaperDoll.montar(base.merged({"cor_cabelo": "e8c060"}, true))["imagem"]
	var pele := 0
	var roupa := 0
	var perna := 0
	var cabelo := 0
	var roupa_nao_muda_pele := true
	var pele_nao_muda_roupa := true
	for y in imagem.get_height():
		for x in imagem.get_width():
			var pixel := imagem.get_pixel(x, y)
			if pixel.a == 0.0:
				continue
			var mudou_pele := pixel != escura.get_pixel(x, y)
			var mudou_roupa := pixel != clara_roupa.get_pixel(x, y)
			var mudou_calca := pixel != calca.get_pixel(x, y)
			var mudou_cabelo := pixel != loiro.get_pixel(x, y)
			if mudou_pele:
				pele += 1
			if mudou_roupa:
				roupa += 1
			if mudou_calca:
				perna += 1
			if mudou_cabelo:
				cabelo += 1
			if mudou_roupa and (mudou_pele or mudou_calca or mudou_cabelo):
				roupa_nao_muda_pele = false
			if mudou_pele and (mudou_roupa or mudou_calca or mudou_cabelo):
				pele_nao_muda_roupa = false
	verdadeiro(pele > 100, "pele escura muda o corpo")
	verdadeiro(roupa > 100, "camiseta clara muda a roupa")
	verdadeiro(perna > 100, "calça muda a perna")
	verdadeiro(cabelo > 20, "loiro muda o cabelo")
	verdadeiro(roupa_nao_muda_pele, "roupa não pinta pele, calça nem cabelo")
	verdadeiro(pele_nao_muda_roupa, "pele não pinta roupa, calça nem cabelo")
	verdadeiro(imagem.get_pixel(57, 48) == escura.get_pixel(57, 48), "olho não acompanha a pele")
	var estado := GameState.new()
	estado.personagem = base
	var volta := GameState.from_dict(estado.to_dict())
	igual(str(volta.personagem["cabelo"]), "curto", "cabelo persiste")
	igual(str(volta.personagem["peca"]), "camiseta", "peça persiste")
	igual(str(volta.personagem["corpo"]), "medio", "corpo persiste")
	igual(str(volta.personagem["sexo"]), "m", "sexo persiste")
	igual(str(volta.personagem["altura"]), "medio", "altura persiste")
	igual(str(volta.personagem["cor_cabelo"]), "3b2418", "cor do cabelo persiste")
	igual(str(volta.personagem["pele"]), "f2b48a", "pele persiste")
	igual(str(volta.personagem["cor_roupa"]), "e0475a", "cor da roupa persiste")
	igual(str(volta.personagem["cor_calca"]), "34508a", "cor da calça persiste")
	igual(bool(volta.personagem["barba"]), false, "barba persiste")
	igual(bool(volta.personagem["oculos"]), false, "óculos persistem")
	var com_acessorio := base.duplicate()
	com_acessorio["oculos"] = true
	com_acessorio["barba"] = true
	com_acessorio["peca"] = "moletom"
	verdadeiro(CatalogoPaper.combinacao_pronta(com_acessorio), "moletom com barba e óculos fecha")
	var estado_acessorio := GameState.new()
	estado_acessorio.personagem = com_acessorio
	var volta_acessorio := GameState.from_dict(estado_acessorio.to_dict())
	igual(bool(volta_acessorio.personagem["barba"]), true, "barba ligada persiste")
	igual(bool(volta_acessorio.personagem["oculos"]), true, "óculos ligados persistem")
	igual(str(volta_acessorio.personagem["peca"]), "moletom", "moletom persiste")


func test_roupas_e_acessorios_trocam_sem_misturar() -> void:
	var base := {
		"sexo": "m", "corpo": "medio", "altura": "medio", "cabelo": "curto",
		"peca": "camiseta", "oculos": false, "barba": false,
		"pele": "f2b48a", "cor_cabelo": "3b2418", "cor_roupa": "e0475a", "cor_calca": "34508a",
	}
	var camiseta: Image = PaperDoll.montar(base)["imagem"]
	var moletom: Image = PaperDoll.montar(base.merged({"peca": "moletom"}, true))["imagem"]
	var social: Image = PaperDoll.montar(base.merged({"peca": "camisa"}, true))["imagem"]
	verdadeiro(camiseta.get_data() != moletom.get_data(), "moletom muda a silhueta")
	verdadeiro(camiseta.get_data() != social.get_data(), "camisa muda a silhueta")
	verdadeiro(moletom.get_data() != social.get_data(), "moletom e camisa não são o mesmo desenho")
	var usado: Dictionary = PaperDoll.montar(base.merged({"peca": "moletom"}, true))
	var moletom_png := CatalogoPaper.roupa("moletom", "m", "medio", "medio")
	var camiseta_png := CatalogoPaper.roupa("camiseta", "m", "medio", "medio")
	verdadeiro(usado["usados"].has(moletom_png), "moletom entra")
	verdadeiro(not usado["usados"].has(camiseta_png), "camiseta sai")
	verdadeiro(moletom_png != camiseta_png, "cada roupa tem o próprio arquivo")
	var corpo_moletom := str(CatalogoPaper.conjunto("m", "moletom", "medio", "medio")["corpo"])
	var corpo_camiseta := str(CatalogoPaper.conjunto("m", "camiseta", "medio", "medio")["corpo"])
	verdadeiro(usado["usados"].has(corpo_moletom), "o corpo visível acompanha o moletom")
	verdadeiro(corpo_moletom != corpo_camiseta, "o corpo não é reaproveitado de outra roupa")
	var com := base.merged({"peca": "camisa", "oculos": true, "barba": true}, true)
	var imagem: Image = PaperDoll.montar(com)["imagem"]
	var sem: Image = PaperDoll.montar(com.merged({"oculos": false, "barba": false}, true))["imagem"]
	var loiro: Image = PaperDoll.montar(com.merged({"cor_cabelo": "e8c060"}, true))["imagem"]
	var amarela: Image = PaperDoll.montar(com.merged({"cor_roupa": "f2c14e"}, true))["imagem"]
	var mudou_barba := 0
	var oculos_acompanhou_roupa := false
	var barba_acompanhou_roupa := false
	for y in imagem.get_height():
		for x in imagem.get_width():
			if imagem.get_pixel(x, y).a == 0.0:
				continue
			var tirou := imagem.get_pixel(x, y) != sem.get_pixel(x, y)
			var mudou_cabelo := imagem.get_pixel(x, y) != loiro.get_pixel(x, y)
			var mudou_roupa := imagem.get_pixel(x, y) != amarela.get_pixel(x, y)
			if tirou and mudou_cabelo:
				mudou_barba += 1
			if tirou and not mudou_cabelo and mudou_roupa:
				oculos_acompanhou_roupa = true
			if mudou_cabelo and mudou_roupa:
				barba_acompanhou_roupa = true
	verdadeiro(mudou_barba > 10, "barba acompanha a cor do cabelo")
	verdadeiro(not oculos_acompanhou_roupa, "óculos não mudam com a roupa")
	verdadeiro(not barba_acompanhou_roupa, "barba não muda com a roupa")
	var mulher := base.merged({"sexo": "f", "peca": "camisa", "oculos": true}, true)
	verdadeiro(CatalogoPaper.combinacao_pronta(mulher), "mulher de camisa e óculos fecha")
	verdadeiro(not CatalogoPaper.faltas_da_combinacao(mulher).has("barbas/m_curta.png"), "barba não entra na mulher")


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
	verdadeiro(CatalogoPaper.existe(magro), "magro tem o próprio arquivo")
	verdadeiro(medio.contains("conjuntos/"), "médio aprovado não vai para variantes")


func test_cabelo_ausente_nao_usa_outro() -> void:
	var aparencia := {
		"sexo": "m", "corpo": "medio", "altura": "medio",
		"cabelo": "longo", "peca": "camiseta", "oculos": true, "barba": true,
	}
	var resultado: Dictionary = PaperDoll.montar(aparencia)
	var ausentes: Array = resultado["ausentes"]
	var usados: Array = resultado["usados"]
	verdadeiro(usados.has(CatalogoPaper.cabelo_frente("m", "longo")), "frente longa")
	verdadeiro(usados.has(CatalogoPaper.cabelo_tras("m", "longo")), "trás longo")
	verdadeiro(not ausentes.has(CatalogoPaper.cabelo_frente("m", "longo")), "longo não falta")
	verdadeiro(usados.has(CatalogoPaper.roupa("camiseta", "m", "medio", "medio")), "camiseta entra")
	verdadeiro(usados.has(CatalogoPaper.oculos(true, "m")), "óculos entra")
	verdadeiro(usados.has(CatalogoPaper.barba("m", true)), "barba entra")
	verdadeiro(not usados.has(CatalogoPaper.cabelo_frente("m", "curto")), "não cai no curto")
	verdadeiro(not usados.has(CatalogoPaper.roupa("moletom", "m", "medio", "medio")), "não cai no moletom")
	verdadeiro(not usados.has(CatalogoPaper.roupa("camisa", "m", "medio", "medio")), "não cai na camisa")


func test_cabelos_longos_trocam_as_duas_camadas() -> void:
	var vistas := 0
	for sexo in ["m", "f"]:
		for cabelo in ["careca", "curto", "longo", "cacheado"]:
			for corpo_id in ["magro", "medio", "musculoso", "gordo"]:
				for altura_id in ["baixo", "medio", "alto"]:
					for peca in ["camiseta", "moletom", "camisa"]:
						var aparencia := {
							"sexo": sexo, "corpo": corpo_id, "altura": altura_id,
							"cabelo": cabelo, "peca": peca, "oculos": false, "barba": false,
						}
						vistas += 1
						verdadeiro(CatalogoPaper.combinacao_pronta(aparencia), "%s %s" % [sexo, cabelo])
	igual(vistas, 288, "quatro cortes nos 72 corpos")
	var base := {
		"sexo": "f", "corpo": "medio", "altura": "medio", "cabelo": "longo",
		"peca": "camiseta", "oculos": true, "barba": false, "cores_personalizadas": [],
	}
	var longo: Dictionary = PaperDoll.montar(base)
	var cacheado: Dictionary = PaperDoll.montar(base.merged({"cabelo": "cacheado"}, true))
	var careca: Dictionary = PaperDoll.montar(base.merged({"cabelo": "careca"}, true))
	verdadeiro(longo["usados"].has(CatalogoPaper.cabelo_frente("f", "longo")), "frente longa")
	verdadeiro(longo["usados"].has(CatalogoPaper.cabelo_tras("f", "longo")), "trás longo")
	verdadeiro(not cacheado["usados"].has(CatalogoPaper.cabelo_frente("f", "longo")), "cacheado tira a frente longa")
	verdadeiro(not cacheado["usados"].has(CatalogoPaper.cabelo_tras("f", "longo")), "cacheado tira o trás longo")
	verdadeiro(cacheado["usados"].has(CatalogoPaper.cabelo_frente("f", "cacheado")), "frente cacheada")
	verdadeiro(cacheado["usados"].has(CatalogoPaper.cabelo_tras("f", "cacheado")), "trás cacheado")
	verdadeiro(not careca["usados"].has(CatalogoPaper.cabelo_frente("f", "longo")), "careca tira a frente")
	verdadeiro(not careca["usados"].has(CatalogoPaper.cabelo_tras("f", "longo")), "careca tira o trás")
	var loiro: Image = PaperDoll.montar(base.merged({"cor_cabelo": "e8c060", "cores_personalizadas": ["cor_cabelo"]}, true))["imagem"]
	var preto: Image = PaperDoll.montar(base.merged({"cor_cabelo": "1a1423", "cores_personalizadas": ["cor_cabelo"]}, true))["imagem"]
	var frente := _pixel_da_mascara(CatalogoPaper.cabelo_frente("f", "longo"), false)
	var tras := _pixel_da_mascara(CatalogoPaper.cabelo_tras("f", "longo"), false)
	verdadeiro(frente.x >= 0 and tras.x >= 0, "as duas máscaras recoloram")
	var so_tras := {}
	for nome in ContratoPersonagem.ordem():
		so_tras[nome] = nome == "cabelo_tras"
	var tras_medio: Image = PaperDoll.montar(base, so_tras)["imagem"]
	var tras_alto: Image = PaperDoll.montar(base.merged({"altura": "alto"}, true), so_tras)["imagem"]
	igual(tras_alto.get_pixel(tras.x, tras.y - 14), tras_medio.get_pixel(tras.x, tras.y), "trás sobe com a altura")
	verdadeiro(loiro.get_pixel(frente.x, frente.y) != preto.get_pixel(frente.x, frente.y), "frente muda de cor")
	var homem := base.merged({"sexo": "m", "cabelo": "cacheado", "barba": true, "barba_estilo": "longa"}, true)
	var usado: Dictionary = PaperDoll.montar(homem)
	verdadeiro(usado["usados"].has(CatalogoPaper.cabelo_frente("m", "cacheado")), "cacheado masculino")
	verdadeiro(usado["usados"].has("colecao_aprovada/barbas/m_longa.png"), "barba longa permanece")
	verdadeiro(not usado["usados"].has(CatalogoPaper.cabelo_frente("m", "longo")), "não mistura o longo")
	var ordem: Array = ContratoPersonagem.ordem()
	verdadeiro(ordem.find("cabelo_tras") < ordem.find("corpo"), "trás antes do corpo")
	verdadeiro(ordem.find("bigode") < ordem.find("cabelo_frente"), "frente depois do bigode")
	verdadeiro(ordem.find("cabelo_frente") < ordem.find("oculos"), "óculos depois da frente")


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
	verdadeiro(escuro["usados"].has(CatalogoPaper.cabelo_frente("m", "curto")), "usa o curto")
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
	verdadeiro(opacos > 100, "cabelo visível")
	verdadeiro(mudou > 20, "preto muda o cabelo")
	verdadeiro((loiro["imagem"] as Image).get_data() != (ruivo["imagem"] as Image).get_data(), "loiro e ruivo")
	var careca: Dictionary = PaperDoll.montar(base.merged({"cabelo": "careca"}, true))
	verdadeiro(careca["usados"].has(CatalogoPaper.cabeca("m")), "careca mantém a cabeça")
	verdadeiro(not careca["usados"].has(CatalogoPaper.cabelo_frente("m", "curto")), "careca tira o cabelo")
	var mulher: Dictionary = PaperDoll.montar(base.merged({"sexo": "f"}, true))
	verdadeiro(mulher["usados"].has(CatalogoPaper.cabelo_frente("f", "curto")), "feminino usa o próprio arquivo")
	verdadeiro(not mulher["usados"].has(CatalogoPaper.cabelo_frente("m", "curto")), "feminino não usa o masculino")


func test_contorno_do_cabelo_nao_acompanha_a_cor() -> void:
	var mapa := PaperDoll.carregar(PaperDoll.caminho_mapa(CatalogoPaper.cabelo_frente("m", "curto")))
	var pintado := PaperDoll.carregar(CatalogoPaper.cabelo_frente("m", "curto"))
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
	igual(CatalogoPaper.oculos(true, "f"), "colecao_aprovada/acessorios/oculos_f.png", "óculos feminino")
	igual(CatalogoPaper.oculos(true, "m"), "colecao_aprovada/acessorios/oculos_m.png", "óculos masculino")
	var base := {
		"sexo": "m", "corpo": "medio", "altura": "medio", "cabelo": "careca",
		"peca": "camiseta", "oculos": false, "barba": false, "pele": "f2b48a",
	}
	var media: Dictionary = PaperDoll.montar(base)
	var clara: Dictionary = PaperDoll.montar(base.merged({"pele": "f2d0b0"}, true))
	var escura: Dictionary = PaperDoll.montar(base.merged({"pele": "5a3a24"}, true))
	verdadeiro(media["usados"].has(CatalogoPaper.cabeca("m")), "cabeça masculina")
	var imagem: Image = media["imagem"]
	var outra: Image = escura["imagem"]
	var fixo := _pixel_da_mascara(CatalogoPaper.cabeca("m"), true)
	var pele := _pixel_da_mascara(CatalogoPaper.cabeca("m"), false)
	verdadeiro(fixo.x >= 0 and pele.x >= 0, "a cabeça tem contorno e pele")
	igual(imagem.get_pixel(fixo.x, fixo.y), outra.get_pixel(fixo.x, fixo.y), "contorno não recolore")
	verdadeiro(imagem.get_pixel(fixo.x, fixo.y).a > 0.0, "contorno opaco")
	verdadeiro(imagem.get_pixel(pele.x, pele.y) != outra.get_pixel(pele.x, pele.y), "pele da cabeça recolore")
	verdadeiro((clara["imagem"] as Image).get_pixel(pele.x, pele.y) != outra.get_pixel(pele.x, pele.y), "outro tom de pele")
	var dela: Dictionary = PaperDoll.montar(base.merged({"sexo": "f", "pele": "e9a070"}, true))
	verdadeiro(dela["usados"].has(CatalogoPaper.cabeca("f")), "cabeça feminina")
	verdadeiro(not dela["usados"].has(CatalogoPaper.cabeca("m")), "não usa a cabeça masculina")
	var alto: Dictionary = ContratoPersonagem.ancoras("m", "medio", "alto")
	igual(alto["olho_esquerdo"], Vector2i(57, 32), "altura sobe o olho")
	igual(alto["pes"], Vector2i(64, 244), "altura não mexe no pé")


func test_cabeca_vai_do_cranio_ao_queixo() -> void:
	var medida: Dictionary = ContratoPersonagem.dados()["medida_cabeca"]
	for sexo in ["m", "f"]:
		var ponto: Dictionary = medida[sexo]
		var cranio := int(ponto["cranio"])
		var queixo := int(ponto["queixo"])
		var cabeca: Texture2D = load("res://assets/art/personagem/paper/cabecas/%s.png" % sexo)
		var imagem := cabeca.get_image()
		var cabelo: Texture2D = load("res://assets/art/personagem/paper/cabelos/frente/%s_curto.png" % sexo)
		var fio := cabelo.get_image()
		verdadeiro(imagem.get_pixel(64, cranio).a > 0.0, "crânio %s" % sexo)
		verdadeiro(imagem.get_pixel(64, cranio - 1).a == 0.0, "acima do crânio %s" % sexo)
		verdadeiro(fio.get_pixel(64, cranio - 1).a > 0.0, "cabelo fica fora da medida %s" % sexo)
		var contorno := imagem.get_pixel(64, queixo)
		igual(int(round(contorno.r * 255.0)) < 40, true, "contorno do queixo %s" % sexo)
		verdadeiro(imagem.get_pixel(64, queixo + 1).r > contorno.r, "pescoço não entra na cabeça %s" % sexo)
		var altura := queixo - cranio + 1
		var vao := ContratoPersonagem.pes().y - cranio + 1
		var cabecas := float(vao) / float(altura)
		verdadeiro(cabecas >= 4.5 and cabecas <= 5.5, "proporção %s" % sexo)


func test_expansao_cobre_as_72_combinacoes() -> void:
	var pecas := ["camiseta", "moletom", "camisa"]
	var corpos := ["magro", "medio", "musculoso", "gordo"]
	var alturas := ["baixo", "medio", "alto"]
	var vistas := 0
	for sexo in ["m", "f"]:
		for corpo_id in corpos:
			for altura_id in alturas:
				for peca in pecas:
					var aparencia := {
						"sexo": sexo, "corpo": corpo_id, "altura": altura_id,
						"cabelo": "curto", "peca": peca, "oculos": false, "barba": false,
					}
					vistas += 1
					verdadeiro(CatalogoPaper.combinacao_pronta(aparencia), "%s %s %s %s" % [sexo, corpo_id, altura_id, peca])
					var jogo := CatalogoPaper.conjunto(sexo, peca, corpo_id, altura_id)
					for camada in ["corpo", "roupa", "calca", "calcado"]:
						verdadeiro(CatalogoPaper.existe(str(jogo[camada])), camada)
					if corpo_id == "medio" and altura_id == "medio":
						verdadeiro(str(jogo["corpo"]).contains("conjuntos/"), "médio aprovado")
						verdadeiro(not str(jogo["corpo"]).contains("variantes/"), "médio não é variante")
					else:
						verdadeiro(str(jogo["corpo"]).contains("variantes/"), "variante %s %s" % [corpo_id, altura_id])
	igual(vistas, 72, "setenta e duas combinações")
	igual(CatalogoPaper.deslocamento_cabeca("baixo"), 14, "baixo desce a cabeça")
	igual(CatalogoPaper.deslocamento_cabeca("medio"), 0, "médio não desloca")
	igual(CatalogoPaper.deslocamento_cabeca("alto"), -14, "alto sobe a cabeça")
	var base := {
		"sexo": "m", "corpo": "medio", "altura": "medio", "cabelo": "curto",
		"peca": "camiseta", "oculos": false, "barba": false,
		"cores_personalizadas": [],
	}
	var media: Image = PaperDoll.montar(base)["imagem"]
	var alta: Image = PaperDoll.montar(base.merged({"altura": "alto"}, true))["imagem"]
	var baixa: Image = PaperDoll.montar(base.merged({"altura": "baixo"}, true))["imagem"]
	var cabeca := PaperDoll.carregar(CatalogoPaper.cabeca("m"))
	var cabelo := PaperDoll.carregar(CatalogoPaper.cabelo_frente("m", "curto"))
	var ponto := Vector2i(-1, -1)
	for y in range(48, 72):
		if cabeca.get_pixel(64, y).a > 0.0 and cabelo.get_pixel(64, y).a == 0.0:
			ponto = Vector2i(64, y)
			break
	verdadeiro(ponto.y > 0, "rosto de referência")
	igual(media.get_pixel(ponto.x, ponto.y), cabeca.get_pixel(ponto.x, ponto.y), "médio no lugar")
	igual(alta.get_pixel(ponto.x, ponto.y - 14), cabeca.get_pixel(ponto.x, ponto.y), "alto sobe 14")
	igual(baixa.get_pixel(ponto.x, ponto.y + 14), cabeca.get_pixel(ponto.x, ponto.y), "baixo desce 14")
	igual(_ultima_linha(media), 244, "sola média")
	igual(_ultima_linha(alta), 244, "sola alta")
	var gordo: Dictionary = PaperDoll.montar(base.merged({
		"corpo": "gordo", "altura": "alto", "oculos": true, "barba": true, "barba_estilo": "curta",
		"cor_roupa": "f2c14e", "cores_personalizadas": ["cor_roupa"],
	}, true))
	verdadeiro(gordo["usados"].has(CatalogoPaper.cabelo_frente("m", "curto")), "cabelo permanece")
	verdadeiro(gordo["usados"].has(CatalogoPaper.oculos(true, "m")), "óculos permanecem")
	verdadeiro(gordo["usados"].has(CatalogoPaper.barba("m", true)), "barba permanece")
	var estado := GameState.new()
	estado.personagem = base.merged({"corpo": "musculoso", "altura": "baixo"}, true)
	var volta := GameState.from_dict(estado.to_dict())
	igual(str(volta.personagem["corpo"]), "musculoso", "corpo persiste")
	igual(str(volta.personagem["altura"]), "baixo", "altura persiste")
	igual(str(volta.personagem["cabelo"]), "curto", "cabelo persiste na troca")
	verdadeiro(bool(CatalogoPaper.opcoes_cabelo("f")[2][2]), "longo feminino aberto")
	verdadeiro(bool(CatalogoPaper.opcoes_cabelo("f")[3][2]), "cacheado aberto")


func test_colecao_troca_o_conjunto_sem_somar_bigode() -> void:
	var base := {
		"sexo": "m", "corpo": "medio", "altura": "medio", "cabelo": "curto",
		"peca": "camiseta", "oculos": false, "barba": false, "barba_estilo": "nenhuma",
		"cores_personalizadas": [],
	}
	var pintada: Dictionary = PaperDoll.montar(base)
	var cabeca := PaperDoll.carregar(CatalogoPaper.cabeca("m"))
	var achou := false
	var imagem: Image = pintada["imagem"]
	for y in cabeca.get_height():
		for x in cabeca.get_width():
			if cabeca.get_pixel(x, y).a == 0.0:
				continue
			achou = imagem.get_pixel(x, y) == cabeca.get_pixel(x, y)
			if achou:
				break
		if achou:
			break
	verdadeiro(achou, "sem personalização a cabeça fica no PNG original")
	var longa: Dictionary = PaperDoll.montar(base.merged({"barba": true, "barba_estilo": "longa"}, true))
	verdadeiro(longa["usados"].has("colecao_aprovada/barbas/m_longa.png"), "barba longa")
	verdadeiro(not longa["usados"].has("colecao_aprovada/bigodes/m_classico.png"), "barba longa não ganha bigode extra")
	var bigode: Dictionary = PaperDoll.montar(base.merged({"barba": true, "barba_estilo": "bigode"}, true))
	verdadeiro(bigode["usados"].has("colecao_aprovada/bigodes/m_classico.png"), "bigode clássico")
	verdadeiro(not bigode["usados"].has("colecao_aprovada/barbas/m_curta.png"), "bigode não usa a barba curta")
	verdadeiro(not bigode["usados"].has("colecao_aprovada/barbas/m_longa.png"), "bigode não usa a barba longa")
	var social := CatalogoPaper.conjunto("m", "camisa", "medio", "medio")
	var camiseta := CatalogoPaper.conjunto("m", "camiseta", "medio", "medio")
	for camada in ["corpo", "roupa", "calca", "calcado"]:
		verdadeiro(str(social[camada]) != str(camiseta[camada]), "social troca " + camada)
		verdadeiro(CatalogoPaper.existe(str(social[camada])), camada + " social existe")
	verdadeiro(not CatalogoPaper.opcoes_peca("m", "medio", "medio").any(func(item): return item[0] == "xadrez"), "xadrez não é roupa modular")
	var mulher: Dictionary = PaperDoll.montar(base.merged({"sexo": "f", "peca": "camisa", "oculos": true}, true))
	verdadeiro(mulher["usados"].has("colecao_aprovada/acessorios/oculos_f.png"), "óculos feminino")
	verdadeiro(not mulher["usados"].has("colecao_aprovada/barbas/m_curta.png"), "mulher sem barba")


func _ultima_linha(imagem: Image) -> int:
	for y in range(imagem.get_height() - 1, -1, -1):
		for x in imagem.get_width():
			if imagem.get_pixel(x, y).a > 0.0:
				return y
	return -1


func _pixel_da_mascara(relativo: String, contorno: bool) -> Vector2i:
	var mapa := PaperDoll.carregar(PaperDoll.caminho_mapa(relativo))
	var cor := PaperDoll.carregar(relativo)
	for y in mapa.get_height():
		for x in mapa.get_width():
			if cor.get_pixel(x, y).a == 0.0:
				continue
			var g := int(round(mapa.get_pixel(x, y).g * 255.0))
			if contorno and g == 0:
				return Vector2i(x, y)
			if not contorno and g == 128:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func test_laboratorio_compila() -> void:
	var script: GDScript = load("res://scenes/dev/character_lab.gd")
	verdadeiro(script != null and script.can_instantiate(), "Character Lab")


func test_template_segue_o_canvas() -> void:
	var textura: Texture2D = load("res://assets/art/personagem/paper/template_medio.png")
	var img := textura.get_image()
	igual(img.get_width(), ContratoPersonagem.largura(), "template largura")
	igual(img.get_height(), ContratoPersonagem.altura(), "template altura")
