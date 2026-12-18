extends "res://tests/caso_de_teste.gd"


func _base() -> Dictionary:
	return {
		"sexo": "m", "corpo": "medio", "altura": "medio", "cabelo": "curto",
		"peca": "camiseta", "oculos": false, "barba_estilo": "nenhuma",
		"pele": "f2b48a", "cor_cabelo": "3b2418", "cor_roupa": "e0475a",
		"cores_personalizadas": ["pele"],
	}


func _cabecas(usados: Array) -> Array[String]:
	var lista: Array[String] = []
	for item in usados:
		var caminho := str(item)
		if caminho.contains("/cabecas/") or caminho.contains("/expressoes/"):
			lista.append(caminho)
	return lista


func test_neutro_mantem_a_cabeca_aprovada() -> void:
	for sexo in ["m", "f"]:
		igual(CatalogoPaper.cabeca_da_expressao(sexo, "neutro"), CatalogoPaper.cabeca(sexo), sexo)
		igual(CatalogoPaper.cabeca_da_expressao(sexo, ""), CatalogoPaper.cabeca(sexo), sexo)
		for id in Expressoes.VISUAIS:
			verdadeiro(CatalogoPaper.expressao_disponivel(sexo, id), "%s %s" % [sexo, id])
	var montado: Dictionary = PaperDoll.montar(_base())
	igual(_cabecas(montado["usados"]), [CatalogoPaper.cabeca("m")], "uma cabeça neutra")


func test_expressao_substitui_a_cabeca_sem_perder_acessorios() -> void:
	var pedido := _base()
	pedido["cabelo"] = "longo"
	pedido["oculos"] = true
	pedido["barba_estilo"] = "longa"
	pedido["expressao"] = "irritado"
	var antes := pedido.duplicate()
	var irritado: Dictionary = PaperDoll.montar(pedido)
	igual(pedido, antes, "a aparência permanente não muda")
	var cabecas := _cabecas(irritado["usados"])
	igual(cabecas.size(), 1, "uma cabeça")
	verdadeiro(cabecas[0].ends_with("expressoes/m/irritado.png"), cabecas[0])
	verdadeiro(not irritado["usados"].has(CatalogoPaper.cabeca("m")), "não desenha as duas")
	verdadeiro(irritado["usados"].has(CatalogoPaper.oculos(true, "m")), "óculos permanece")
	verdadeiro(irritado["usados"].has(CatalogoPaper.barba_de(pedido)), "barba longa permanece")
	verdadeiro(irritado["usados"].has(CatalogoPaper.cabelo_frente("m", "longo")), "cabelo da frente")
	verdadeiro(irritado["usados"].has(CatalogoPaper.cabelo_tras("m", "longo")), "cabelo de trás")
	var cansado := pedido.duplicate()
	cansado["expressao"] = "cansado"
	var trocou: Dictionary = PaperDoll.montar(cansado)
	verdadeiro(not trocou["usados"].has(cabecas[0]), "a cabeça anterior sai")
	verdadeiro(_cabecas(trocou["usados"])[0].ends_with("expressoes/m/cansado.png"), "entra a nova")
	verdadeiro(trocou["usados"].has(CatalogoPaper.oculos(true, "m")), "óculos segue")
	verdadeiro(trocou["usados"].has(CatalogoPaper.cabelo_tras("m", "longo")), "cabelo segue")


func test_pele_e_altura_valem_para_a_expressao() -> void:
	var pedido := _base()
	pedido["cabelo"] = "careca"
	pedido["expressao"] = "feliz"
	pedido["pele"] = "5a3a24"
	var escura: Image = PaperDoll.montar(pedido)["imagem"]
	var clara := pedido.duplicate()
	clara["pele"] = "f2b48a"
	var pele_clara: Image = PaperDoll.montar(clara)["imagem"]
	var pintada := pedido.duplicate()
	pintada["cores_personalizadas"] = []
	var original: Image = PaperDoll.montar(pintada)["imagem"]
	var fonte := PaperDoll.carregar(CatalogoPaper.cabeca_da_expressao("m", "feliz"))
	var ponto := _pixel_da_mascara(CatalogoPaper.cabeca_da_expressao("m", "feliz"))
	verdadeiro(ponto.x >= 0, "máscara tem tom de pele")
	verdadeiro(escura.get_pixel(ponto.x, ponto.y) != pele_clara.get_pixel(ponto.x, ponto.y), "pele da expressão muda")
	igual(original.get_pixel(ponto.x, ponto.y), fonte.get_pixel(ponto.x, ponto.y), "Pintada conserva o PNG")
	var alta := pedido.duplicate()
	alta["altura"] = "alto"
	alta["pele"] = "f2b48a"
	var imagem: Image = PaperDoll.montar(alta)["imagem"]
	igual(imagem.get_pixel(ponto.x, ponto.y - 14), pele_clara.get_pixel(ponto.x, ponto.y), "alto sobe as duas, aqui a cabeça")
	var baixa := alta.duplicate()
	baixa["altura"] = "baixo"
	var desceu: Image = PaperDoll.montar(baixa)["imagem"]
	igual(desceu.get_pixel(ponto.x, ponto.y + 14), pele_clara.get_pixel(ponto.x, ponto.y), "baixo desce a cabeça")


func test_matriz_de_expressao_conserva_corpo_e_roupa() -> void:
	for sexo in ["m", "f"]:
		for expressao in Expressoes.VISUAIS:
			for corpo in ["magro", "medio", "musculoso", "gordo"]:
				for altura in ["baixo", "medio", "alto"]:
					var pedido := {
						"sexo": sexo, "corpo": corpo, "altura": altura,
						"cabelo": "cacheado", "peca": "moletom", "expressao": expressao,
						"oculos": true, "barba_estilo": "bigode" if sexo == "m" else "nenhuma",
					}
					var camadas := CatalogoPaper.camadas_de(pedido)
					igual(camadas["cabeca"], CatalogoPaper.cabeca_da_expressao(sexo, expressao), "%s %s" % [sexo, expressao])
					var jogo := CatalogoPaper.conjunto(sexo, "moletom", corpo, altura)
					igual(camadas["roupa"], jogo["roupa"], "%s %s %s" % [sexo, corpo, altura])
					igual(camadas["corpo"], jogo["corpo"], "corpo do moletom")
					igual(camadas["calca"], jogo["calca"], "calça")
					igual(camadas["calcado"], jogo["calcado"], "calçado")
					verdadeiro(str(camadas["oculos"]) != "", "óculos")
					if sexo == "m":
						verdadeiro(str(camadas["bigode"]) != "", "bigode")
						igual(str(camadas["barba"]), "", "bigode não empilha barba")
					verdadeiro(str(camadas["cabelo_tras"]) != "" and str(camadas["cabelo_frente"]) != "", "duas camadas")


func test_controladores_sao_independentes_e_voltam_a_base() -> void:
	var a := ControladorExpressao.new()
	var b := ControladorExpressao.new()
	a.definir_expressao("feliz")
	igual(a.expressao_atual(), "feliz", "jogador")
	igual(b.expressao_atual(), "neutro", "npc não copia")
	b.definir_base("entediado")
	igual(b.expressao_atual(), "entediado", "dev na daily")
	a.definir_base("cansado")
	a.tocar_expressao("desesperado", 2.0)
	igual(a.expressao_atual(), "desesperado", "evento")
	verdadeiro(not a.avancar(1.0), "no meio do prazo o rosto fica")
	verdadeiro(a.avancar(1.0), "ao acabar, muda")
	igual(a.expressao_atual(), "cansado", "volta ao estado")
	igual(b.expressao_atual(), "entediado", "o outro npc continua")
	a.definir_expressao("feliz")
	a.resetar_expressao()
	igual(a.expressao_atual(), "cansado", "reset usa a base")
	var figura := FiguraPersonagem.new()
	var dados := _base()
	figura.definir(dados)
	figura.definir_expressao("sarcastico")
	igual(str(dados.get("expressao", "")), "", "a figura não grava no dicionário")
	igual(figura.expressao_atual(), "sarcastico", "rosto da figura")
	verdadeiro(figura.usa_paper(), "continua paper")
	figura.free()


func test_atributos_e_eventos_escolhem_sem_trocar_a_cada_frame() -> void:
	igual(Expressoes.do_estado(20, 10, 90), "cansado", "energia baixa")
	igual(Expressoes.do_estado(80, Consequencias.ESTRESSE_ALERTA, 50), "irritado", "estresse alto")
	igual(Expressoes.do_estado(80, Consequencias.ESTRESSE_BURNOUT, 50), "desesperado", "estresse no limite")
	igual(Expressoes.do_estado(80, 10, Expressoes.HUMOR_ALTO), "feliz", "humor alto")
	igual(Expressoes.do_estado(80, 10, 90, "programando"), "concentrado", "código")
	igual(Expressoes.do_estado(80, 10, 90, "reuniao"), "entediado", "daily")
	igual(Expressoes.do_estado(80, 10, 40, "cobranca"), "confuso", "cobrança")
	igual(Expressoes.do_estado(80, 10, 40, "inesperado"), "confuso", "imprevisto")
	igual(Expressoes.do_npc("reuniao", true), "feliz", "gestor gosta da daily")
	igual(Expressoes.do_npc("reuniao", false), "entediado", "dev não gosta")
	igual(Expressoes.do_npc("cobranca", true), "irritado", "gestor cobra")
	igual(Expressoes.do_evento("contratado"), "feliz", "contratação")
	igual(Expressoes.do_evento("demitido"), "desesperado", "demissão")
	igual(Expressoes.do_evento("fim_do_dia"), "", "evento sem rosto")
	igual(Expressoes.do_fim("aposentadoria"), "feliz", "fim bom")
	igual(str(Expressoes.da_fala("daily", 2)["jogador"]), "sarcastico", "quase pronto")
	igual(Expressoes.resultado_do_aviso("Retrabalho. O teste não passou."), "erro", "deploy ruim")
	igual(str(Expressoes.da_fala("responder", 0, "erro")["jogador"]), "desesperado", "falha")
	igual(str(Expressoes.da_fala("responder", 0, "certo")["jogador"]), "concentrado", "correção")
	var parado := ControladorExpressao.new()
	parado.definir_base("feliz")
	for _i in 8:
		verdadeiro(not parado.avancar(0.016), "frame calmo não troca")
	igual(parado.expressao_atual(), "feliz", "segue feliz")


func _pixel_da_mascara(relativo: String) -> Vector2i:
	var mapa := PaperDoll.carregar(PaperDoll.caminho_mapa(relativo))
	var cor := PaperDoll.carregar(relativo)
	for y in mapa.get_height():
		for x in mapa.get_width():
			if cor.get_pixel(x, y).a == 0.0:
				continue
			if int(round(mapa.get_pixel(x, y).g * 255.0)) == 128 and y >= 14 and y < cor.get_height() - 14:
				return Vector2i(x, y)
	return Vector2i(-1, -1)
