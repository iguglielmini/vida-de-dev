extends "res://tests/caso_de_teste.gd"


func test_banco_carrega() -> void:
	verdadeiro(BancoPerguntas.todas().size() >= 60, "pelo menos 60 perguntas")


func test_perguntas_bem_formadas() -> void:
	var ids := {}
	for p in BancoPerguntas.todas():
		verdadeiro(not ids.has(p["id"]), "id repetido " + str(p["id"]))
		ids[p["id"]] = true
		igual(p["opcoes"].size(), 4, p["id"])
		verdadeiro(BancoPerguntas.STACKS.has(p["stack"]), p["id"])
		verdadeiro(BancoPerguntas.NIVEIS.has(p["nivel"]), p["id"])
		verdadeiro(["conceito", "fluxo"].has(p["tipo"]), p["id"])
		verdadeiro(str(p["explicacao"]).length() > 0, p["id"])


func test_todas_as_vagas_tem_perguntas_suficientes() -> void:
	var r := RandomNumberGenerator.new()
	for v in Catalogo.VAGAS:
		var n: int = ProcessoSeletivo.PERGUNTAS[v["nivel"]]
		igual(BancoPerguntas.sortear(BancoPerguntas.todas(), v["stack"], v["nivel"], n, r).size(), n, v["id"])
	for stack in ["front", "back", "mobile", "devops", "dados"]:
		for nivel in BancoPerguntas.NIVEIS:
			var n: int = ProcessoSeletivo.PERGUNTAS[nivel]
			igual(BancoPerguntas.sortear(BancoPerguntas.todas(), stack, nivel, n, r).size(), n, "%s %s" % [stack, nivel])
