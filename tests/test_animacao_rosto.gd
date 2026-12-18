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
		if caminho.contains("/cabecas/") or caminho.contains("/expressoes/") or caminho.contains("/animacoes/rosto/"):
			lista.append(caminho)
	return lista


func test_os_72_quadros_existem_e_a_base_nao_duplica_a_cabeca() -> void:
	var quadros := ["piscar_meio", "piscar_fechado", "fala_a", "fala_o"]
	for sexo in ["m", "f"]:
		for id in Expressoes.VISUAIS:
			igual(CatalogoPaper.cabeca_do_quadro(sexo, id, "base"), CatalogoPaper.cabeca_da_expressao(sexo, id), "base %s %s" % [sexo, id])
			for quadro in quadros:
				var caminho := CatalogoPaper.cabeca_do_quadro(sexo, id, quadro)
				verdadeiro(caminho.ends_with("animacoes/rosto/%s/%s/%s.png" % [sexo, id, quadro]), caminho)
	var pedido := _base()
	pedido["quadro_rosto"] = "base"
	pedido["expressao"] = "feliz"
	igual(_cabecas(PaperDoll.montar(pedido)["usados"]).size(), 1, "uma cabeça")


func test_fala_e_piscar_conservam_acessorios_altura_e_pele() -> void:
	var pedido := _base()
	pedido["cabelo"] = "longo"
	pedido["oculos"] = true
	pedido["barba_estilo"] = "longa"
	pedido["expressao"] = "irritado"
	pedido["quadro_rosto"] = "fala_a"
	pedido["altura"] = "alto"
	var antes := pedido.duplicate()
	var montado: Dictionary = PaperDoll.montar(pedido)
	igual(pedido, antes, "o quadro não entra na aparência permanente")
	var cabecas := _cabecas(montado["usados"])
	igual(cabecas.size(), 1, "uma cabeça na fala")
	verdadeiro(cabecas[0].ends_with("animacoes/rosto/m/irritado/fala_a.png"), cabecas[0])
	verdadeiro(montado["usados"].has(CatalogoPaper.oculos(true, "m")), "óculos")
	verdadeiro(montado["usados"].has(CatalogoPaper.barba_de(pedido)), "barba longa")
	verdadeiro(montado["usados"].has(CatalogoPaper.cabelo_tras("m", "longo")), "cabelo de trás")
	var feliz := pedido.duplicate()
	feliz["expressao"] = "feliz"
	var troca := _cabecas(PaperDoll.montar(feliz)["usados"])
	igual(troca.size(), 1, "troca a cabeça, não empilha")
	verdadeiro(troca[0].ends_with("animacoes/rosto/m/feliz/fala_a.png"), "a fala acompanha a expressão nova")
	var caminho := CatalogoPaper.cabeca_do_quadro("m", "cansado", "piscar_fechado")
	var ponto := _pixel_da_mascara(caminho)
	verdadeiro(ponto.x >= 0, "máscara do piscar")
	var medio := _base()
	medio["cabelo"] = "careca"
	medio["expressao"] = "cansado"
	medio["quadro_rosto"] = "piscar_fechado"
	medio["pele"] = "f2b48a"
	var clara: Image = PaperDoll.montar(medio)["imagem"]
	var escura := medio.duplicate()
	escura["pele"] = "5a3a24"
	var pele_escura: Image = PaperDoll.montar(escura)["imagem"]
	var pintada := medio.duplicate()
	pintada["cores_personalizadas"] = []
	var original: Image = PaperDoll.montar(pintada)["imagem"]
	var fonte := PaperDoll.carregar(caminho)
	verdadeiro(clara.get_pixel(ponto.x, ponto.y) != pele_escura.get_pixel(ponto.x, ponto.y), "pele do quadro")
	igual(original.get_pixel(ponto.x, ponto.y), fonte.get_pixel(ponto.x, ponto.y), "Pintada conserva o PNG")
	var alta := medio.duplicate()
	alta["altura"] = "alto"
	var subiu: Image = PaperDoll.montar(alta)["imagem"]
	igual(subiu.get_pixel(ponto.x, ponto.y - 14), clara.get_pixel(ponto.x, ponto.y), "alto sobe o quadro")
	var baixa := medio.duplicate()
	baixa["altura"] = "baixo"
	var desceu: Image = PaperDoll.montar(baixa)["imagem"]
	igual(desceu.get_pixel(ponto.x, ponto.y + 14), clara.get_pixel(ponto.x, ponto.y), "baixo desce o quadro")


func test_reaproveita_imagem_carregada_e_recolorida() -> void:
	var caminho := CatalogoPaper.cabeca_do_quadro("f", "neutro", "fala_o")
	var primeira := PaperDoll.carregar(caminho)
	var segunda := PaperDoll.carregar(caminho)
	verdadeiro(primeira == segunda, "o PNG não é relido")
	var a := _base()
	a["sexo"] = "f"
	a["quadro_rosto"] = "fala_o"
	var montada: Image = PaperDoll.montar(a)["imagem"]
	verdadeiro(PaperDoll.montar(a)["imagem"] == montada, "a montagem reaproveita a recoloração")
	a["pele"] = "5a3a24"
	verdadeiro(PaperDoll.montar(a)["imagem"] != montada, "outra pele não reusa o resultado")


func test_piscar_fala_e_encerramento_sem_empilhar_relogio() -> void:
	var a := ControladorExpressao.new()
	var b := ControladorExpressao.new()
	a.definir_semente(1)
	b.definir_semente(99)
	var espera_a := a.espera_do_piscar()
	var espera_b := b.espera_do_piscar()
	verdadeiro(absf(espera_a - espera_b) > 0.05, "cada um pisca no seu tempo")
	var curto := minf(espera_a, espera_b)
	a.avancar_rosto(curto + 0.01)
	b.avancar_rosto(curto + 0.01)
	verdadeiro(a.esta_piscando() != b.esta_piscando(), "não piscam juntos")
	var boca := ControladorExpressao.new()
	boca.definir_semente(4)
	boca.comecar_fala()
	boca.comecar_fala()
	boca.comecar_fala()
	igual(boca.quadro_rosto(), "fala_a", "começa em A")
	verdadeiro(not boca.avancar_rosto(0.05), "um relógio só ainda está no A")
	verdadeiro(boca.avancar_rosto(0.07), "passa para O")
	igual(boca.quadro_rosto(), "fala_o", "fala O")
	verdadeiro(boca.avancar_rosto(0.09), "fecha a boca")
	igual(boca.quadro_rosto(), "base", "volta à expressão no meio da frase")
	verdadeiro(boca.disparar_piscar(), "piscar no meio da fala")
	verdadeiro(not boca.disparar_piscar(), "não empilha outro piscar")
	igual(boca.quadro_rosto(), "piscar_meio", "o piscar toma a vez")
	boca.avancar_rosto(0.055)
	igual(boca.quadro_rosto(), "piscar_fechado", "olho fechado")
	boca.avancar_rosto(0.095)
	igual(boca.quadro_rosto(), "piscar_meio", "abre de novo")
	boca.avancar_rosto(0.055)
	igual(boca.quadro_rosto(), "base", "retoma o quadro da fala que foi interrompido")
	verdadeiro(boca.esta_falando(), "a fala continua")
	boca.definir_expressao("cansado")
	boca.parar_fala()
	igual(boca.expressao_atual(), "cansado", "não restaura a emoção antiga")
	igual(boca.quadro_rosto(), "base", "a boca para na expressão atual")
	var prazo := ControladorExpressao.new()
	prazo.definir_semente(7)
	prazo.definir_expressao("irritado")
	prazo.comecar_fala(0.2)
	prazo.definir_expressao("feliz")
	verdadeiro(prazo.avancar_rosto(0.19), "ainda fala")
	verdadeiro(prazo.esta_falando(), "o prazo não acabou")
	igual(prazo.expressao_atual(), "feliz", "a emoção nova segue durante a fala")
	prazo.avancar_rosto(0.02)
	verdadeiro(not prazo.esta_falando(), "o diálogo acabou")
	igual(prazo.quadro_rosto(), "base", "volta ao rosto feliz, não ao irritado")
	igual(prazo.expressao_atual(), "feliz", "a expressão do fim é a atual")


func test_figura_fala_na_expressao_atual_e_solta_o_no() -> void:
	var figura := FiguraPersonagem.new()
	var dados := _base()
	figura.definir(dados)
	figura.definir_expressao("irritado")
	figura.comecar_fala()
	figura.definir_expressao("cansado")
	igual(str(dados.get("quadro_rosto", "")), "", "animação fora do save")
	igual(figura.expressao_atual(), "cansado", "a figura trocou o rosto")
	var visual := dados.duplicate()
	visual["expressao"] = "cansado"
	visual["quadro_rosto"] = "fala_a"
	var esperado: Image = PaperDoll.montar(visual)["imagem"]
	var irritado := visual.duplicate()
	irritado["expressao"] = "irritado"
	var outro: Image = PaperDoll.montar(irritado)["imagem"]
	var ponto := _pixel_diferente(esperado, outro)
	verdadeiro(ponto.x >= 0, "as falas irritada e cansada diferem")
	igual(figura.textura().get_image().get_pixel(ponto.x, ponto.y), esperado.get_pixel(ponto.x, ponto.y), "a boca usa a expressão cansada")
	figura.parar_fala()
	igual(figura.expressao_atual(), "cansado", "parar não volta ao irritado")
	figura.free()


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


func _pixel_diferente(a: Image, b: Image) -> Vector2i:
	for y in a.get_height():
		for x in a.get_width():
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				return Vector2i(x, y)
	return Vector2i(-1, -1)
