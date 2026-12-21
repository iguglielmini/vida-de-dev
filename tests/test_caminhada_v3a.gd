extends "res://tests/caso_de_teste.gd"
## Piloto candidato de caminhada V3A. Sem casa jogável e sem troca de aparência.


func test_so_os_dois_pilotos_exatos_tem_preset() -> void:
	CatalogoCaminhadaV3A.recarregar()
	igual(CatalogoCaminhadaV3A.preset_de(CatalogoCaminhadaV3A.aparencia_piloto("m")), "m_medio_medio_camiseta_curto", "piloto masculino")
	igual(CatalogoCaminhadaV3A.preset_de(CatalogoCaminhadaV3A.aparencia_piloto("f")), "f_medio_medio_camiseta_curto", "piloto feminino")
	var cobertura := CatalogoCaminhadaV3A.cobertura()
	igual(cobertura.size(), 72, "matriz de 72 geometrias")
	var candidatos := 0
	for item in cobertura:
		if str(item.get("estado", "")).begins_with("candidato"):
			candidatos += 1
	igual(candidatos, 2, "dois candidatos")


func test_aparencia_divergente_nao_ganha_pose() -> void:
	var base := CatalogoCaminhadaV3A.aparencia_piloto("m")
	var moletom := base.duplicate(true)
	moletom["peca"] = "moletom"
	igual(CatalogoCaminhadaV3A.preset_de(moletom), "", "moletom sem pose")
	var alto := base.duplicate(true)
	alto["altura"] = "alto"
	igual(CatalogoCaminhadaV3A.preset_de(alto), "", "altura sem pose")
	var longo := base.duplicate(true)
	longo["cabelo"] = "longo"
	igual(CatalogoCaminhadaV3A.preset_de(longo), "", "cabelo sem pose")
	var oculos := base.duplicate(true)
	oculos["oculos"] = true
	igual(CatalogoCaminhadaV3A.preset_de(oculos), "", "óculos sem pose")
	var barba := base.duplicate(true)
	barba["barba"] = true
	barba["barba_estilo"] = "curta"
	igual(CatalogoCaminhadaV3A.preset_de(barba), "", "barba sem pose")
	var pintada := base.duplicate(true)
	pintada["cores_personalizadas"] = ["cor_roupa"]
	igual(CatalogoCaminhadaV3A.preset_de(pintada), "", "recoloração sem pose")
	var gordo := base.duplicate(true)
	gordo["corpo"] = "gordo"
	igual(CatalogoCaminhadaV3A.preset_de(gordo), "", "físico sem pose")


func test_fase_segue_a_distancia_em_qualquer_fps() -> void:
	for fps in [30, 60, 120, 144]:
		var rota := MotorRotaPetV2.new()
		var origem := Vector2(540.0, 342.0)
		var alvo := Vector2(700.0, 342.0)
		var vel := CatalogoCaminhadaV3A.velocidade("direita")
		verdadeiro(rota.iniciar(1, PackedVector2Array([alvo]), vel), "rota %d" % fps)
		var pe := origem
		var fase := 0.0
		var dt := 1.0 / float(fps)
		var passos := 0
		var andou := false
		while rota.em_rota() and passos < fps * 4:
			var anterior := pe
			pe = rota.avancar(pe, dt, false)
			var distancia := pe.distance_to(anterior)
			if distancia > 0.0:
				andou = true
				fase = CatalogoCaminhadaV3A.avancar_fase(fase, distancia, vel)
			passos += 1
		verdadeiro(andou, "deslocou a %d fps" % fps)
		verdadeiro(pe.distance_to(alvo) < 0.05, "chegou a %d fps" % fps)
		verdadeiro(fase > 0.8, "fase avançou com a distância a %d fps" % fps)
		var quadro := CatalogoCaminhadaV3A.quadro_de_fase(fase, false)
		verdadeiro(quadro >= 0 and quadro < 4, "quadro no ciclo a %d fps" % fps)
		igual(CatalogoCaminhadaV3A.quadro_de_fase(fase, true), 0, "reduzir congela a passada a %d fps" % fps)


func test_pausa_nao_desloca_nem_avanca_fase() -> void:
	var rota := MotorRotaPetV2.new()
	var origem := Vector2(540.0, 342.0)
	verdadeiro(rota.iniciar(2, PackedVector2Array([Vector2(700.0, 342.0)]), 180.0), "rota")
	var pe := rota.avancar(origem, 1.0 / 60.0, true)
	igual(pe, origem, "pausa segura o pé")
	igual(CatalogoCaminhadaV3A.avancar_fase(0.4, 0.0, 180.0), 0.4, "sem distância a fase fica")


func test_arquivos_do_piloto_existem_e_a_casa_pode_andar() -> void:
	for preset in CatalogoCaminhadaV3A.PRESETS:
		igual(CatalogoCaminhadaV3A.ausentes(preset).size(), 0, preset + " completo")
	var casa := FileAccess.get_file_as_string("res://scenes/casa/casa.gd")
	verdadeiro(casa.contains("ativar_circulacao"), "casa liga circulação candidata")
	var moradores := FileAccess.get_file_as_string("res://ui/moradores.gd")
	verdadeiro(moradores.contains("definir_caminhada"), "moradores pedem a pose ao compositor único")
	igual(CatalogoCaminhadaV3A.direcao_do_vetor(Vector2(10, 1)), "direita", "vetor lateral")
	igual(CatalogoCaminhadaV3A.direcao_do_vetor(Vector2(-10, 1)), "esquerda", "vetor esquerda")
	igual(CatalogoCaminhadaV3A.direcao_do_vetor(Vector2(1, 10)), "frente", "vetor frente")
	igual(CatalogoCaminhadaV3A.direcao_do_vetor(Vector2(1, -10)), "costas", "vetor costas")
