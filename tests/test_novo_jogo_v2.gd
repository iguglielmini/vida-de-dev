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
		"origem": "bootcamp",
		"regiao_grupo": "brasil",
		"regiao_lugar": "Paraíba",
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


func test_mensagens_e_origem_regiao() -> void:
	var escolhas := {
		"personagem": {"nome": ""},
		"pet": {"tipo": "gato", "raca": "laranja", "nome": ""},
		"origem": "",
		"regiao_grupo": "",
		"regiao_lugar": "",
	}
	var erros := ValidacaoNovoJogo.erros(escolhas)
	igual(erros.size(), 4, "quatro erros")
	igual(erros[0]["titulo"], ValidacaoNovoJogo.TITULO_NOME_DEV, "título do dev")
	igual(erros[0]["mensagem"], ValidacaoNovoJogo.MSG_NOME_DEV, "mensagem do dev")
	igual(erros[1]["titulo"], ValidacaoNovoJogo.TITULO_NOME_PET, "título do pet")
	igual(erros[1]["mensagem"], ValidacaoNovoJogo.MSG_NOME_PET, "mensagem do pet")
	igual(erros[2]["titulo"], ValidacaoNovoJogo.TITULO_ORIGEM, "título da origem")
	igual(erros[2]["mensagem"], ValidacaoNovoJogo.MSG_ORIGEM, "mensagem da origem")
	igual(erros[3]["titulo"], ValidacaoNovoJogo.TITULO_REGIAO, "título da região")
	igual(erros[3]["mensagem"], ValidacaoNovoJogo.MSG_REGIAO, "mensagem da região")
	verdadeiro(not ValidacaoNovoJogo.pode_avancar(escolhas, 2), "origem vazia bloqueia")
	escolhas["origem"] = "autodidata"
	verdadeiro(not ValidacaoNovoJogo.pode_avancar(escolhas, 2), "origem ok ainda bloqueia pet")
	escolhas["personagem"]["nome"] = "Lia"
	escolhas["pet"]["nome"] = "Bug"
	verdadeiro(not ValidacaoNovoJogo.pode_avancar(escolhas, 3), "região vazia bloqueia")
	escolhas["regiao_grupo"] = "brasil"
	escolhas["regiao_lugar"] = "Paraíba"
	verdadeiro(ValidacaoNovoJogo.pode_comecar(escolhas), "fluxo completo")
	escolhas["pet"] = {}
	verdadeiro(ValidacaoNovoJogo.nome_pet_valido(escolhas["pet"]), "sem pet dispensa nome")
	verdadeiro(ValidacaoNovoJogo.pode_comecar(escolhas), "sem pet confirma com origem e região")


func test_icones_do_popup_existem() -> void:
	for caminho in [
		"res://assets/art/ui/popup/erro.png",
		"res://assets/art/ui/popup/alerta.png",
		"res://assets/art/ui/popup/info.png",
		"res://assets/art/ui/popup/sucesso.png",
	]:
		verdadeiro(FileAccess.file_exists(caminho), caminho)


func test_proposta_nao_cria_atributo() -> void:
	var proposta := CatalogoNovoJogoV2.proposta_pet("caramelo")
	igual(proposta["bonus"], "Networking")
	var s := Simulation.nova_partida({"personagem": {"nome": "Lia"}, "pet": {"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"}, "origem": "autodidata"})
	verdadeiro(not s.stacks.has("networking"), "sem stack nova")
	igual(s.stacks["front"], 1, "bônus de pet não altera stack")


func test_pose_contato_so_geometria_exata() -> void:
	CatalogoNovoJogoV2.limpar_diagnostico()
	var piloto := _piloto()
	igual(CatalogoNovoJogoV2.geometria_contato(piloto), "m_musculoso_alto_moletom")
	var base := Catalogo.personagem_padrao()
	base["cabelo"] = "curto"
	base["peca"] = "camiseta"
	base["cores_personalizadas"] = []
	igual(CatalogoNovoJogoV2.geometria_contato(base), "", "médio camiseta fora do piloto")
	piloto["corpo"] = "gordo"
	igual(CatalogoNovoJogoV2.geometria_contato(piloto), "", "gordo sem pose")
	piloto = _piloto()
	piloto["cabelo"] = "longo"
	igual(CatalogoNovoJogoV2.geometria_contato(piloto), "", "longo sem pose")
	piloto = _piloto()
	piloto["cores_personalizadas"] = ["cor_roupa"]
	igual(CatalogoNovoJogoV2.geometria_contato(piloto), "", "recoloração sem máscara aprovada")
	verdadeiro(CatalogoNovoJogoV2.indisponibilidades.size() > 0, "registra indisponibilidade")


func test_id_peixe_e_arte_peixinho() -> void:
	igual(CatalogoPets.chave_arte("peixe"), "peixinho")
	igual(CatalogoNovoJogoV2.clipe_contato({"tipo": "peixe", "raca": "peixe"}), "aquario")
	igual(CatalogoNovoJogoV2.chave_regiao("brasil", "Paraíba"), "paraiba")
	igual(CatalogoNovoJogoV2.chave_regiao("eua", "Texas"), "eua_generico")


func test_golden_nao_usa_pose_do_pug() -> void:
	CatalogoNovoJogoV2.limpar_diagnostico()
	igual(CatalogoNovoJogoV2.clipe_contato({"tipo": "cachorro", "raca": "golden"}), "")
	igual(CatalogoNovoJogoV2.clipe_contato({"tipo": "cachorro", "raca": "pug"}), "pug")
	igual(CatalogoNovoJogoV2.clipe_contato({"tipo": "gato", "raca": "laranja"}), "gato")
	verdadeiro(CatalogoNovoJogoV2.indisponibilidades.size() > 0, "golden registra incompatibilidade")


func test_ancoras_calibradas_e_espelho_do_gato() -> void:
	var pug := CatalogoNovoJogoV2.cabeca_pet("pug", 1, false)
	igual(pug, Vector2(50, 52))
	var laranja := CatalogoNovoJogoV2.cabeca_pet("laranja", 0, true)
	igual(laranja, Vector2(60, 46), "127-67")
	var dy := CatalogoPaper.deslocamento_cabeca("alto")
	igual(dy, -14)
	var desloca := ContatoPalcoV21B.head_shift(Vector2(80, 126), Vector2(64, 77), dy)
	igual(desloca, Vector2(16, 63))


func test_contato_pug_no_chao_com_tolerancia() -> void:
	var contato := ContatoPalcoV21B.contact(Vector2(92, 270), Vector2(140, 192), Vector2(50, 52), false)
	verdadeiro(bool(contato["within_tolerance"]), "pug dentro de 3 px")
	igual(contato["pet_origin"].y, 270.0 - 104.0)
	var pes := ContatoPalcoV21B.origin_dev(Vector2(92, 270))
	igual(pes, Vector2(28, 26))


func _piloto() -> Dictionary:
	var p := Catalogo.personagem_padrao()
	p["sexo"] = "m"
	p["corpo"] = "musculoso"
	p["altura"] = "alto"
	p["peca"] = "moletom"
	p["cabelo"] = "curto"
	p["barba"] = true
	p["barba_estilo"] = "longa"
	p["oculos"] = false
	p["cores_personalizadas"] = []
	return p
