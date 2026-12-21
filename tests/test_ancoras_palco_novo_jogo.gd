extends "res://tests/caso_de_teste.gd"
## Âncoras do palco do Novo Jogo: conversão da arte, chão, par e fumaça.


func test_conversao_usa_transform_do_estudio() -> void:
	var stage := {"floor_anchor": [155, 245], "coffee_emitter": [83, 144], "star_emitter": [279, 120]}
	var origem := AncorasPalcoNovoJogo.origem_estudio(Vector2(150, 270), Vector2(155, 245), Vector2.ONE)
	igual(origem, Vector2(-5, 25), "estúdio alinhado ao chão")
	var mapa: Dictionary = AncorasPalcoNovoJogo.mapa(stage, origem, Vector2.ONE, false)
	igual(mapa["chao_palco"], Vector2(150, 270), "chão convertido")
	igual(mapa["centro_palco"], Vector2(150, 270), "centro no holofote")
	igual(mapa["centro_holofote"], Vector2(150, 25), "holofote no eixo da arte")
	igual(mapa["origem_fumaca_cafe"], Vector2(78, 169), "caneca convertida")
	igual(mapa["posicao_personagem"], Vector2(86, 26), "pés no centro")
	var dobro := AncorasPalcoNovoJogo.para_ui(Vector2(83, 144), Vector2(-10, 50), Vector2(2, 2))
	igual(dobro, Vector2(156, 338), "escala entra na conversão")


func test_par_centraliza_no_palco() -> void:
	var stage := {"floor_anchor": [155, 245], "coffee_emitter": [83, 144], "star_emitter": [279, 120]}
	var origem := Vector2(-5, 25)
	var mapa: Dictionary = AncorasPalcoNovoJogo.mapa(stage, origem, Vector2.ONE, true)
	var pe_dev: Vector2 = mapa["pe_personagem"]
	var pe_pet: Vector2 = mapa["pe_pet"]
	var meio := (pe_dev.x + pe_pet.x) * 0.5
	igual(meio, 150.0, "meio do par no centro")
	igual(pe_dev.y, 270.0, "dev no chão")
	igual(pe_pet.y, 270.0, "pet no chão")
	verdadeiro(pe_pet.x > pe_dev.x, "pet à direita")
	verdadeiro(pe_pet.x - pe_dev.x <= 64.0, "pet perto do dev")


func test_vitrine_sem_pet_centraliza_e_apoia() -> void:
	var vitrine := Vitrine.new()
	vitrine.mostrar(_base(), {}, "Dev")
	verdadeiro(vitrine.personagem_no_chao(), "pés no chão")
	igual(vitrine._figura.position.x + 64.0, vitrine.ancora("centro_palco").x, "dev no centro")
	igual(vitrine.chao_palco(), vitrine.ancora("chao_palco").y, "chão da âncora")
	igual(vitrine._figura.size, Vector2(128, 256), "sem redimensionar")
	vitrine.free()


func test_vitrine_com_pet_centraliza_o_par() -> void:
	var vitrine := Vitrine.new()
	vitrine.mostrar(_base(), {"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"}, "Dev e Deploy")
	verdadeiro(vitrine.personagem_no_chao(), "pés no chão")
	verdadeiro(vitrine.pet_no_chao(), "patas no chão")
	var pe_dev: float = vitrine._figura.position.x + 64.0
	var pe_pet: float = vitrine._pet.position.x + CatalogoPets.ANCORA.x
	igual((pe_dev + pe_pet) * 0.5, vitrine.ancora("centro_palco").x, "par no centro")
	igual(vitrine._pet.size, CatalogoPets.TAMANHO_SPRITE, "pet nativo")
	igual(vitrine._pet.stretch_mode, TextureRect.STRETCH_KEEP, "pet sem deformar")
	vitrine.free()


func test_fumaca_sai_da_caneca_e_nao_segue_o_dev() -> void:
	var vitrine := Vitrine.new()
	vitrine.mostrar(_base(), {}, "Dev")
	verdadeiro(vitrine.fumaca_na_caneca(), "fumaça na caneca")
	verdadeiro(vitrine.fumaca_atras_do_personagem(), "fumaça atrás")
	var origem := vitrine.posicao_fumaca()
	vitrine.mostrar(_base(), {"tipo": "gato", "raca": "laranja", "nome": "Bug"}, "Dev e Bug")
	igual(vitrine.posicao_fumaca(), origem, "fumaça não segue o personagem")
	verdadeiro(vitrine.fumaca_na_caneca(), "caneca depois do pet")
	vitrine.free()


func test_setenta_e_duas_geometrias_no_chao() -> void:
	var vitrine := Vitrine.new()
	var n := 0
	for sexo in ["m", "f"]:
		for corpo in ["magro", "medio", "musculoso", "gordo"]:
			for altura in ["baixo", "medio", "alto"]:
				for peca in ["camiseta", "moletom", "camisa"]:
					var p := _base()
					p["sexo"] = sexo
					p["corpo"] = corpo
					p["altura"] = altura
					p["peca"] = peca
					vitrine.mostrar(p, {}, "Dev")
					verdadeiro(vitrine._figura.usa_paper(), "%s %s %s %s" % [sexo, corpo, altura, peca])
					verdadeiro(vitrine.personagem_no_chao(), "chão %s %s %s %s" % [sexo, corpo, altura, peca])
					igual(vitrine._figura.position.x + 64.0, vitrine.ancora("centro_palco").x, "centro")
					igual(vitrine._figura.size, Vector2(128, 256), "tamanho")
					n += 1
	igual(n, 72, "72 geometrias")
	vitrine.free()


func test_nove_pets_e_sem_pet() -> void:
	var vitrine := Vitrine.new()
	vitrine.mostrar(_base(), {}, "Dev")
	verdadeiro(not vitrine._pet.visible, "sem pet")
	verdadeiro(vitrine.personagem_no_chao(), "sem pet no chão")
	for raca in CatalogoPets.ids_reais():
		var tipo := "peixe" if str(raca) == "peixe" else ("gato" if str(raca) in ["laranja", "frajola", "siames", "persa"] else "cachorro")
		vitrine.mostrar(_base(), {"tipo": tipo, "raca": raca, "nome": "Rex"}, "Dev")
		verdadeiro(vitrine.personagem_no_chao(), raca + " dev no chão")
		if raca == "peixe":
			verdadeiro(not vitrine._pet.visible, "peixe fora do chão")
			igual(vitrine._figura.position.x + 64.0, vitrine.ancora("centro_palco").x, "peixe centraliza o dev")
		else:
			verdadeiro(vitrine.pet_no_chao(), raca + " no chão")
			igual(vitrine._pet.size, CatalogoPets.TAMANHO_SPRITE, raca + " nativo")
	vitrine.free()


func test_cabelo_barba_oculos_e_recoloracao() -> void:
	var vitrine := Vitrine.new()
	var casos: Array = [
		{"cabelo": "longo", "altura": "alto"},
		{"cabelo": "cacheado", "sexo": "f"},
		{"cabelo": "raspado"},
		{"barba": true, "barba_estilo": "longa"},
		{"barba": true, "barba_estilo": "bigode"},
		{"oculos": true},
		{"cores_personalizadas": ["cabelo", "roupa"], "cor_cabelo": "c0652a", "cor_roupa": "3f8fd6"},
	]
	for extra in casos:
		var p := _base()
		for chave in extra:
			p[chave] = extra[chave]
		vitrine.mostrar(p, {"tipo": "cachorro", "raca": "salsicha", "nome": "Rex"}, "Dev")
		verdadeiro(vitrine.personagem_no_chao(), str(extra))
		verdadeiro(vitrine.pet_no_chao(), "pet " + str(extra))
		igual(vitrine._figura.size, Vector2(128, 256), "sem escala")
	vitrine.free()


func test_contato_so_no_piloto() -> void:
	var vitrine := Vitrine.new()
	vitrine.mostrar(_base(), {"tipo": "cachorro", "raca": "pug", "nome": "Pudim"}, "a")
	vitrine.apresentar_interacao()
	verdadeiro(not vitrine.usa_pose_contato(), "médio sem pose")
	verdadeiro(vitrine.pet_no_chao(), "fallback no chão")
	vitrine.mostrar(_piloto(), {"tipo": "cachorro", "raca": "pug", "nome": "Pudim"}, "b")
	vitrine.apresentar_interacao()
	verdadeiro(vitrine.usa_pose_contato(), "piloto pug")
	verdadeiro(vitrine.pet_no_chao(), "contato no chão")
	verdadeiro(vitrine.personagem_no_chao(), "pose no chão")
	vitrine.mostrar(_piloto(), {"tipo": "cachorro", "raca": "golden", "nome": "Sol"}, "c")
	vitrine.apresentar_interacao()
	verdadeiro(not vitrine.usa_pose_contato(), "golden pendente")
	vitrine.free()


func _base() -> Dictionary:
	var p := Catalogo.personagem_padrao()
	p["cabelo"] = "curto"
	p["peca"] = "camiseta"
	p["barba"] = false
	p["barba_estilo"] = "nenhuma"
	p["oculos"] = false
	p["cores_personalizadas"] = []
	p["nome"] = "Dev"
	return p


func _piloto() -> Dictionary:
	var p := _base()
	p["sexo"] = "m"
	p["corpo"] = "musculoso"
	p["altura"] = "alto"
	p["peca"] = "moletom"
	p["cabelo"] = "curto"
	p["barba"] = true
	p["barba_estilo"] = "longa"
	p["oculos"] = false
	p["cores_personalizadas"] = []
	return p
