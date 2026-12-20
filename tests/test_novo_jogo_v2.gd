extends "res://tests/caso_de_teste.gd"
## Validação de nomes, propostas visuais e fallback de pose do Novo Jogo V2.


func test_nome_dev_vazio_e_espacos() -> void:
	verdadeiro(not ValidacaoNovoJogo.nome_dev_valido(""), "vazio")
	verdadeiro(not ValidacaoNovoJogo.nome_dev_valido("   "), "só espaços")
	verdadeiro(not ValidacaoNovoJogo.nome_dev_valido("Dev"), "placeholder Dev")
	verdadeiro(ValidacaoNovoJogo.nome_dev_valido("Ítalo"), "acento")
	verdadeiro(ValidacaoNovoJogo.nome_dev_valido("  Ana  "), "trim")


func test_nome_pet_obrigatorio_quando_ha_pet() -> void:
	verdadeiro(ValidacaoNovoJogo.nome_pet_valido({}), "sem pet dispensa nome")
	verdadeiro(not ValidacaoNovoJogo.nome_pet_valido({"tipo": "cachorro", "raca": "caramelo", "nome": ""}), "cão sem nome")
	verdadeiro(not ValidacaoNovoJogo.nome_pet_valido({"tipo": "peixe", "raca": "peixe", "nome": "  "}), "peixe sem nome")
	verdadeiro(ValidacaoNovoJogo.nome_pet_valido({"tipo": "gato", "raca": "laranja", "nome": "Bug"}), "gato com nome")


func test_erros_e_bloqueio_de_avanco() -> void:
	var escolhas := {
		"personagem": {"nome": ""},
		"pet": {"tipo": "cachorro", "raca": "caramelo", "nome": ""},
	}
	igual(ValidacaoNovoJogo.erros(escolhas).size(), 2, "dois erros")
	verdadeiro(not ValidacaoNovoJogo.pode_avancar(escolhas, 0), "não avança personagem")
	escolhas["personagem"]["nome"] = "Lia"
	verdadeiro(ValidacaoNovoJogo.pode_avancar(escolhas, 0), "personagem ok")
	verdadeiro(not ValidacaoNovoJogo.pode_avancar(escolhas, 1), "pet ainda sem nome")
	escolhas["pet"]["nome"] = "Deploy"
	verdadeiro(ValidacaoNovoJogo.pode_comecar(escolhas), "confirmação válida")
	escolhas["pet"] = {}
	verdadeiro(ValidacaoNovoJogo.pode_comecar(escolhas), "sem pet confirma")


func test_proposta_nao_cria_atributo() -> void:
	var proposta := CatalogoNovoJogoV2.proposta_pet("caramelo")
	igual(proposta["bonus"], "Networking")
	var s := Simulation.nova_partida({"personagem": {"nome": "Lia"}, "pet": {"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"}, "origem": "autodidata"})
	verdadeiro(not s.stacks.has("networking"), "sem stack nova")
	igual(s.stacks["front"], 1, "bônus de pet não altera stack")


func test_pose_contato_so_geometria_exata() -> void:
	CatalogoNovoJogoV2.limpar_diagnostico()
	var base := Catalogo.personagem_padrao()
	base["cabelo"] = "curto"
	base["peca"] = "camiseta"
	base["cores_personalizadas"] = []
	igual(CatalogoNovoJogoV2.geometria_contato(base), "m_medio_media_camiseta")
	base["corpo"] = "gordo"
	igual(CatalogoNovoJogoV2.geometria_contato(base), "", "gordo sem pose")
	base["corpo"] = "medio"
	base["cabelo"] = "longo"
	igual(CatalogoNovoJogoV2.geometria_contato(base), "", "longo sem pose")
	base["cabelo"] = "curto"
	base["cores_personalizadas"] = ["cor_roupa"]
	igual(CatalogoNovoJogoV2.geometria_contato(base), "", "recoloração sem máscara aprovada")
	verdadeiro(CatalogoNovoJogoV2.indisponibilidades.size() > 0, "registra indisponibilidade")


func test_id_peixe_e_arte_peixinho() -> void:
	igual(CatalogoPets.chave_arte("peixe"), "peixinho")
	igual(CatalogoNovoJogoV2.clipe_contato({"tipo": "peixe", "raca": "peixe"}), "aquario")
	igual(CatalogoNovoJogoV2.chave_regiao("brasil", "Paraíba"), "paraiba")
	igual(CatalogoNovoJogoV2.chave_regiao("eua", "Texas"), "eua_generico")
