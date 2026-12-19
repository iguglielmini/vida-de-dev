extends "res://tests/caso_de_teste.gd"
## Os quatro cortes revisados apontam para cabelos_frontais_v2, sem trocar cabeça.


func test_catalogo_usa_os_quatro_cortes_novos() -> void:
	for sexo in ["m", "f"]:
		for cabelo in ["longo", "cacheado"]:
			igual(CatalogoPaper.cabelo_frente(sexo, cabelo), "cabelos_frontais_v2/frente/%s_%s.png" % [sexo, cabelo], "frente %s %s" % [sexo, cabelo])
			igual(CatalogoPaper.cabelo_tras(sexo, cabelo), "cabelos_frontais_v2/traseira/%s_%s.png" % [sexo, cabelo], "trás %s %s" % [sexo, cabelo])
			verdadeiro(CatalogoPaper.existe(CatalogoPaper.cabelo_frente(sexo, cabelo)), "arquivo frente")
			verdadeiro(CatalogoPaper.existe(CatalogoPaper.cabelo_tras(sexo, cabelo)), "arquivo trás")
			verdadeiro(CatalogoPaper.cabelo_disponivel(sexo, cabelo), "corte disponível")
	verdadeiro(CatalogoPaper.cabelo_frente("m", "curto").find("cabelos_frontais_v2") < 0, "curto permanece")
	igual(CatalogoPaper.cabelo_frente("m", "careca"), "", "careca sem frente")


func test_montagem_frontal_usa_as_duas_camadas_novas() -> void:
	var pedido := {
		"sexo": "f", "corpo": "medio", "altura": "alto", "cabelo": "cacheado",
		"peca": "camiseta", "oculos": true, "barba": false, "barba_estilo": "nenhuma",
	}
	var montado: Dictionary = PaperDoll.montar(pedido)
	verdadeiro((montado["ausentes"] as Array).is_empty(), "cacheado feminino fecha")
	verdadeiro((montado["usados"] as Array).has(CatalogoPaper.cabelo_frente("f", "cacheado")), "frente nova")
	verdadeiro((montado["usados"] as Array).has(CatalogoPaper.cabelo_tras("f", "cacheado")), "trás novo")
	verdadeiro(not (montado["usados"] as Array).has("colecao_aprovada/cabelos/frente/f_cacheado.png"), "não usa o corte antigo")
	var ordem := ContratoPersonagem.ordem()
	verdadeiro(ordem.find("cabelo_tras") < ordem.find("corpo"), "trás antes do corpo")
	verdadeiro(ordem.find("cabelo_frente") < ordem.find("oculos"), "frente antes dos óculos")
	var img: Image = montado["imagem"]
	igual(img.get_width(), 128, "canvas")
	igual(img.get_height(), 256, "altura canvas")
