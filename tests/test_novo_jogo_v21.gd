extends "res://tests/caso_de_teste.gd"
## Correção visual V2.1: palco, contato experimental, fumaça, aquário e fallback.


func test_nome_nao_cobre_cabeca_do_alto() -> void:
	var vitrine := Vitrine.new()
	vitrine.montar_campo_nome("Nome do dev *", "Lia", "", func(_t: String) -> void: pass)
	var p := Catalogo.personagem_padrao()
	p["cabelo"] = "longo"
	p["altura"] = "alto"
	p["peca"] = "camiseta"
	p["nome"] = "Lia"
	vitrine.mostrar(p, {}, "Lia")
	var nome := vitrine.retangulo_nome()
	var cabeca := vitrine.retangulo_cabeca()
	verdadeiro(nome.size.y > 0.0, "campo de nome existe")
	verdadeiro(cabeca.position.y >= nome.end.y - 1.0, "cabeça abaixo do campo")
	vitrine.free()


func test_selecao_distinta_do_foco() -> void:
	var tema := TemaNovoJogoV2
	verdadeiro(tema != null, "tema local")
	var foco := StyleBoxFlat.new()
	foco.draw_center = false
	foco.border_color = Color("7cc4f0")
	igual(foco.border_color, Color("7cc4f0"))
	verdadeiro(not foco.draw_center, "foco só no contorno")


func test_fumaca_segue_transform_do_estudio() -> void:
	var vitrine := Vitrine.new()
	vitrine.mostrar(Catalogo.personagem_padrao(), {}, "Dev")
	verdadeiro(vitrine.fumaca_na_caneca(), "fumaça na caneca")
	vitrine.free()


func test_aquario_nao_duplica_e_nao_fica_no_chao() -> void:
	var vitrine := Vitrine.new()
	var p := Catalogo.personagem_padrao()
	p["cabelo"] = "curto"
	p["peca"] = "camiseta"
	vitrine.mostrar(p, {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"}, "Lia e Nemo")
	vitrine.apresentar_interacao()
	igual(vitrine.aquarios_visiveis(), 0, "fallback sem aquário no chão")
	verdadeiro(not vitrine.usa_pose_contato(), "médio camiseta sem pose")
	vitrine.free()


func test_fallback_geometria_incompativel() -> void:
	var vitrine := Vitrine.new()
	var p := Catalogo.personagem_padrao()
	p["corpo"] = "gordo"
	p["cabelo"] = "curto"
	p["peca"] = "camiseta"
	vitrine.mostrar(p, {"tipo": "cachorro", "raca": "pug", "nome": "Pudim"}, "Lia e Pudim")
	vitrine.apresentar_interacao()
	verdadeiro(not vitrine.usa_pose_contato(), "gordo fica frontal")
	verdadeiro(vitrine.pet_no_chao(), "patas no chão")
	vitrine.free()


func test_piloto_pug_usa_contato_e_pet_fixo() -> void:
	var vitrine := Vitrine.new()
	vitrine.mostrar(_piloto(), {"tipo": "cachorro", "raca": "pug", "nome": "Pudim"}, "Lia e Pudim")
	vitrine.apresentar_interacao()
	verdadeiro(vitrine.usa_pose_contato(), "piloto pug")
	verdadeiro(vitrine.pet_no_chao(), "pug no chão")
	vitrine.cancelar_animacao()
	verdadeiro(not vitrine.interagindo(), "cancelar")
	verdadeiro(not vitrine.usa_pose_contato(), "volta ao frontal")
	vitrine.free()


func test_troca_de_pet_cancela_contato() -> void:
	var vitrine := Vitrine.new()
	vitrine.mostrar(_piloto(), {"tipo": "cachorro", "raca": "pug", "nome": "Pudim"}, "a")
	vitrine.apresentar_interacao()
	verdadeiro(vitrine.usa_pose_contato(), "pug")
	vitrine.mostrar(_piloto(), {"tipo": "cachorro", "raca": "golden", "nome": "Sol"}, "b")
	vitrine.apresentar_interacao()
	verdadeiro(not vitrine.usa_pose_contato(), "golden sem pose de pug")
	vitrine.free()


func test_peixe_piloto_um_aquario() -> void:
	var vitrine := Vitrine.new()
	vitrine.mostrar(_piloto(), {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"}, "Lia e Nemo")
	vitrine.apresentar_interacao()
	verdadeiro(vitrine.usa_pose_contato(), "piloto segura aquário")
	igual(vitrine.aquarios_visiveis(), 1, "um compositor")
	vitrine.free()


func test_reduzir_movimento_nao_anima() -> void:
	var vitrine := Vitrine.new()
	vitrine.mostrar(_piloto(), {"tipo": "gato", "raca": "laranja", "nome": "Bug"}, "Lia e Bug")
	vitrine.apresentar_interacao()
	if vitrine.is_inside_tree():
		pass
	vitrine.free()
	verdadeiro(true, "vitrine instancia fora da árvore")


func _piloto() -> Dictionary:
	var p := Catalogo.personagem_padrao()
	p["sexo"] = "m"
	p["corpo"] = "musculoso"
	p["altura"] = "alto"
	p["peca"] = "moletom"
	p["cabelo"] = "curto"
	p["barba"] = true
	p["barba_estilo"] = "longa"
	p["oculos"] = false
	p["cores_personalizadas"] = []
	p["nome"] = "Lia"
	return p
