extends "res://tests/caso_de_teste.gd"
## Mapa de ações, transições, espelho, pote e fallback da animação de pets.


func test_mapa_de_acoes_por_especie() -> void:
	igual(CatalogoPets.acoes_de("cachorro"), ["parado", "andar", "latir", "comer", "beber", "carinho", "dormir"])
	igual(CatalogoPets.acoes_de("gato"), ["parado", "andar", "miar", "comer", "beber", "carinho", "dormir"])
	igual(CatalogoPets.acoes_de("peixe"), ["parado", "nadar", "comer", "observar"])
	verdadeiro(not CatalogoPets.acao_permitida("peixe", "andar"))
	verdadeiro(not CatalogoPets.acao_permitida("peixe", "beber"))
	verdadeiro(not CatalogoPets.acao_permitida("peixe", "carinho"))
	verdadeiro(not CatalogoPets.acao_permitida("gato", "latir"))
	verdadeiro(not CatalogoPets.acao_permitida("cachorro", "miar"))
	igual(CatalogoPets.chave_arte("peixe"), "peixinho")
	igual(CatalogoPets.orientacao("caramelo"), "esquerda")
	igual(CatalogoPets.orientacao("laranja"), "direita")
	igual(CatalogoPets.orientacao("peixe"), "bidirecional")
	for raca in CatalogoPets.ids_reais():
		verdadeiro(CatalogoPets.animacao_pronta(raca), "anim " + raca)
		verdadeiro(CatalogoPets.sprite_frames(raca) != null, "frames " + raca)
		igual(CatalogoPets.sprite_frames(raca), CatalogoPets.sprite_frames(raca), "cache " + raca)


func test_pote_nao_duplica() -> void:
	igual(CatalogoPets.acao_na_cena("cachorro", "comer", false), "comer")
	igual(CatalogoPets.acao_na_cena("cachorro", "comer", true), "comer_sem_pote")
	igual(CatalogoPets.acao_na_cena("gato", "beber", true), "beber_sem_pote")
	verdadeiro(CatalogoPets.usa_pote_incorporado("cachorro", "comer", false))
	verdadeiro(not CatalogoPets.usa_pote_incorporado("cachorro", "comer", true))
	verdadeiro(not CatalogoPets.usa_pote_incorporado("peixe", "comer", false))
	igual(CatalogoPets.acao_na_cena("peixe", "comer", true), "comer")


func test_compositor_loop_oneshot_e_especie() -> void:
	var pet := CompositorPet.new()
	pet.definir("caramelo", "cachorro")
	verdadeiro(pet.tocar("andar"), "cão anda")
	igual(pet.acao_atual(), "andar")
	verdadeiro(pet._sprite.sprite_frames.get_animation_loop("andar"), "andar em loop")
	verdadeiro(pet.tocar("latir"), "cão late")
	verdadeiro(not pet._sprite.sprite_frames.get_animation_loop("latir"), "latir one-shot")
	verdadeiro(not pet.tocar("miar"), "cão não mia")
	pet.definir("laranja", "gato")
	verdadeiro(pet.tocar("miar"), "gato mia")
	verdadeiro(not pet.tocar("latir"), "gato não late")
	pet.definir("peixe", "peixe")
	igual(pet.acao_atual(), "nadar", "peixe descansa nadando")
	verdadeiro(pet.tocar("observar"), "observa")
	verdadeiro(not pet.tocar("andar"), "peixe não anda")
	verdadeiro(not pet.tocar("carinho"), "peixe sem carinho físico")
	pet.free()


func test_espelho_respeita_desenho() -> void:
	var cao := CompositorPet.new()
	cao.definir("golden", "cachorro")
	cao.definir_olhando_direita(true)
	verdadeiro(cao._sprite.flip_h, "cão desenhado à esquerda espelha para a direita")
	igual(cao._sprite.position, Vector2.ZERO, "espelho não desloca o cão")
	cao.definir_olhando_direita(false)
	verdadeiro(not cao._sprite.flip_h, "cão à esquerda sem espelho")
	igual(cao._sprite.position, Vector2.ZERO, "cão à esquerda no mesmo ponto")
	var gato := CompositorPet.new()
	gato.definir("persa", "gato")
	gato.definir_olhando_direita(true)
	verdadeiro(not gato._sprite.flip_h, "gato já olha à direita")
	gato.definir_olhando_direita(false)
	verdadeiro(gato._sprite.flip_h, "gato espelha para a esquerda")
	var peixe := CompositorPet.new()
	peixe.definir("peixe", "peixe")
	peixe.definir_olhando_direita(false)
	verdadeiro(not peixe._sprite.flip_h, "peixe não espelha")
	cao.free()
	gato.free()
	peixe.free()


func test_comer_escolhe_um_pote() -> void:
	var pet := CompositorPet.new()
	pet.usa_pote_na_cena = false
	pet.definir("pug", "cachorro")
	verdadeiro(pet.tocar("comer"))
	igual(pet.animacao_atual(), "comer")
	verdadeiro(pet.tem_pote_incorporado(), "pote no sprite")
	pet.usa_pote_na_cena = true
	verdadeiro(pet.tocar("comer"))
	igual(pet.animacao_atual(), "comer_sem_pote")
	verdadeiro(not pet.tem_pote_incorporado(), "sem segundo pote")
	pet.free()


func test_fallback_estatico_sem_animacao() -> void:
	CatalogoPets.limpar_cache()
	CatalogoPets.simular_ausencia_anim = true
	var pet := CompositorPet.new()
	pet.definir("salsicha", "cachorro")
	verdadeiro(pet.usa_fallback(), "cai no estático")
	verdadeiro(pet.tocar("andar"), "ação aceita no fallback")
	igual(pet.acao_atual(), "andar")
	pet.free()
	CatalogoPets.simular_ausencia_anim = false
	CatalogoPets.limpar_cache()
	verdadeiro(CatalogoPets.animacao_pronta("salsicha"), "volta à animação")


func test_save_antigo_continua_peixe() -> void:
	var s := GameState.from_dict({"schema_version": 13, "pet": {"tipo": "peixe", "raca": "peixe", "nome": "Nemo"}})
	igual(s.pet["raca"], "peixe")
	igual(GameState.SCHEMA_VERSION, 16)
	igual(CatalogoPets.caminho_sprite_frames("peixe"), "res://assets/art/pets/v2_anim/peixinho/animacoes.tres")
	var vazio := GameState.from_dict({"schema_version": 13, "pet": {}})
	verdadeiro(vazio.pet.is_empty())
	igual(CatalogoPets.sprite_frames(""), null)


func test_reducao_escolhe_pose_fixa() -> void:
	var pet := CompositorPet.new()
	pet.definir("frajola", "gato")
	pet._reduzir = true
	verdadeiro(pet.tocar("miar"))
	igual(pet.quadro_atual(), 1, "boca aberta")
	verdadeiro(not pet.esta_tocando(), "não avança")
	pet.free()


func test_oneshot_volta_ao_descanso() -> void:
	var cao := CompositorPet.new()
	cao.definir("caramelo", "cachorro")
	verdadeiro(cao.tocar("latir"))
	cao._ao_terminar()
	igual(cao.acao_atual(), "parado", "latido volta a parado")
	cao.free()
	var peixe := CompositorPet.new()
	peixe.definir("peixe", "peixe")
	verdadeiro(peixe.tocar("observar"))
	peixe._ao_terminar()
	igual(peixe.acao_atual(), "nadar", "observar volta ao nado")
	peixe.free()


func test_pausa_congela_quadro() -> void:
	var pet := CompositorPet.new()
	pet.definir("golden", "cachorro")
	verdadeiro(pet.tocar("andar"))
	pet._notification(Node.NOTIFICATION_PAUSED)
	verdadeiro(not pet.esta_tocando(), "pausa para o avanço")
	pet._notification(Node.NOTIFICATION_UNPAUSED)
	verdadeiro(pet.esta_tocando(), "retoma depois da pausa")
	pet.free()


func test_encerrar_para_processamento() -> void:
	var pet := CompositorPet.new()
	pet.definir("pug", "cachorro")
	verdadeiro(pet.tocar("andar"))
	pet.encerrar()
	verdadeiro(not pet.is_processing(), "sai sem relógio")
	verdadeiro(not pet.esta_tocando(), "sprite parado")
	pet.free()


func test_sem_pet_nao_tem_quadros() -> void:
	igual(CatalogoPets.sprite_frames(""), null)
	igual(CatalogoPets.caminho_sprite_frames(""), "")
	verdadeiro(not CatalogoPets.animacao_pronta(""))
	igual(CatalogoPets.acoes_de("nenhum"), [])
