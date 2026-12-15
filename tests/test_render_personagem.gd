extends "res://tests/caso_de_teste.gd"
## A prévia muda de verdade: corpo, altura, barba, óculos, pele e roupa.


func test_corpo_muda_a_largura_sem_esticar() -> void:
	for sexo in ["m", "f"]:
		var magro := RetratoDev.pintar({"sexo": sexo, "corpo": "magro", "altura": "medio"})
		var gordo := RetratoDev.pintar({"sexo": sexo, "corpo": "gordo", "altura": "medio"})
		verdadeiro(gordo.get_width() > magro.get_width(), "%s gordo é mais largo" % sexo)
		igual(gordo.get_height(), RetratoDev.pintar({"sexo": sexo, "corpo": "gordo", "altura": "medio"}).get_height(), "altura média estável")


func test_altura_muda_o_comprimento_e_mantem_o_chao() -> void:
	var baixo := RetratoDev.pintar({"sexo": "m", "corpo": "medio", "altura": "baixo"})
	var medio := RetratoDev.pintar({"sexo": "m", "corpo": "medio", "altura": "medio"})
	var alto := RetratoDev.pintar({"sexo": "m", "corpo": "medio", "altura": "alto"})
	verdadeiro(alto.get_height() > medio.get_height() and medio.get_height() > baixo.get_height(), "alto > médio > baixo")
	igual(baixo.get_width(), alto.get_width(), "altura não alarga o corpo")
	verdadeiro(_pe_opaco(baixo) and _pe_opaco(alto), "os pés continuam no fim da imagem")


func test_barba_e_oculos_entram_e_saem() -> void:
	var limpo := RetratoDev.pintar({"sexo": "m", "corpo": "medio", "barba": false, "oculos": false})
	var barba := RetratoDev.pintar({"sexo": "m", "corpo": "medio", "barba": true, "oculos": false})
	var oculos := RetratoDev.pintar({"sexo": "m", "corpo": "medio", "barba": false, "oculos": true})
	var ambos := RetratoDev.pintar({"sexo": "m", "corpo": "medio", "barba": true, "oculos": true})
	verdadeiro(_diferenca(limpo, barba) > 20, "a barba muda o desenho")
	verdadeiro(_diferenca(limpo, oculos) > 8, "os óculos mudam o desenho")
	verdadeiro(_diferenca(barba, ambos) > 8, "os óculos continuam com a barba")
	verdadeiro(_diferenca(oculos, ambos) > 20, "a barba continua com os óculos")
	var mulher := RetratoDev.pintar({"sexo": "f", "corpo": "gordo", "barba": true, "oculos": true})
	var mulher_sem := RetratoDev.pintar({"sexo": "f", "corpo": "gordo", "barba": false, "oculos": true})
	igual(_diferenca(mulher, mulher_sem), 0, "barba não aparece na mulher")


func test_pele_e_roupa_mudam_sem_trocar_o_outro() -> void:
	var base := {"sexo": "f", "corpo": "magro", "altura": "medio", "cor_cabelo": "1a1423", "cor_calca": "34508a"}
	var clara := RetratoDev.pintar(base.merged({"pele": "f2d0b0", "cor_roupa": "e0475a"}, true))
	var escura := RetratoDev.pintar(base.merged({"pele": "5a3a24", "cor_roupa": "e0475a"}, true))
	var outra := RetratoDev.pintar(base.merged({"pele": "5a3a24", "cor_roupa": "3f8fd6"}, true))
	verdadeiro(_diferenca(clara, escura) > 30, "a pele muda")
	verdadeiro(_diferenca(escura, outra) > 30, "a roupa muda com a mesma pele")


func test_as_24_combinacoes_desenham_pes() -> void:
	for sexo in ["m", "f"]:
		for corpo in ["magro", "medio", "musculoso", "gordo"]:
			for altura in ["baixo", "medio", "alto"]:
				var img := RetratoDev.pintar({"sexo": sexo, "corpo": corpo, "altura": altura})
				verdadeiro(img.get_width() > 40 and _pe_opaco(img), "%s %s %s" % [sexo, corpo, altura])


func _pe_opaco(img: Image) -> bool:
	var y := img.get_height() - 1
	for x in img.get_width():
		if img.get_pixel(x, y).a > 0.5:
			return true
	return false


func _diferenca(a: Image, b: Image) -> int:
	var n := 0
	var w := mini(a.get_width(), b.get_width())
	var h := mini(a.get_height(), b.get_height())
	for y in h:
		for x in w:
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				n += 1
	return n
