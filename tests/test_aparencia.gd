extends "res://tests/caso_de_teste.gd"


func test_padrao_tem_o_contrato_novo_e_o_visual_antigo() -> void:
	var a := Aparencia.padrao()
	igual(a["corpo"], "medio")
	igual(a["cabelo"], "baguncado")
	igual(a["peca"], "moletom")
	igual(a["olhos"], "castanho")
	igual(a["barba_estilo"], "nenhuma")
	igual(a["expressao"], "neutro")


func test_normalizar_aceita_save_antigo_e_apelidos() -> void:
	var a := Aparencia.normalizar({"nome": "Ana", "sexo": "f", "cabelo": "desarrumado", "barba": true})
	igual(a["nome"], "Ana")
	igual(a["cabelo"], "baguncado")
	igual(a["olhos"], "castanho")
	igual(a["barba_estilo"], "barba")
	igual(a["corpo"], "medio")
	var atual := Aparencia.normalizar({"cabelo": "longo", "peca": "camisa", "corpo": "musculoso"})
	igual(atual["cabelo"], "longo")
	igual(atual["peca"], "camisa")
	igual(atual["corpo"], "musculoso")


func test_valor_invalido_cai_no_padrao_sem_apagar_o_nome() -> void:
	var a := Aparencia.normalizar({"nome": "Lia", "corpo": "atletico", "olhos": "rosa", "expressao": "raiva"})
	igual(a["nome"], "Lia")
	igual(a["corpo"], "medio")
	igual(a["olhos"], "castanho")
	igual(a["expressao"], "neutro")


func test_npc_e_estavel_e_o_cargo_nao_escolhe_o_sexo() -> void:
	igual(Aparencia.gerar_npc(42, "qa"), Aparencia.gerar_npc(42, "qa"))
	var feminino := false
	var masculino := false
	for n in 12:
		var pessoa := Aparencia.gerar_npc(n + 1, "ceo")
		igual(pessoa["papel"], "ceo")
		verdadeiro(pessoa["expressao"] in ["motivado", "falsa_felicidade"])
		if pessoa["sexo"] == "f":
			feminino = true
		if pessoa["sexo"] == "m":
			masculino = true
	verdadeiro(feminino and masculino, "CEO pode ser homem ou mulher")
	for n in 24:
		var cabelo := str(Aparencia.gerar_npc(n + 3, "pleno")["cabelo"])
		verdadeiro(cabelo in ["raspado", "curto", "longo", "cacheado"], "NPC usa cabelo do paper doll")


func test_save_v12_ganha_olhos_sem_perder_saldo() -> void:
	var s := GameState.from_dict({
		"schema_version": 12, "dia": 3, "saldo": 222,
		"personagem": {"nome": "Ana", "sexo": "f", "cabelo": "desarrumado"},
	})
	igual(s.saldo, 222)
	igual(s.personagem["nome"], "Ana")
	igual(s.personagem["cabelo"], "baguncado")
	igual(s.personagem["olhos"], "castanho")
	igual(s.to_dict()["schema_version"], GameState.SCHEMA_VERSION)
