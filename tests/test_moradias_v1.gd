extends "res://tests/caso_de_teste.gd"
## Moradias V1 candidatas: período, região, troca de móvel, âncoras e fallback.


func test_periodos_seguem_o_relogio_existente() -> void:
	igual(CatalogoMoradiasV1.periodo_de(7 * 60), "manha", "07:00")
	igual(CatalogoMoradiasV1.periodo_de(8 * 60 + 59), "manha", "08:59")
	igual(CatalogoMoradiasV1.periodo_de(9 * 60), "dia", "09:00")
	igual(CatalogoMoradiasV1.periodo_de(16 * 60 + 59), "dia", "16:59")
	igual(CatalogoMoradiasV1.periodo_de(17 * 60), "tarde", "17:00")
	igual(CatalogoMoradiasV1.periodo_de(18 * 60 + 59), "tarde", "18:59")
	igual(CatalogoMoradiasV1.periodo_de(19 * 60), "noite", "19:00")
	igual(CatalogoMoradiasV1.periodo_de(23 * 60), "noite", "23:00")


func test_regiao_nao_finge_paisagem() -> void:
	igual(CatalogoMoradiasV1.id_regiao("brasil", "Paraíba"), "paraiba", "paraíba")
	igual(CatalogoMoradiasV1.id_regiao("brasil", "São Paulo"), "sao_paulo", "são paulo")
	igual(CatalogoMoradiasV1.id_regiao("brasil", "Amazonas"), "amazonas", "amazonas")
	igual(CatalogoMoradiasV1.id_regiao("brasil", "Rio de Janeiro"), "", "rio sem arte")
	igual(CatalogoMoradiasV1.id_regiao("eua", "Califórnia"), "", "fora do brasil")
	igual(CatalogoMoradiasV1.caminho_paisagem("", "dia"), "", "sem caminho inventado")
	verdadeiro(CatalogoMoradiasV1.caminho_paisagem("paraiba", "noite").ends_with("paraiba/noite.png"), "noite paraíba")


func test_conversao_uniforme_do_canvas() -> void:
	igual(CatalogoMoradiasV1.CANVAS, Vector2(1024, 474), "canvas fonte")
	igual(CatalogoMoradiasV1.PALCO, Vector2(844, 390), "palco")
	var escala := CatalogoMoradiasV1.escala()
	verdadeiro(absf(escala - 844.0 / 1024.0) < 0.0001, "escala única pela largura")
	igual(CatalogoMoradiasV1.para_palco(Vector2(1024, 0)).x, 844.0, "largura convertida")
	igual(CatalogoMoradiasV1.para_palco(Vector2(500, 415)), Vector2(412, 342), "pé da quitinete em pixel inteiro")
	var altura := 474.0 * escala
	verdadeiro(absf(altura - 390.0) < 1.0, "altura cabe no palco")


func test_troca_independente_de_mobilia() -> void:
	var base := CatalogoMoradiasV1.layout_inicial()
	var pecas_a := CatalogoMoradiasV1.pecas("quitinete", base)
	var so_cama := base.duplicate(true)
	so_cama["cama"] = 4
	var pecas_b := CatalogoMoradiasV1.pecas("quitinete", so_cama)
	igual(_id_slot(pecas_a, "cama"), "cama/01_colchao", "cama inicial")
	igual(_id_slot(pecas_b, "cama"), "cama/04_premium", "cama premium")
	igual(_id_slot(pecas_a, "computador"), _id_slot(pecas_b, "computador"), "computador intacto")
	igual(_id_slot(pecas_a, "geladeira"), _id_slot(pecas_b, "geladeira"), "geladeira intacta")
	igual(_id_slot(pecas_a, "cadeira"), _id_slot(pecas_b, "cadeira"), "cadeira intacta")
	igual(str(CatalogoMoradiasV1.estrutura("quitinete").get("arquivo", "")), "assets/art/moradias/v1/estrutura/quitinete.png", "estrutura permanece")
	var so_pc := base.duplicate(true)
	so_pc["computador"] = 3
	igual(_id_slot(CatalogoMoradiasV1.pecas("quitinete", so_pc), "computador"), "computador/03_duplo", "pc independente")
	igual(_id_slot(CatalogoMoradiasV1.pecas("quitinete", so_pc), "cama"), "cama/01_colchao", "cama intacta")


func test_niveis_compartilham_canvas_e_ancora() -> void:
	for familia in [
		CatalogoMoradiasV1.NIVEIS_CAMA,
		CatalogoMoradiasV1.NIVEIS_COMPUTADOR,
		CatalogoMoradiasV1.NIVEIS_GELADEIRA,
		CatalogoMoradiasV1.NIVEIS_CADEIRA,
	]:
		var canvas := CatalogoMoradiasV1._vetor(CatalogoMoradiasV1.objeto(familia[0]).get("canvas", []))
		var ancora := CatalogoMoradiasV1._vetor(CatalogoMoradiasV1.objeto(familia[0]).get("ancora", []))
		for id in familia:
			var ficha := CatalogoMoradiasV1.objeto(id)
			igual(CatalogoMoradiasV1._vetor(ficha.get("canvas", [])), canvas, id + " canvas")
			igual(CatalogoMoradiasV1._vetor(ficha.get("ancora", [])), ancora, id + " âncora")
			verdadeiro(ResourceLoader.exists("res://" + str(ficha.get("arquivo", ""))), id + " arquivo")


func test_ancoras_e_areas_no_palco() -> void:
	var pecas := CatalogoMoradiasV1.pecas("quitinete", CatalogoMoradiasV1.layout_inicial())
	verdadeiro(pecas.size() >= 8, "quitinete inicial tem móveis")
	for peca in pecas:
		var pos := CatalogoMoradiasV1.posicao_objeto(peca)
		var tam := CatalogoMoradiasV1.tamanho_objeto(peca)
		var area := CatalogoMoradiasV1.area_interacao(peca)
		verdadeiro(tam.x > 0.0 and tam.y > 0.0, str(peca["id"]) + " tamanho")
		verdadeiro(area.size.x > 0.0 and area.size.y > 0.0, str(peca["id"]) + " área")
		verdadeiro(pos.x + tam.x > 0.0 and pos.y + tam.y > 0.0, str(peca["id"]) + " entra no palco")
		igual(int(peca["camada"]) > 1, true, str(peca["slot"]) + " camada")
	var mesa := _peca(pecas, "mesa")
	var pc := _peca(pecas, "computador")
	verdadeiro(pc["pe_fonte"].y < mesa["pe_fonte"].y, "computador apoia acima da mesa")
	var pe := CatalogoMoradiasV1.pe_personagem("quitinete")
	verdadeiro(pe.y > 300.0 and pe.y < 380.0, "pés no piso convertido")


func test_tres_moradias_e_piloto_fora_do_paper_doll() -> void:
	igual(CatalogoMoradiasV1.MORADIAS.size(), 3, "três moradias")
	for id in CatalogoMoradiasV1.MORADIAS:
		verdadeiro(not CatalogoMoradiasV1.estrutura(id).is_empty(), id)
		verdadeiro(ResourceLoader.exists("res://" + str(CatalogoMoradiasV1.estrutura(id).get("arquivo", ""))), id + " png")
	igual(int(CatalogoMoradiasV1.manifesto().get("pronto_paper_doll", 1)), 0, "piloto não é paper doll")
	igual(CatalogoMoradiasV1.manifesto().get("objetos", {}).size(), 32, "32 objetos")
	verdadeiro(CatalogoMoradiasV1.pecas("apartamento", CatalogoMoradiasV1.layout_melhorado()).size() >= 6, "apartamento mobiliado")
	verdadeiro(_id_slot(CatalogoMoradiasV1.pecas("casa", CatalogoMoradiasV1.layout_inicial()), "sofa") != "", "casa tem sofá")


func test_iluminacao_por_periodo() -> void:
	igual(CatalogoMoradiasV1.cor_periodo("dia"), Color.WHITE, "dia sem tinta")
	verdadeiro(CatalogoMoradiasV1.cor_periodo("noite").b > CatalogoMoradiasV1.cor_periodo("noite").r, "noite azulada")
	verdadeiro(CatalogoMoradiasV1.cor_periodo("tarde").r > CatalogoMoradiasV1.cor_periodo("tarde").b, "tarde quente")
	verdadeiro(CatalogoMoradiasV1.cor_periodo("manha") != Color.WHITE, "manhã tem tom")


func test_save_e_economia_intactos() -> void:
	igual(GameState.SCHEMA_VERSION, 16, "schema 16 (estudos do DevLab, ADR 0019)")
	var s := GameState.new()
	verdadeiro(not s.to_dict().has("mobilia"), "sem campo de mobília no save")
	verdadeiro(not s.to_dict().has("moradia"), "sem campo de moradia no save")


func _id_slot(pecas: Array, slot: String) -> String:
	for peca in pecas:
		if str(peca["slot"]) == slot:
			return str(peca["id"])
	return ""


func _peca(pecas: Array, slot: String) -> Dictionary:
	for peca in pecas:
		if str(peca["slot"]) == slot:
			return peca
	return {}
