extends "res://tests/caso_de_teste.gd"
## Mapeamento, textura, fallback e save dos pets V2. IDs de gameplay não mudam.


func test_mapa_cobre_todas_as_racas_reais() -> void:
	var esperados := {
		"caramelo": "caramelo",
		"pug": "pug",
		"golden": "golden",
		"salsicha": "salsicha",
		"laranja": "laranja",
		"frajola": "frajola",
		"siames": "siames",
		"persa": "persa",
		"peixe": "peixinho",
	}
	igual(CatalogoPets.ids_reais(), ["peixe", "laranja", "frajola", "siames", "persa", "caramelo", "pug", "golden", "salsicha"], "ids reais")
	for raca in esperados:
		igual(CatalogoPets.chave_arte(raca), esperados[raca], raca)
		verdadeiro(FileAccess.file_exists(CatalogoPets.caminho_sprite_v2(raca)), "sprite " + raca)
		verdadeiro(FileAccess.file_exists(CatalogoPets.caminho_icone_v2(raca)), "icone " + raca)
		verdadeiro(FileAccess.file_exists(CatalogoPets.caminho_antigo(raca)), "rollback " + raca)
	igual(CatalogoPets.chave_arte("peixinho"), "", "chave artística não é id de save")
	igual(Catalogo.RACAS["peixe"][0]["id"], "peixe", "id do peixe no catálogo")
	igual(Catalogo.RACAS["peixe"][0]["nome"], "Peixinho", "nome de tela")


func test_sem_pet_nao_tem_textura() -> void:
	igual(CatalogoPets.sprite(""), null, "sprite vazio")
	igual(CatalogoPets.icone(""), null, "icone vazio")
	igual(Catalogo.descrever_pet({}), "Sem pet")
	var vitrine := Vitrine.new()
	vitrine.mostrar(Catalogo.personagem_padrao(), {}, "Dev")
	verdadeiro(not vitrine._pet.visible, "vitrine sem pet")
	igual(vitrine._pet.texture, null, "sem textura")
	vitrine.free()


func test_texturas_v2_tem_tamanho_do_contrato() -> void:
	CatalogoPets.limpar_cache()
	CatalogoPets.simular_ausencia_v2 = false
	for raca in CatalogoPets.ids_reais():
		var sprite := CatalogoPets.sprite(raca)
		var icone := CatalogoPets.icone(raca)
		verdadeiro(sprite != null, "sprite " + raca)
		verdadeiro(icone != null, "icone " + raca)
		igual(Vector2i(sprite.get_size()), Vector2i(128, 112), "sprite 128x112 " + raca)
		igual(Vector2i(icone.get_size()), Vector2i(80, 80), "icone 80x80 " + raca)
		verdadeiro(CatalogoPets.sprite_v2(raca), "v2 " + raca)
		igual(CatalogoPets.sprite(raca), sprite, "cache " + raca)


func test_vitrine_alinha_ancora_ao_chao() -> void:
	var aparencia := Catalogo.personagem_padrao()
	aparencia["cabelo"] = "curto"
	aparencia["peca"] = "camiseta"
	aparencia["barba_estilo"] = "nenhuma"
	var vitrine := Vitrine.new()
	vitrine.mostrar(aparencia, {"tipo": "cachorro", "raca": "caramelo", "nome": ""}, "Dev e Caramelo")
	verdadeiro(vitrine._figura.usa_paper(), "paper doll")
	var chao := vitrine._figura.position.y + float(ContratoPersonagem.pes().y)
	igual(vitrine._pet.size, CatalogoPets.TAMANHO_SPRITE, "sprite nativo")
	igual(vitrine._pet.position.y + CatalogoPets.ANCORA.y, chao, "âncora no chão")
	igual(vitrine._pet.stretch_mode, TextureRect.STRETCH_KEEP, "sem deformar")
	vitrine.mostrar(aparencia, {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"}, "Dev e Nemo")
	verdadeiro(not vitrine._pet.visible, "fallback sem aquário no chão do palco")
	igual(vitrine.aquarios_visiveis(), 0, "sem aquário duplicado no fallback")
	igual(CatalogoPets.chave_arte("peixe"), "peixinho", "peixe usa peixinho")
	aparencia["altura"] = "baixo"
	vitrine.mostrar(aparencia, {"tipo": "gato", "raca": "laranja", "nome": ""}, "Dev e Laranja")
	var chao_baixo := vitrine._figura.position.y + float(ContratoPersonagem.pes().y)
	igual(chao_baixo, chao, "altura não move o chão")
	igual(vitrine._pet.position.y + CatalogoPets.ANCORA.y, chao_baixo, "pet baixo no mesmo chão")
	aparencia["altura"] = "alto"
	vitrine.mostrar(aparencia, {"tipo": "gato", "raca": "persa", "nome": ""}, "Dev e Persa")
	igual(vitrine._pet.position.y + CatalogoPets.ANCORA.y, chao, "pet alto no mesmo chão")
	vitrine.free()


func test_fallback_usa_png_antigo_com_diagnostico() -> void:
	CatalogoPets.limpar_cache()
	CatalogoPets.simular_ausencia_v2 = true
	var tex := CatalogoPets.sprite("caramelo")
	verdadeiro(tex != null, "fallback carrega")
	verdadeiro(not CatalogoPets.sprite_v2("caramelo"), "não marca v2")
	igual(Vector2i(tex.get_size()), Vector2i(44, 34), "png antigo 44x34")
	verdadeiro(CatalogoPets.diagnosticos().size() > 0, "diagnóstico")
	var peixe := CatalogoPets.sprite("peixe")
	verdadeiro(peixe != null, "fallback peixe")
	igual(Vector2i(peixe.get_size()), Vector2i(44, 34), "peixe antigo")
	CatalogoPets.simular_ausencia_v2 = false
	CatalogoPets.limpar_cache()
	igual(Vector2i(CatalogoPets.sprite("caramelo").get_size()), Vector2i(128, 112), "volta ao v2")


func test_save_anterior_preserva_ids_e_nome() -> void:
	var antigo := {
		"schema_version": 13,
		"nome": "Lia",
		"pet": {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"},
	}
	var s := GameState.from_dict(antigo)
	igual(s.pet["tipo"], "peixe")
	igual(s.pet["raca"], "peixe")
	igual(s.pet["nome"], "Nemo")
	igual(GameState.SCHEMA_VERSION, 16, "schema com necessidades, progressão e estudos")
	verdadeiro(s.pet.has("necessidades"), "save antigo ganha déficits")
	igual(s.pet["raca"], "peixe")
	var de_volta := GameState.from_dict(s.to_dict())
	igual(de_volta.pet, s.pet, "roundtrip")
	igual(CatalogoPets.chave_arte(str(de_volta.pet["raca"])), "peixinho")
	var sem := GameState.from_dict({"schema_version": 13, "pet": {}})
	verdadeiro(sem.pet.is_empty(), "save sem pet")
	var v1 := GameState.from_dict({"schema_version": 1, "regiao": "PB"})
	igual(v1.pet["raca"], "caramelo", "migração antiga continua caramelo")
