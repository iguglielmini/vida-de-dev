extends "res://tests/caso_de_teste.gd"

func test_altura_e_corpo_mudam_silhueta_sem_mover_os_pes() -> void:
	for corpo in ["magro", "medio", "gordo"]:
		var anterior := 0
		for altura in ["baixo", "medio", "alto"]:
			var area := BonecoDev.gerar_imagem({"corpo": corpo, "altura": altura}).get_used_rect()
			verdadeiro(area.size.y > anterior, "altura cresce para " + corpo)
			igual(area.end.y, BonecoDev.LINHA_PE + 2, "pés ancorados no chão")
			anterior = area.size.y
	var magro := BonecoDev.gerar_imagem({"corpo": "magro"}).get_used_rect()
	var gordo := BonecoDev.gerar_imagem({"corpo": "gordo"}).get_used_rect()
	verdadeiro(gordo.size.x > magro.size.x, "corpo gordo tem silhueta mais larga")
