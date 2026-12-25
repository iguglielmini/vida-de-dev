extends "res://tests/caso_de_teste.gd"
## Moradias V1.2 candidatas: cama horizontal, estação 3/4, IDs e rollback.


func test_ids_iniciais_resolvem_revisao_na_quitinete() -> void:
	CatalogoMoradiasV1.recarregar()
	var pecas := CatalogoMoradiasV1.pecas("quitinete", CatalogoMoradiasV1.layout_inicial())
	igual(_id_slot(pecas, "cama"), "cama/01_colchao", "id da cama")
	igual(_id_slot(pecas, "mesa"), "mesa/01_simples", "id da mesa")
	igual(_id_slot(pecas, "cadeira"), "cadeira/01_madeira", "id da cadeira")
	igual(_id_slot(pecas, "computador"), "computador/01_notebook", "id do notebook")
	igual(_id_slot(pecas, "cafe"), "decoracao/caneca", "id da caneca")
	for slot in ["cama", "mesa", "cadeira", "computador", "cafe"]:
		var peca := _peca(pecas, slot)
		igual(str(peca.get("revisao", "")), "v12", slot + " revisão")
		verdadeiro(str(peca["arquivo"]).contains("objetos_revisao_v12"), slot + " arquivo v12")
		verdadeiro(ResourceLoader.exists("res://" + str(peca["arquivo"])), slot + " png")
	verdadeiro(FileAccess.file_exists("res://assets/art/moradias/v1/objetos/cama/01_colchao.png"), "rollback da cama v1")
	verdadeiro(FileAccess.file_exists("res://assets/art/moradias/v1/objetos/mesa/01_simples.png"), "rollback da mesa v1")


func test_upgrade_e_outras_moradias_ficam_no_v1() -> void:
	var so_cama := CatalogoMoradiasV1.layout_inicial()
	so_cama["cama"] = 4
	var pecas_cama := CatalogoMoradiasV1.pecas("quitinete", so_cama)
	igual(_id_slot(pecas_cama, "cama"), "cama/04_premium", "cama premium")
	verdadeiro(not str(_peca(pecas_cama, "cama")["arquivo"]).contains("objetos_revisao_v12"), "upgrade da cama usa v1")
	igual(str(_peca(pecas_cama, "mesa").get("revisao", "")), "v12", "mesa inicial permanece v12")
	var so_mesa := CatalogoMoradiasV1.layout_inicial()
	so_mesa["mesa"] = 2
	var pecas_mesa := CatalogoMoradiasV1.pecas("quitinete", so_mesa)
	verdadeiro(not str(_peca(pecas_mesa, "mesa")["arquivo"]).contains("objetos_revisao_v12"), "mesa melhorada usa v1")
	verdadeiro(not str(_peca(pecas_mesa, "computador")["arquivo"]).contains("objetos_revisao_v12"), "notebook volta ao v1 com a mesa")
	for moradia in ["apartamento", "casa"]:
		var pecas := CatalogoMoradiasV1.pecas(moradia, CatalogoMoradiasV1.layout_inicial())
		verdadeiro(not str(_peca(pecas, "mesa")["arquivo"]).contains("objetos_revisao_v12"), moradia + " mesa v1")
		var cama := _peca(pecas, "cama")
		if cama.is_empty():
			verdadeiro(true, moradia + " sem cama no layout")
		else:
			verdadeiro(not str(cama["arquivo"]).contains("objetos_revisao_v12"), moradia + " cama v1")


func test_contato_com_piso_e_tampo() -> void:
	var pecas := CatalogoMoradiasV1.pecas("quitinete", CatalogoMoradiasV1.layout_inicial())
	var piso: Array = CatalogoMoradiasV1.estrutura("quitinete").get("piso", [])
	var fundo := int(piso[0][1])
	var frente := int(piso[2][1])
	for slot in ["cama", "mesa", "cadeira"]:
		var peca := _peca(pecas, slot)
		var ficha := CatalogoMoradiasV1.objeto_v12(str(peca["id"]))
		var pos: Vector2 = peca["pos_fonte"]
		var y_frente := 0
		for contato in ficha.get("contatos_piso_locais", []):
			var y := int(pos.y) + int(contato[1])
			y_frente = maxi(y_frente, y)
			verdadeiro(y <= frente, slot + " pé dentro do piso")
		verdadeiro(y_frente >= fundo, slot + " pé da frente no piso")
		verdadeiro(peca.has("sombra"), slot + " sombra")
		var sombra: Array = peca["sombra"]
		verdadeiro(int(sombra[1]) >= fundo - 4, slot + " sombra no piso")
	var mesa := _peca(pecas, "mesa")
	var tampo := CatalogoMoradiasV1.tampo_mesa_fonte(mesa)
	verdadeiro(tampo.size() >= 3, "polígono do tampo")
	for slot in ["computador", "cafe"]:
		var peca := _peca(pecas, slot)
		var ficha := CatalogoMoradiasV1.objeto_v12(str(peca["id"]))
		var pos: Vector2 = peca["pos_fonte"]
		for contato in ficha.get("contato_base_local", []):
			var ponto := Vector2(pos.x + float(contato[0]), pos.y + float(contato[1]))
			verdadeiro(CatalogoMoradiasV1.ponto_no_poligono(ponto, tampo), slot + " base no tampo")


func test_notebook_e_caneca_acompanham_a_mesa() -> void:
	var pecas := CatalogoMoradiasV1.pecas("quitinete", CatalogoMoradiasV1.layout_inicial())
	var mesa := _peca(pecas, "mesa")
	var notebook := _peca(pecas, "computador")
	var caneca := _peca(pecas, "cafe")
	igual(str(notebook.get("pai", "")), "mesa/01_simples", "notebook filho da mesa")
	igual(str(caneca.get("pai", "")), "mesa/01_simples", "caneca filha da mesa")
	var delta_nb: Vector2 = notebook["pe_fonte"] - mesa["pos_fonte"]
	var delta_cf: Vector2 = caneca["pe_fonte"] - mesa["pos_fonte"]
	var slots: Dictionary = CatalogoMoradiasV1.objeto_v12("mesa/01_simples").get("slots_locais", {})
	igual(delta_nb, Vector2(int(slots["notebook"][0]), int(slots["notebook"][1])), "slot do notebook")
	igual(delta_cf, Vector2(int(slots["caneca"][0]), int(slots["caneca"][1])), "slot da caneca")
	var mesa_movida := mesa.duplicate(true)
	mesa_movida["pos_fonte"] = mesa["pos_fonte"] + Vector2(12, 6)
	var tampo := CatalogoMoradiasV1.tampo_mesa_fonte(mesa_movida)
	var nb_pos: Vector2 = notebook["pos_fonte"] + Vector2(12, 6)
	var ficha := CatalogoMoradiasV1.objeto_v12("computador/01_notebook")
	for contato in ficha.get("contato_base_local", []):
		var ponto := Vector2(nb_pos.x + float(contato[0]), nb_pos.y + float(contato[1]))
		verdadeiro(CatalogoMoradiasV1.ponto_no_poligono(ponto, tampo), "notebook segue a mesa")


func test_posicionamento_independente_e_aproximacao() -> void:
	var base := CatalogoMoradiasV1.pecas("quitinete", CatalogoMoradiasV1.layout_inicial())
	var so_cama := CatalogoMoradiasV1.layout_inicial()
	so_cama["cama"] = 3
	var outras := CatalogoMoradiasV1.pecas("quitinete", so_cama)
	igual(_peca(base, "mesa")["pe_fonte"], _peca(outras, "mesa")["pe_fonte"], "mesa independente da cama")
	igual(_peca(base, "cadeira")["pe_fonte"], _peca(outras, "cadeira")["pe_fonte"], "cadeira independente da cama")
	igual(_peca(base, "computador")["pe_fonte"], _peca(outras, "computador")["pe_fonte"], "notebook independente da cama")
	var cama := CatalogoMoradiasV1.ponto_aproximacao("quitinete", "dormir")
	var mesa := CatalogoMoradiasV1.ponto_aproximacao("quitinete", "aproximar_estacao")
	verdadeiro(cama != Vector2.ZERO and mesa != Vector2.ZERO, "pontos de aproximação")
	var piso := CatalogoMoradiasV1.piso_retangulo("quitinete")
	var obst := CatalogoMoradiasV1.obstaculos_palco("quitinete", CatalogoMoradiasV1.layout_inicial(), true)
	var nav := NavegacaoPisoMoradia.new(piso, obst, Vector2(17, 5))
	var origem := CatalogoMoradiasV1.pe_personagem("quitinete")
	if not nav.livre(origem):
		origem = nav.ponto_livre_proximo(origem)
	var dest_cama := cama if nav.livre(cama) else nav.ponto_livre_proximo(cama)
	var dest_mesa := mesa if nav.livre(mesa) else nav.ponto_livre_proximo(mesa)
	verdadeiro(nav.livre(dest_cama), "aproximação da cama livre")
	verdadeiro(nav.livre(dest_mesa), "aproximação da mesa livre")
	verdadeiro(nav.rota(origem, dest_cama).size() > 0, "rota até a cama")
	verdadeiro(nav.rota(origem, dest_mesa).size() > 0, "rota até a mesa")
	var porta := CatalogoMoradiasV1.ponto_porta("quitinete")
	var aberta := NavegacaoPisoMoradia.new(piso, CatalogoMoradiasV1.obstaculos_palco("quitinete", CatalogoMoradiasV1.layout_inicial(), false), Vector2(17, 5))
	var dentro := CatalogoMoradiasV1.ponto_dentro("quitinete")
	if not aberta.livre(dentro):
		dentro = aberta.ponto_livre_proximo(dentro)
	var origem_porta := porta if aberta.livre(porta) else aberta.ponto_livre_proximo(porta)
	var rota_porta := aberta.rota(origem_porta, dentro)
	verdadeiro(rota_porta.size() > 0, "rota da porta")
	var motor := MotorRotaPetV2.new()
	verdadeiro(motor.iniciar(1, rota_porta, CatalogoCaminhada.velocidade("esquerda")), "motor da chegada")
	var pe := origem_porta
	var passos := 0
	var trecho_ok := true
	while motor.em_rota() and passos < 240:
		var novo := motor.avancar(pe, 1.0 / 30.0, false)
		if not aberta.trecho_livre(pe, novo):
			trecho_ok = false
			break
		pe = novo
		passos += 1
	verdadeiro(trecho_ok, "trecho da porta livre a 30 fps")
	verdadeiro(pe.distance_to(dentro) < 1.0, "chegada a 30 fps alcança o interior")
	var nav_pet := NavegacaoPisoMoradia.new(piso, CatalogoMoradiasV1.obstaculos_palco("quitinete", CatalogoMoradiasV1.layout_inicial(), false), Vector2(12, 4))
	var origem_pet := CatalogoMoradiasV1.ponto_porta("quitinete") + Vector2(-8, 4)
	if not nav_pet.livre(origem_pet):
		origem_pet = nav_pet.ponto_livre_proximo(origem_pet)
	var dest_pet := CatalogoMoradiasV1.pe_pet("quitinete")
	if not nav_pet.livre(dest_pet):
		dest_pet = nav_pet.ponto_livre_proximo(dest_pet)
	var dyn_dev: Array[Rect2] = [Rect2(dentro - Vector2(18, 6), Vector2(36, 12))]
	verdadeiro(nav_pet.livre(origem_pet), "pet livre no vão")
	verdadeiro(nav_pet.rota(origem_pet, dest_pet, dyn_dev).size() > 0, "pet entra com o personagem no interior")


func test_chegada_porta_permanece_caminhavel_e_pet_entra() -> void:
	var piso := CatalogoMoradiasV1.piso_retangulo("quitinete")
	var aberta := NavegacaoPisoMoradia.new(piso, CatalogoMoradiasV1.obstaculos_palco("quitinete", CatalogoMoradiasV1.layout_inicial(), false), Vector2(17, 5))
	var porta := CatalogoMoradiasV1.ponto_porta("quitinete")
	var dentro := CatalogoMoradiasV1.ponto_dentro("quitinete")
	var origem := porta if aberta.livre(porta) else aberta.ponto_livre_proximo(porta)
	if not aberta.livre(dentro):
		dentro = aberta.ponto_livre_proximo(dentro)
	var rota := aberta.rota(origem, dentro)
	verdadeiro(rota.size() > 0, "rota da porta depois da amostragem densa")
	var motor := MotorRotaPetV2.new()
	verdadeiro(motor.iniciar(3, rota, CatalogoCaminhada.velocidade("esquerda")), "motor da chegada")
	var pe := origem
	var trecho_ok := true
	var passos := 0
	while motor.em_rota() and passos < 360:
		var novo := motor.avancar(pe, 1.0 / 30.0, false)
		if not aberta.trecho_livre(pe, novo):
			trecho_ok = false
			break
		pe = novo
		passos += 1
	verdadeiro(trecho_ok, "caminhada da porta sem raspão nas caixas")
	verdadeiro(pe.distance_to(dentro) < 1.0, "personagem alcança o interior")
	var nav_pet := NavegacaoPisoMoradia.new(piso, CatalogoMoradiasV1.obstaculos_palco("quitinete", CatalogoMoradiasV1.layout_inicial(), false), Vector2(12, 4))
	var origem_pet := porta + Vector2(-8, 4)
	if not nav_pet.livre(origem_pet):
		origem_pet = nav_pet.ponto_livre_proximo(origem_pet)
	var dest_pet := CatalogoMoradiasV1.pe_pet("quitinete")
	if not nav_pet.livre(dest_pet):
		dest_pet = nav_pet.ponto_livre_proximo(dest_pet)
	var dyn_dev: Array[Rect2] = [Rect2(dentro - Vector2(18, 6), Vector2(36, 12))]
	verdadeiro(nav_pet.rota(origem_pet, dest_pet, dyn_dev).size() > 0, "pet alcança o descanso com o personagem dentro")


func test_navegacao_nao_atravessa_cama_mesa_e_cadeira() -> void:
	var piso := CatalogoMoradiasV1.piso_retangulo("quitinete")
	var layout := CatalogoMoradiasV1.layout_inicial()
	var obst := CatalogoMoradiasV1.obstaculos_palco("quitinete", layout, true)
	var nav := NavegacaoPisoMoradia.new(piso, obst, Vector2(17, 5))
	var pecas := CatalogoMoradiasV1.pecas("quitinete", layout)
	for slot in ["cama", "mesa", "cadeira"]:
		var peca := _peca(pecas, slot)
		var pegada := CatalogoMoradiasV1.retangulo_fonte_para_palco(peca["pegada"])
		var centro := pegada.get_center()
		if piso.has_point(centro):
			verdadeiro(not nav.livre(centro), slot + " bloqueia o centro da pegada")
	var origem := CatalogoMoradiasV1.pe_personagem("quitinete")
	if not nav.livre(origem):
		origem = nav.ponto_livre_proximo(origem)
	var livre := nav.ponto_livre_proximo(Vector2(piso.position.x + 200.0, piso.end.y - 10.0))
	verdadeiro(nav.rota(origem, livre).size() > 0, "corredor da frente permanece")


func test_porta_hud_save_e_periodos_intactos() -> void:
	igual(CatalogoMoradiasV1.arquivo_estrutura("quitinete"), CatalogoPortaV3B.ESTRUTURA, "estrutura v3b")
	igual(CatalogoPortaV3B.QUADROS, 7, "sete quadros da porta")
	var obst := CatalogoMoradiasV1.obstaculos_palco("quitinete", CatalogoMoradiasV1.layout_inicial(), true)
	var tem_hud := false
	for r in obst:
		if is_equal_approx(r.position.x, 436.0) and is_equal_approx(r.position.y, 350.0):
			tem_hud = true
	verdadeiro(tem_hud, "faixa do HUD permanece")
	igual(GameState.SCHEMA_VERSION, 16, "schema 16 (estudos do DevLab, ADR 0019)")
	var s := GameState.new()
	verdadeiro(not s.to_dict().has("mobilia"), "save sem mobília")
	igual(CatalogoMoradiasV1.periodo_de(7 * 60), "manha", "manhã")
	igual(CatalogoMoradiasV1.periodo_de(12 * 60), "dia", "dia")
	igual(CatalogoMoradiasV1.periodo_de(17 * 60), "tarde", "tarde")
	igual(CatalogoMoradiasV1.periodo_de(21 * 60), "noite", "noite")
	verdadeiro(CatalogoMoradiasV1.cor_periodo("noite") != CatalogoMoradiasV1.cor_periodo("dia"), "noite muda o tom")
	var pecas := CatalogoMoradiasV1.pecas("quitinete", CatalogoMoradiasV1.layout_inicial())
	var agua := _peca(pecas, "agua")
	var comida := _peca(pecas, "comida")
	igual(agua["pe_fonte"].y, comida["pe_fonte"].y, "potes no mesmo plano")
	verdadeiro(comida["pe_fonte"].x - agua["pe_fonte"].x >= 65.0, "potes separados")
	var caixas := _peca(pecas, "caixas")
	verdadeiro(not caixas.is_empty(), "caixas preservadas")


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
