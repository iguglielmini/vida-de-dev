extends "res://tests/caso_de_teste.gd"
## Correções candidatas da quitinete: caixas no piso e potes separados.


func test_potes_ficam_lado_a_lado_nas_tres_moradias() -> void:
	CatalogoMoradiasV1.recarregar()
	for moradia in CatalogoMoradiasV1.MORADIAS:
		var pecas := CatalogoMoradiasV1.pecas(moradia, CatalogoMoradiasV1.layout_inicial())
		var agua := _peca(pecas, "agua")
		var comida := _peca(pecas, "comida")
		verdadeiro(not agua.is_empty() and not comida.is_empty(), moradia + " tem os dois potes")
		igual(agua["pe_fonte"].y, comida["pe_fonte"].y, moradia + " bases no mesmo plano")
		var vis_agua := CatalogoMoradiasV1.retangulo_visivel_fonte(agua)
		var vis_comida := CatalogoMoradiasV1.retangulo_visivel_fonte(comida)
		igual(vis_agua.end.y, vis_comida.end.y, moradia + " bases visíveis alinhadas")
		var folga := vis_comida.position.x - vis_agua.end.x
		verdadeiro(folga >= 12.0, moradia + " folga visível entre potes")
		verdadeiro(vis_agua.size.x >= 50.0 and vis_comida.size.x >= 50.0, moradia + " largura real dos potes")
		verdadeiro(str(agua["slot"]) != str(comida["slot"]), moradia + " potes independentes")


func test_caixas_apoiam_no_piso_sem_bloquear_a_porta() -> void:
	CatalogoMoradiasV1.recarregar()
	var pecas := CatalogoMoradiasV1.pecas("quitinete", CatalogoMoradiasV1.layout_inicial())
	var caixas := _peca(pecas, "caixas")
	var geladeira := _peca(pecas, "geladeira")
	verdadeiro(not caixas.is_empty(), "caixas no layout inicial")
	var vis := CatalogoMoradiasV1.retangulo_visivel_fonte(caixas)
	var piso: Array = CatalogoMoradiasV1.estrutura("quitinete").get("piso", [])
	var fundo := int(piso[0][1])
	var frente := int(piso[2][1])
	verdadeiro(vis.end.y >= float(fundo), "base das caixas no piso")
	verdadeiro(vis.end.y <= float(frente), "caixas dentro do piso")
	igual(caixas["ancora"], Vector2(55, 115), "âncora inferior da pilha")
	verdadeiro(int(caixas["camada"]) > int(geladeira["camada"]), "caixas na frente da geladeira")
	var vao: Array = CatalogoMoradiasV1.estrutura("quitinete").get("entrada", {}).get("vao", [904, 0, 0, 0])
	verdadeiro(vis.end.x < float(int(vao[0])), "vão da porta livre")
	var vis_geladeira := CatalogoMoradiasV1.retangulo_visivel_fonte(geladeira)
	verdadeiro(vis.end.y > vis_geladeira.end.y, "pés das caixas à frente da geladeira")


func test_motor_desloca_em_qualquer_fps() -> void:
	for fps in [30, 60, 120, 144]:
		var rota := MotorRotaPetV2.new()
		var origem := Vector2(200.0, 346.0)
		var alvo := Vector2(280.0, 346.0)
		verdadeiro(rota.iniciar(1, PackedVector2Array([alvo]), 40.0), "rota %d" % fps)
		var pe := origem
		var dt := 1.0 / float(fps)
		var passos := 0
		while rota.em_rota() and passos < fps * 4:
			# Espelha o bug antigo: se a posição fosse arredondada a cada quadro,
			# 40/144 < 0,5 px e o pet não sairia do lugar.
			pe = rota.avancar(pe, dt, false)
			passos += 1
		verdadeiro(pe.distance_to(alvo) < 0.05, "chegou a %d fps" % fps)
		verdadeiro(passos > 1, "não teleportou a %d fps" % fps)
		var pe_lento := origem
		for i in fps:
			pe_lento = pe_lento.move_toward(alvo, 40.0 * dt)
		verdadeiro(pe_lento.x > origem.x + 39.0, "um segundo a %d fps desloca ~40 px" % fps)


func _peca(pecas: Array, slot: String) -> Dictionary:
	for peca in pecas:
		if str(peca["slot"]) == slot:
			return peca
	return {}
