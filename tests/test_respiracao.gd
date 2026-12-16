extends "res://tests/caso_de_teste.gd"


func _base() -> Dictionary:
	return {
		"sexo": "m", "corpo": "medio", "altura": "medio", "cabelo": "careca",
		"peca": "camiseta", "oculos": false, "barba_estilo": "nenhuma",
		"pele": "f2b48a", "cor_cabelo": "3b2418", "cor_roupa": "e0475a",
		"cores_personalizadas": ["pele", "cor_roupa"],
	}


func test_os_72_conjuntos_inspiram_sem_mexer_em_calca_nem_calcado() -> void:
	var quadros := 0
	for sexo in ["m", "f"]:
		for corpo in ["magro", "medio", "musculoso", "gordo"]:
			for altura in ["baixo", "medio", "alto"]:
				for peca in ["camiseta", "moletom", "camisa"]:
					var pedido := {
						"sexo": sexo, "corpo": corpo, "altura": altura, "peca": peca,
						"cabelo": "longo" if sexo == "f" else "cacheado",
						"oculos": true, "barba_estilo": "longa" if sexo == "m" else "nenhuma",
						"respiracao": "inspirar", "expressao": "irritado", "quadro_rosto": "fala_a",
					}
					var jogo := CatalogoPaper.conjunto(sexo, peca, corpo, altura)
					var camadas := CatalogoPaper.camadas_de(pedido)
					quadros += 1
					igual(camadas["calca"], jogo["calca"], "calça %s %s" % [sexo, peca])
					igual(camadas["calcado"], jogo["calcado"], "calçado")
					verdadeiro(str(camadas["corpo"]).contains("animacoes/corpo/respirar/"), str(camadas["corpo"]))
					verdadeiro(str(camadas["roupa"]).contains("animacoes/corpo/respirar/"), str(camadas["roupa"]))
					verdadeiro(str(camadas["corpo"]) != str(jogo["corpo"]), "corpo novo")
					igual(camadas["cabelo_tras"], CatalogoPaper.cabelo_tras(sexo, str(pedido["cabelo"])), "cabelo")
					igual(camadas["oculos"], CatalogoPaper.oculos(true, sexo), "óculos")
					if sexo == "m":
						verdadeiro(str(camadas["barba"]) != "", "barba longa")
					verdadeiro(str(camadas["cabeca"]).ends_with("animacoes/rosto/%s/irritado/fala_a.png" % sexo), "rosto junto")
					verdadeiro(CatalogoPaper.linha_transicao(sexo, peca, corpo, altura) > 0, "linha")
	igual(quadros, 72, "todos os corpos")
	igual(CatalogoPaper.deslocamento_cabeca("medio", "base"), 0, "base média")
	igual(CatalogoPaper.deslocamento_cabeca("medio", "inspirar"), -1, "inspira sobe um")
	igual(CatalogoPaper.deslocamento_cabeca("alto", "inspirar"), -15, "alto soma os dois")
	igual(CatalogoPaper.deslocamento_cabeca("baixo", "inspirar"), 13, "baixo soma os dois")


func test_pes_pele_e_pescoco_sobrevivem_a_inspiracao() -> void:
	var base := _base()
	var inspira := base.duplicate()
	inspira["respiracao"] = "inspirar"
	var antes: Image = PaperDoll.montar(base)["imagem"]
	var depois: Image = PaperDoll.montar(inspira)["imagem"]
	igual(antes.get_pixel(64, 244), depois.get_pixel(64, 244), "o pé não anda")
	var ponto := _pixel_da_cabeca(base)
	verdadeiro(ponto.x >= 0, "pixel só da cabeça")
	igual(depois.get_pixel(ponto.x, ponto.y - 1), antes.get_pixel(ponto.x, ponto.y), "a cabeça sobe um pixel")
	var roupa := str(CatalogoPaper.camadas_de(inspira)["roupa"])
	var tom := _pixel_da_mascara(roupa)
	verdadeiro(tom.x >= 0, "máscara da roupa inspirada")
	var clara := inspira.duplicate()
	clara["cor_roupa"] = "f2c14e"
	var escura := inspira.duplicate()
	escura["cor_roupa"] = "2a2a35"
	var img_clara: Image = PaperDoll.montar(clara)["imagem"]
	var img_escura: Image = PaperDoll.montar(escura)["imagem"]
	verdadeiro(img_clara.get_pixel(tom.x, tom.y) != img_escura.get_pixel(tom.x, tom.y), "recolor da roupa")
	var pintada := inspira.duplicate()
	pintada["cores_personalizadas"] = []
	var original: Image = PaperDoll.montar(pintada)["imagem"]
	var fonte := PaperDoll.carregar(roupa)
	igual(original.get_pixel(tom.x, tom.y), fonte.get_pixel(tom.x, tom.y), "Pintada conserva o PNG")
	for sexo in ["m", "f"]:
		for corpo in ["magro", "medio", "musculoso", "gordo"]:
			for altura in ["baixo", "medio", "alto"]:
				for peca in ["camiseta", "moletom", "camisa"]:
					var pedido := {
						"sexo": sexo, "corpo": corpo, "altura": altura, "peca": peca,
						"cabelo": "longo" if peca == "moletom" else "cacheado",
						"respiracao": "inspirar", "oculos": peca == "camisa",
						"barba_estilo": "longa" if sexo == "m" and peca == "camiseta" else "nenhuma",
					}
					var imagem: Image = PaperDoll.montar(pedido)["imagem"]
					var linha := CatalogoPaper.linha_transicao(sexo, peca, corpo, altura)
					verdadeiro(_faixa_opaca(imagem, linha - 1) and _faixa_opaca(imagem, linha) and _faixa_opaca(imagem, linha + 1), "pescoço %s %s %s %s" % [sexo, corpo, altura, peca])


func test_respiracao_nao_reinicia_o_rosto_e_cada_um_tem_fase() -> void:
	var a := ControladorExpressao.new()
	var b := ControladorExpressao.new()
	a.definir_fase_respiracao(1)
	b.definir_fase_respiracao(99)
	a.avancar_respiracao(0.001)
	b.avancar_respiracao(0.001)
	verdadeiro(a.quadro_respiracao() != b.quadro_respiracao() or absf(a.passo_respiracao() - b.passo_respiracao()) > 0.05, "fases diferentes")
	var boca := ControladorExpressao.new()
	boca.definir_semente(4)
	boca.definir_expressao("irritado")
	boca.comecar_fala()
	boca.disparar_piscar()
	boca.preparar_respiracao()
	igual(boca.quadro_rosto(), "piscar_meio", "o piscar segue")
	igual(boca.expressao_atual(), "irritado", "a emoção segue")
	verdadeiro(boca.avancar_respiracao(1.41), "passa a inspirar")
	igual(boca.quadro_respiracao(), "inspirar", "inspirado")
	igual(boca.quadro_rosto(), "piscar_meio", "o corpo não troca o rosto")
	igual(boca.expressao_atual(), "irritado", "continua irritado")
	boca.definir_expressao("cansado")
	igual(boca.quadro_respiracao(), "inspirar", "trocar a expressão não zera o ar")
	igual(boca.quadro_rosto(), "piscar_meio", "o piscar continua")
	boca.parar_animacao()
	igual(boca.quadro_respiracao(), "inspirar", "parar o rosto não para o peito")
	verdadeiro(boca.avancar_respiracao(1.0), "solta o ar")
	igual(boca.quadro_respiracao(), "base", "volta à base")
	boca.exibir_respiracao("inspirar")
	igual(boca.quadro_respiracao(), "inspirar", "quadro congelado")
	verdadeiro(not boca.avancar_respiracao(2.0), "congelado não anda")
	boca.iniciar_respiracao()
	verdadeiro(boca.respirando(), "retoma")
	var figura := FiguraPersonagem.new()
	var dados := _base()
	figura.definir(dados)
	figura.definir_expressao("cansado")
	figura.comecar_fala()
	igual(str(dados.get("respiracao", "")), "", "respiração fora do save")
	igual(figura.expressao_atual(), "cansado", "a figura guarda a expressão")
	figura.free()


func _pixel_da_cabeca(aparencia: Dictionary) -> Vector2i:
	var camadas := CatalogoPaper.camadas_de(aparencia)
	var cabeca := PaperDoll.carregar(str(camadas["cabeca"]))
	var corpo := PaperDoll.carregar(str(camadas["corpo"]))
	var roupa := PaperDoll.carregar(str(camadas["roupa"]))
	for y in range(30, 80):
		for x in range(48, 80):
			if cabeca.get_pixel(x, y).a == 0.0:
				continue
			if corpo.get_pixel(x, y).a != 0.0 or roupa.get_pixel(x, y).a != 0.0:
				continue
			if corpo.get_pixel(x, y - 1).a != 0.0 or roupa.get_pixel(x, y - 1).a != 0.0:
				continue
			return Vector2i(x, y)
	return Vector2i(-1, -1)


func _pixel_da_mascara(relativo: String) -> Vector2i:
	var mapa := PaperDoll.carregar(PaperDoll.caminho_mapa(relativo))
	var cor := PaperDoll.carregar(relativo)
	for y in mapa.get_height():
		for x in mapa.get_width():
			if cor.get_pixel(x, y).a == 0.0:
				continue
			if int(round(mapa.get_pixel(x, y).g * 255.0)) == 128:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func _faixa_opaca(img: Image, y: int) -> bool:
	if y < 0 or y >= img.get_height():
		return false
	var opacos := 0
	for x in range(56, 73):
		if img.get_pixel(x, y).a > 0.0:
			opacos += 1
	return opacos >= 8
