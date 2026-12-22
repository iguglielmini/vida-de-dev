extends "res://tests/caso_de_teste.gd"
## Linkadão V1: catálogo, resolução de oportunidades, filtros e conversa com o recrutamento.


func _partida(grupo := "brasil", lugar := "Paraíba", semente := 7) -> GameState:
	return Simulation.nova_partida({"origem": "bootcamp", "semente": semente, "regiao_grupo": grupo, "regiao_lugar": lugar})


func _vaga(id: String, mudancas := {}) -> Dictionary:
	var v := {"id": id, "empresa": "NuBug", "empresa_id": "nubug", "tipo": "banco", "cor": "3f6fc4",
		"cargo": "Back-end Java Júnior", "contrato": "CLT remoto", "local": "Remoto", "nivel": "junior", "stack": "back",
		"salario": 0.5, "salario_oculto": false, "escala": "Seg a sex", "requisito": "Saber Java.",
		"descricao": ["Uma frase."], "beneficio": "Benefícios: café.", "selos": [], "candidatos": 3,
		"postada_dia": 1, "expira_dia": 10, "resposta": [180, 180], "ghosting": 0.0, "dias_de_trabalho": [1, 2, 3, 4, 5], "pagamento": "clt"}
	v.merge(mudancas, true)
	return v


func test_catalogo_tem_60_empresas_unicas_e_sem_efeito() -> void:
	var empresas := CatalogoLinkadao.empresas()
	igual(empresas.size(), 60)
	var ids := {}
	var nomes := {}
	for e in empresas:
		ids[e["id_proposto"]] = true
		nomes[e["nome_ficticio"]] = true
		igual(e["efeitos_habilitados"], false, e["id_proposto"])
		igual(e["vantagens"].size(), 2)
		igual(e["onus"].size(), 2)
		verdadeiro(not str(e["frase_recrutamento"]).is_empty())
		verdadeiro(not e.has("referencia_criativa"), "marca real fora do runtime")
	igual(ids.size(), 60)
	igual(nomes.size(), 60)


func test_marcas_reais_nao_entram_nos_dados_do_jogo() -> void:
	var tsv := FileAccess.get_file_as_string("res://referencia/linkadao/inspiracao_empresas.tsv")
	verdadeiro(not tsv.is_empty(), "mapa de inspiração existe só como referência interna")
	var runtime := ""
	for arquivo in ["empresas_v1.json", "integracao_v1.json", "identidade_v1.json", "textos_v1.json"]:
		runtime += FileAccess.get_file_as_string("res://data/linkadao/" + arquivo)
	var linhas := tsv.split("\n", false)
	for i in range(1, linhas.size()):
		var marca := linhas[i].split("|")[2]
		verdadeiro(not runtime.contains("\"%s\"" % marca), "marca real %s fora dos dados" % marca)


func test_so_regioes_do_jogo_entram_no_feed() -> void:
	igual(CatalogoLinkadao.para_grupo("brasil").size(), 10)
	igual(CatalogoLinkadao.para_grupo("latam").size(), 6)
	igual(CatalogoLinkadao.para_grupo("eua").size(), 12)
	igual(CatalogoLinkadao.para_grupo("europa").size(), 9)
	igual(CatalogoLinkadao.para_grupo("asia").size(), 0, "expansão futura não entra")
	var futuras := 0
	for e in CatalogoLinkadao.empresas():
		if CatalogoLinkadao.grupo_da_empresa(e).is_empty():
			futuras += 1
	igual(futuras, 23)


func test_ligacao_com_regras_existentes() -> void:
	for e in CatalogoLinkadao.empresas():
		verdadeiro(GeradorVagas.TIPOS.has(CatalogoLinkadao.tipo_da_empresa(e)), e["setor"])
		var stacks := CatalogoLinkadao.stacks_da_empresa(e)
		verdadeiro(not stacks.is_empty())
		for stack in stacks:
			verdadeiro(GeradorVagas.TITULOS.has(stack), "%s %s" % [e["id_proposto"], stack])
		verdadeiro(CatalogoLinkadao.logo(e["id_proposto"]) != null, "logo de " + e["id_proposto"])
		verdadeiro(not str(CatalogoLinkadao.identidade(e["id_proposto"]).get("cor", "")).is_empty())


func test_feed_usa_empresas_da_regiao_do_jogador() -> void:
	for caso in [["brasil", "Paraíba"], ["latam", "Chile"], ["eua", "Texas"], ["europa", "Portugal"]]:
		var s := _partida(caso[0], caso[1])
		for dia in 12:
			Simulation.dormir(s)
		var permitidas := CatalogoLinkadao.para_grupo(caso[0]).map(func(e): return e["id_proposto"])
		for v in s.vagas:
			verdadeiro(permitidas.has(v["empresa_id"]), "%s em %s" % [v["empresa"], caso[0]])
			igual(v["empresa"], CatalogoLinkadao.empresa(v["empresa_id"])["nome_ficticio"])
			verdadeiro(CatalogoLinkadao.stacks_da_empresa(CatalogoLinkadao.empresa(v["empresa_id"])).has(v["stack"]))
			igual(v["tipo"], CatalogoLinkadao.tipo_da_empresa(CatalogoLinkadao.empresa(v["empresa_id"])))


func test_oportunidade_junta_catalogo_e_vaga() -> void:
	var s := _partida()
	var op := Linkadao.oportunidade(s, _vaga("t1"))
	igual(op["empresa_id"], "nubug")
	igual(op["regiao"], "Brasil")
	igual(op["modalidade"], "remoto")
	igual(op["contratacao"], "CLT")
	igual(op["salario"], Catalogo.salario_da_vaga(_vaga("t1"), s.regiao_grupo, s.regiao_lugar), "salário pela regra existente")
	verdadeiro(op["vantagens"].has("Plano de estudos patrocinado"))
	verdadeiro(op["vantagens"].has("café."))
	verdadeiro(op["desvantagens"].has("Incidentes de madrugada"))
	igual(op["desvantagens"][-1], "Na prática: " + Catalogo.lado_negativo_da_vaga(_vaga("t1")))
	igual(op["frase"], "Se seu deploy quebrar, a gente manda um emoji roxo de apoio.")


func test_vaga_antiga_sem_empresa_do_catalogo() -> void:
	var s := GameState.from_dict({"schema_version": 4, "dia": 3})
	verdadeiro(not s.vagas.is_empty())
	for v in s.vagas:
		var op := Linkadao.oportunidade(s, v)
		igual(op["empresa_id"], "", "vaga fixa antiga não tem empresa do catálogo")
		igual(op["regiao"], Catalogo.REGIOES[s.regiao_grupo]["nome"])
		verdadeiro(not op["desvantagens"].is_empty())
	verdadeiro(not Linkadao.filtrar(s, {}).is_empty())
	verdadeiro(not Linkadao.opcoes(s, "stack").is_empty())


func test_salario_oculto_e_faixas() -> void:
	var s := _partida()
	var pleno := int(Catalogo.lugar(s.regiao_grupo, s.regiao_lugar)["salario_pleno"])
	igual(Linkadao.salario(s, _vaga("a", {"salario_oculto": true})), -1)
	igual(Linkadao.faixa_salarial(s, _vaga("a", {"salario_oculto": true})), "oculto")
	igual(Linkadao.faixa_salarial(s, _vaga("b", {"salario": 0.4})), "baixa")
	igual(Linkadao.faixa_salarial(s, _vaga("c", {"salario": 1.0})), "media")
	igual(Linkadao.faixa_salarial(s, _vaga("d", {"salario": 1.6})), "alta")
	verdadeiro(Linkadao.rotulo_faixa(s, "baixa").contains(Finance.formatar_curto(roundi(pleno * 0.7 / 10000.0) * 10000, s.moeda)))


func test_filtros_e_busca() -> void:
	var s := _partida()
	s.vagas.assign([
		_vaga("v1"),
		_vaga("v2", {"empresa": "ItaUé", "empresa_id": "itaue", "nivel": "senior", "stack": "dados", "contrato": "PJ híbrido", "local": "Híbrido em Paraíba", "salario": 1.6}),
		_vaga("v3", {"empresa": "iFome", "empresa_id": "ifome", "nivel": "pleno", "stack": "mobile", "contrato": "PJ presencial", "local": "Presencial em Paraíba", "salario_oculto": true}),
	])
	igual(Linkadao.filtrar(s, {}).size(), 3)
	igual(Linkadao.filtrar(s, {"nivel": "senior"}).map(func(v): return v["id"]), ["v2"])
	igual(Linkadao.filtrar(s, {"stack": "mobile"}).map(func(v): return v["id"]), ["v3"])
	igual(Linkadao.filtrar(s, {"modalidade": "remoto"}).map(func(v): return v["id"]), ["v1"])
	igual(Linkadao.filtrar(s, {"contratacao": "PJ"}).size(), 2)
	igual(Linkadao.filtrar(s, {"salario": "oculto"}).map(func(v): return v["id"]), ["v3"])
	igual(Linkadao.filtrar(s, {"salario": "alta"}).map(func(v): return v["id"]), ["v2"])
	igual(Linkadao.filtrar(s, {"regiao": "Brasil"}).size(), 3)
	igual(Linkadao.filtrar(s, {"nivel": "senior", "stack": "mobile"}).size(), 0, "filtros sem resultado")
	igual(Linkadao.filtrar(s, {}, "itaue").map(func(v): return v["id"]), ["v2"], "busca sem acento")
	igual(Linkadao.filtrar(s, {}, "DELIVERY").map(func(v): return v["id"]), ["v3"], "busca pelo setor")
	igual(Linkadao.filtrar(s, {}, "nada disso").size(), 0)
	igual(Linkadao.filtros_ativos({"nivel": "senior", "stack": ""}), 1)
	var niveis := Linkadao.opcoes(s, "nivel").map(func(o): return o[0])
	igual(niveis, ["junior", "pleno", "senior"], "só o que existe, na ordem de senioridade")


func test_lista_sem_oportunidades() -> void:
	var s := _partida()
	s.vagas.clear()
	igual(Linkadao.filtrar(s, {}).size(), 0)
	igual(Linkadao.opcoes(s, "regiao").size(), 0)


func test_candidatura_pelo_processo_existente() -> void:
	var s := _partida()
	s.vagas.assign([_vaga("v1")])
	var antes := s.candidaturas.size()
	var r := Linkadao.candidatar(s, "v1")
	verdadeiro(r["ok"])
	igual(r["popup"], "candidatura_enviada")
	igual(s.candidaturas.size(), antes + 1, "uma candidatura no ProcessoSeletivo")
	igual(ProcessoSeletivo.situacao(s, "v1")["etapa"], "enviada")
	var de_novo := Linkadao.candidatar(s, "v1")
	verdadeiro(not de_novo["ok"])
	igual(de_novo["popup"], "candidatura_duplicada")
	igual(s.candidaturas.size(), antes + 1, "não duplica")
	igual(Linkadao.candidatar(s, "nao_existe")["popup"], "vaga_encerrada")
	var c := ProcessoSeletivo.situacao(s, "v1")
	c["etapa"] = "reprovada"
	c["dia_resultado"] = s.dia
	var bloqueada := Linkadao.candidatar(s, "v1")
	igual(bloqueada["popup"], "bloqueada")
	igual(bloqueada["dias"], ProcessoSeletivo.DIAS_PARA_REFAZER)


func test_estado_do_botao() -> void:
	var s := _partida()
	s.vagas.assign([_vaga("v1")])
	igual(Linkadao.estado(s, "v1")["acao"], "candidatar")
	Linkadao.candidatar(s, "v1")
	var e := Linkadao.estado(s, "v1")
	igual(e["acao"], "")
	igual(e["etapa"], "enviada")
	ProcessoSeletivo.situacao(s, "v1")["etapa"] = "teste"
	igual(Linkadao.estado(s, "v1")["acao"], "teste")
	ProcessoSeletivo.situacao(s, "v1")["etapa"] = "proposta"
	igual(Linkadao.estado(s, "v1")["acao"], "proposta")


func test_historico_de_candidaturas() -> void:
	var s := _partida()
	s.vagas.assign([_vaga("v1"), _vaga("v2", {"empresa": "ItaUé", "empresa_id": "itaue"})])
	Linkadao.candidatar(s, "v1")
	Linkadao.candidatar(s, "v2")
	var lista := Linkadao.candidaturas(s)
	igual(lista.size(), 2)
	igual(lista[0]["vaga"], "v2", "mais recente primeiro")
	igual(lista[0]["empresa_id"], "itaue", "empresa achada pelo nome")
	igual(lista[0]["etapa_nome"], "Enviada")
	verdadeiro(not str(lista[0]["salario_texto"]).is_empty(), "salário congelado na candidatura")


func test_salario_a_combinar_so_aparece_na_proposta() -> void:
	var s := _partida()
	s.vagas.assign([_vaga("v1", {"salario_oculto": true}), _vaga("v2", {"empresa": "ItaUé", "empresa_id": "itaue"})])
	Linkadao.candidatar(s, "v1")
	Linkadao.candidatar(s, "v2")
	var oculta := ProcessoSeletivo.situacao(s, "v1")
	var visivel := ProcessoSeletivo.situacao(s, "v2")
	igual(oculta["salario_oculto"], true, "candidatura lembra que o anúncio escondia o salário")
	verdadeiro(int(oculta["condicoes"]["salario"]) > 0, "valor real continua guardado para a proposta")
	igual(Linkadao.salario_candidatura(s, oculta), -1, "não revela durante o processo")
	igual(Linkadao.candidaturas(s)[1]["salario_texto"], "A combinar")
	igual(Linkadao.salario_candidatura(s, visivel), int(visivel["condicoes"]["salario"]), "anúncio com valor segue mostrando")
	for etapa in ["teste", "aprovada", "entrevista", "reprovada"]:
		oculta["etapa"] = etapa
		igual(Linkadao.salario_candidatura(s, oculta), -1, "ainda escondido em " + etapa)
	oculta["etapa"] = "entrevista"
	ProcessoSeletivo.registrar_entrevista(s, oculta["id"], 100, 0)
	igual(oculta["etapa"], "proposta")
	igual(Linkadao.salario_candidatura(s, oculta), int(oculta["proposta"]["salario"]), "revelado na proposta")
	verdadeiro(str(Linkadao.candidaturas(s)[1]["salario_texto"]).begins_with("R$"))
	# Save antigo sem o campo: confere o anúncio; sem anúncio, não revela.
	var antiga := {"vaga": "sumiu", "condicoes": {"salario": 320000}}
	igual(Linkadao.salario_candidatura(s, antiga), -1)
	antiga["vaga"] = "v2"
	igual(Linkadao.salario_candidatura(s, antiga), 320000)


func test_textos_centralizados() -> void:
	for id in ["candidatura_enviada", "candidatura_duplicada", "bloqueada", "sem_resultado", "vaga_encerrada"]:
		var p := CatalogoLinkadao.popup(id)
		verdadeiro(not str(p.get("titulo", "")).is_empty() and not str(p.get("mensagem", "")).is_empty(), id)
		verdadeiro(["erro", "alerta", "informacao", "sucesso"].has(p.get("tipo", "")), id)
	igual(CatalogoLinkadao.texto("nao.existe", "padrão"), "padrão")
	igual(CatalogoLinkadao.textos()["caracteristicas_rpg_propostas"].size(), 12)


func test_vaga_do_feed_continua_no_save() -> void:
	var s := _partida()
	var volta := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	igual(volta.vagas[0]["empresa_id"], s.vagas[0]["empresa_id"])
	igual(Linkadao.oportunidade(volta, volta.vagas[0])["empresa"], Linkadao.oportunidade(s, s.vagas[0])["empresa"])
