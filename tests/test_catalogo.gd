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


func test_lado_negativo_das_vagas_antigas_nao_repete_anuncio() -> void:
	var s := GameState.from_dict({"schema_version": 4})
	for vaga in s.vagas:
		var lado := Catalogo.lado_negativo_da_vaga(vaga)
		verdadeiro(not lado.is_empty(), vaga["id"])
		verdadeiro(lado != vaga["requisito"], "não repete o requisito")
		verdadeiro(not vaga["descricao"].has(lado), "não repete a descrição migrada")


func test_lado_negativo_gerado_e_estavel_e_compativel_com_save() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 123
	var tipos := {}
	# Desde o Linkadão V1 o tipo vem do setor da empresa do catálogo. Os tipos possíveis são
	# os das empresas das quatro regiões jogáveis.
	var esperados := {}
	for grupo in Catalogo.ORDEM_REGIOES:
		for e in CatalogoLinkadao.para_grupo(grupo):
			esperados[CatalogoLinkadao.tipo_da_empresa(e)] = true
	for i in 200:
		var grupo: String = Catalogo.ORDEM_REGIOES[i % Catalogo.ORDEM_REGIOES.size()]
		var s := Simulation.nova_partida({"semente": 42, "regiao_grupo": grupo, "regiao_lugar": Catalogo.REGIOES[grupo]["lugares"][0]["nome"]})
		var vaga := GeradorVagas.gerar(s, rng)
		var antes := vaga.duplicate(true)
		var lado := Catalogo.lado_negativo_da_vaga(vaga)
		tipos[vaga["tipo"]] = true
		verdadeiro(Catalogo.LADO_NEGATIVO_TIPOS[vaga["tipo"]].has(lado))
		verdadeiro(lado != vaga["requisito"] and not vaga["descricao"].has(lado))
		igual(lado, Catalogo.lado_negativo_da_vaga(JSON.parse_string(JSON.stringify(vaga))))
		igual(vaga, antes, "apresentação não altera a vaga salva")
	igual(tipos.size(), esperados.size(), "cobre todos os tipos de empresa do catálogo jogável")
	for tipo in GeradorVagas.TIPOS:
		verdadeiro(Catalogo.LADO_NEGATIVO_TIPOS.has(tipo), "lado negativo para " + tipo)
	verdadeiro(not Catalogo.lado_negativo_da_vaga({}).is_empty())
	verdadeiro(not Catalogo.lado_negativo_da_vaga({"id": "antiga", "tipo": "desconhecido"}).is_empty())


func test_cabelo_feminino_nao_repete_o_masculino() -> void:
	var feminino: Array[String] = []
	for item in Catalogo.cabelos_de("f"):
		feminino.append(str(item[0]))
	var masculino: Array[String] = []
	for item in Catalogo.cabelos_de("m"):
		masculino.append(str(item[0]))
	verdadeiro(feminino.has("liso") and feminino.has("chanel") and feminino.has("rabo"))
	verdadeiro(not feminino.has("raspado") and not feminino.has("baguncado"))
	verdadeiro(masculino.has("baguncado") and masculino.has("raspado"))
	verdadeiro(not masculino.has("chanel"))
