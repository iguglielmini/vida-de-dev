extends "res://tests/caso_de_teste.gd"


func test_aluguel_acompanha_custo_de_vida() -> void:
	igual(Catalogo.aluguel("brasil", "Paraíba"), 65000, "Paraíba é a base")
	igual(Catalogo.aluguel("brasil", "São Paulo"), 146000)
	igual(Catalogo.aluguel("eua", "Texas"), 139000)


func test_saldo_inicial_cobre_dois_alugueis() -> void:
	igual(Catalogo.saldo_inicial(65000), 150000)
	verdadeiro(Catalogo.saldo_inicial(146000) >= 2 * 146000)


func test_lugar_inexistente_cai_no_primeiro() -> void:
	igual(Catalogo.lugar("brasil", "Atlântida")["nome"], "São Paulo")


func test_todas_as_regioes_tem_dados_completos() -> void:
	for grupo in Catalogo.ORDEM_REGIOES:
		var r: Dictionary = Catalogo.REGIOES[grupo]
		verdadeiro(r["lugares"].size() > 0, grupo)
		for l in r["lugares"]:
			for campo in ["nome", "salario_pleno", "custo", "vagas", "remoto", "piada"]:
				verdadeiro(l.has(campo), "%s sem %s" % [l.get("nome", "?"), campo])


func test_descrever_pet() -> void:
	igual(Catalogo.descrever_pet({}), "Sem pet")
	igual(Catalogo.descrever_pet({"tipo": "cachorro", "raca": "caramelo", "nome": ""}), "Caramelo")
	igual(Catalogo.descrever_pet({"tipo": "gato", "raca": "laranja", "nome": "Bug"}), "Bug, laranja")
