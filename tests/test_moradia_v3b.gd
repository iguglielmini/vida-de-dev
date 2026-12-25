extends "res://tests/caso_de_teste.gd"
## Moradia V3B.1 candidata: porta, navegação, presets e save intacto.


func test_presets_v3a_e_v3b_nao_se_misturam() -> void:
	CatalogoCaminhadaV3A.recarregar()
	CatalogoCaminhadaV3B.recarregar()
	igual(CatalogoCaminhada.preset_de(CatalogoCaminhadaV3A.aparencia_piloto("m")), "m_medio_medio_camiseta_curto", "v3a masculino")
	igual(CatalogoCaminhada.preset_de(CatalogoCaminhadaV3A.aparencia_piloto("f")), "f_medio_medio_camiseta_curto", "v3a feminino")
	igual(CatalogoCaminhada.preset_de(CatalogoCaminhadaV3B.aparencia_piloto()), CatalogoCaminhadaV3B.PRESET, "v3b barba e óculos")
	var v3a_oculos := CatalogoCaminhadaV3A.aparencia_piloto("m")
	v3a_oculos["oculos"] = true
	igual(CatalogoCaminhadaV3A.preset_de(v3a_oculos), "", "v3a recusa óculos")
	igual(CatalogoCaminhadaV3B.preset_de(v3a_oculos), "", "v3b exige barba longa")
	var moletom := CatalogoCaminhadaV3A.aparencia_piloto("m")
	moletom["peca"] = "moletom"
	igual(CatalogoCaminhada.preset_de(moletom), "", "moletom sem pose")
	verdadeiro(CatalogoCaminhada.limitacao(moletom) != "", "limitação explícita")
	igual(CatalogoCaminhadaV3B.ausentes().size(), 0, "arquivos v3b")


func test_variante_gordo_alto_usa_caminhada_propria() -> void:
	CatalogoCaminhadaV3B.recarregar()
	var aparencia := CatalogoCaminhadaV3B.aparencia_piloto()
	aparencia["corpo"] = "gordo"
	aparencia["altura"] = "alto"
	var preset := CatalogoCaminhada.preset_de(aparencia)
	igual(preset, "m_gordo_alto_camiseta_curto_barba_longa_oculos_pintada", "gordo alto com barba e óculos anda")
	igual(CatalogoCaminhada.familia(preset), "v3b")
	igual(CatalogoCaminhada.limitacao(aparencia), "", "sem aviso de limitação")
	igual(CatalogoCaminhadaV3B.ausentes(preset).size(), 0, "23 quadros da variante")
	verdadeiro(CatalogoCaminhadaV3B.relativo_direcao("direita", 2, preset).begins_with("caminhada_v3b_gordo_alto/"), "pasta da variante")
	igual(CatalogoCaminhadaV3B.relativo_direcao("direita", 2), "caminhada_v3b/direita/02.png", "preset original intacto")
	var magro := aparencia.duplicate()
	magro["corpo"] = "magro"
	igual(CatalogoCaminhada.preset_de(magro), "", "outras combinações continuam sem pose")
	verdadeiro(CatalogoCaminhada.limitacao(magro).contains("corpo=magro"), "diagnóstico diz o que falta")


func test_porta_tem_sete_quadros_e_folha_afina() -> void:
	igual(CatalogoPortaV3B.QUADROS, 7, "sete quadros")
	verdadeiro(ResourceLoader.exists("res://" + CatalogoPortaV3B.caminho_batente()), "batente")
	for i in CatalogoPortaV3B.QUADROS:
		verdadeiro(ResourceLoader.exists("res://" + CatalogoPortaV3B.caminho_folha(i)), "folha %d" % i)
	verdadeiro(CatalogoPortaV3B.altura_livre() >= 220.0, "altura livre da folha")
	verdadeiro(CatalogoPortaV3B.cabe_personagem(227.0), "altura média cabe")
	verdadeiro(not CatalogoPortaV3B.cabe_personagem(250.0), "altura excessiva não passa")
	var medio := CatalogoCaminhadaV3A.aparencia_piloto("m")
	verdadeiro(CatalogoPortaV3B.passagem_liberada(medio), "médio atravessa")
	var alto := medio.duplicate(true)
	alto["altura"] = "alto"
	verdadeiro(not CatalogoPortaV3B.passagem_liberada(alto), "alto ainda não atravessa")
	igual(CatalogoMoradiasV1.arquivo_estrutura("quitinete"), CatalogoPortaV3B.ESTRUTURA, "estrutura candidata")
	verdadeiro(FileAccess.file_exists("res://" + CatalogoPortaV3B.ESTRUTURA_ROLLBACK), "rollback da estrutura")


func test_navegacao_recusa_destino_na_mobilia() -> void:
	var piso := CatalogoMoradiasV1.piso_retangulo("quitinete")
	var obst := CatalogoMoradiasV1.obstaculos_palco("quitinete", CatalogoMoradiasV1.layout_inicial(), true)
	var nav := NavegacaoPisoMoradia.new(piso, obst, Vector2(17, 5))
	var origem := CatalogoMoradiasV1.pe_personagem("quitinete")
	if not nav.livre(origem):
		origem = nav.ponto_livre_proximo(origem)
	verdadeiro(nav.livre(origem), "origem livre")
	var mesa := CatalogoMoradiasV1.pecas("quitinete", CatalogoMoradiasV1.layout_inicial())
	var peca_mesa := {}
	for peca in mesa:
		if str(peca["slot"]) == "mesa":
			peca_mesa = peca
	var vis := CatalogoMoradiasV1.area_interacao(peca_mesa)
	var no_movel := Vector2(vis.position.x + vis.size.x * 0.5, vis.end.y - 4.0)
	verdadeiro(not nav.livre(no_movel), "mesa bloqueia")
	igual(nav.rota(origem, no_movel).size(), 0, "destino inválido recusado")
	var livre := nav.ponto_livre_proximo(Vector2(piso.position.x + 160.0, piso.position.y + 18.0))
	verdadeiro(nav.livre(livre), "ponto de circulação")
	verdadeiro(nav.rota(origem, livre).size() > 0, "rota até ponto livre")
	var dentro := CatalogoMoradiasV1.ponto_dentro("quitinete")
	var aberta := NavegacaoPisoMoradia.new(piso, CatalogoMoradiasV1.obstaculos_palco("quitinete", CatalogoMoradiasV1.layout_inicial(), false), Vector2(17, 5))
	if not aberta.livre(dentro):
		dentro = aberta.ponto_livre_proximo(dentro)
	verdadeiro(aberta.livre(dentro), "ponto interno livre")
	verdadeiro(dentro.x < CatalogoMoradiasV1.ponto_porta("quitinete").x - 80.0, "ponto interno fora do vão")


func test_porta_fechada_bloqueia_o_vao() -> void:
	var piso := CatalogoMoradiasV1.piso_retangulo("quitinete")
	var fechada := NavegacaoPisoMoradia.new(piso, CatalogoMoradiasV1.obstaculos_palco("quitinete", CatalogoMoradiasV1.layout_inicial(), true), Vector2(17, 5))
	var porta := CatalogoMoradiasV1.ponto_porta("quitinete")
	verdadeiro(not fechada.livre(porta), "vão fechado bloqueia")
	var aberta := NavegacaoPisoMoradia.new(piso, CatalogoMoradiasV1.obstaculos_palco("quitinete", CatalogoMoradiasV1.layout_inicial(), false), Vector2(17, 5))
	var dentro := CatalogoMoradiasV1.ponto_dentro("quitinete")
	if not aberta.livre(dentro):
		dentro = aberta.ponto_livre_proximo(dentro)
	verdadeiro(aberta.livre(dentro), "interior livre com porta aberta")


func test_schema_e_economia_intactos() -> void:
	igual(GameState.SCHEMA_VERSION, 16, "schema 16 (estudos do DevLab, ADR 0019)")
	var s := GameState.new()
	verdadeiro(not s.to_dict().has("chegada"), "chegada fora do save")
	verdadeiro(not s.to_dict().has("porta"), "porta fora do save")
	igual(RotinaCasaV3B.FUTURAS.size() >= 10, true, "arquitetura de atividades futuras")
	verdadeiro(not RotinaCasaV3B.pose_disponivel("cafe"), "café sem pose")
