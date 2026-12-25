extends "res://tests/caso_de_teste.gd"
## Contrato do Celular V4 e da apresentação das candidaturas. Não abre janela.

const PASTA := "res://assets/art/ui/celular_v4/"
const ICONES := [
	"linkadao.png", "empregos.png", "banco.png", "mensagens.png", "agenda.png",
	"saude.png", "expediente.png", "garagem.png", "imoveis.png", "casa.png",
	"mochila.png", "startup.png", "estudos.png", "evolucao.png", "vagas.png",
]
const GLIFOS := [
	"aguardando", "rejeitado", "proxima-etapa", "contratado", "maleta", "prancheta",
	"busca", "filtro", "calendario", "positivo", "negativo", "voltar",
]


func _tamanho(caminho: String) -> Vector2i:
	var tex: Texture2D = load(caminho)
	return Vector2i(tex.get_width(), tex.get_height()) if tex else Vector2i.ZERO


func test_molduras_icones_e_glifos() -> void:
	igual(_tamanho(PASTA + "componentes/painel.png"), Vector2i(584, 354), "painel")
	igual(_tamanho(PASTA + "componentes/carcaca-vertical.png"), Vector2i(190, 354), "telefone")
	for nome in ICONES:
		igual(_tamanho(PASTA + "icones/" + nome), Vector2i(44, 44), nome)
	for nome in GLIFOS:
		igual(_tamanho(PASTA + "glifos/" + nome + ".png"), Vector2i(32, 32), nome)


func test_importacao_sem_mipmap_nem_compressao_destrutiva() -> void:
	for sub in ["componentes/painel.png", "componentes/carcaca-vertical.png", "icones/linkadao.png", "glifos/aguardando.png"]:
		var texto := FileAccess.get_file_as_string(PASTA + sub + ".import")
		verdadeiro(texto.contains("compress/mode=0"), sub + " sem perda")
		verdadeiro(texto.contains("mipmaps/generate=false"), sub + " sem mipmap")


func test_cena_v4_retrato_fixo_e_painel_unico() -> void:
	var cena := FileAccess.get_file_as_string("res://scenes/celular/celular.tscn")
	verdadeiro(cena.contains("CanvasLayer"), "camada acima do mundo")
	verdadeiro(cena.contains("celular_v4/componentes/carcaca-vertical.png"), "carcaça V4")
	verdadeiro(cena.contains("celular_v4/componentes/painel.png"), "painel V4")
	verdadeiro(not cena.contains("carcaca-paisagem"), "sem paisagem no fluxo")
	verdadeiro(cena.contains("offset_left = 624.0") and cena.contains("offset_top = 18.0"), "telefone em x624 y18")
	verdadeiro(cena.contains("offset_left = 20.0") and cena.contains("offset_right = 604.0"), "painel em x20, 584 de largura")
	verdadeiro(cena.contains("[node name=\"Painel\""), "um nó de painel")
	igual(cena.count("[node name=\"Painel\""), 1, "só um painel")


func test_rotas_reais_e_planejados_sem_rota() -> void:
	var inicio := FileAccess.get_file_as_string("res://scenes/celular/app_inicio.gd")
	for par in [["vagas", "Linkadão"], ["empregos", "Contratos"], ["trabalho", "Expediente"], ["transporte", "Garagem"], ["banco", "Banco"], ["mensagens", "Mensagens"], ["agenda", "Agenda"], ["saude", "Saúde"]]:
		verdadeiro(inicio.contains("[\"%s\", \"%s\"" % par), "rota " + par[1])
	# DevLab V1 (ADR 0019): Estudos deixou de ser planejado e abre o DevLab pela casa.
	verdadeiro(inicio.contains("[\"estudos\", \"Estudos\", \"estudos.png\", 1, \"ativo\"]"), "Estudos com rota real (DevLab)")
	verdadeiro(inicio.contains("Game.estudo_bloqueio()") and inicio.contains("celular.pedir_estudos()"), "Estudos respeita o bloqueio e pede o DevLab à casa")
	# Lote Evolução V1: Evolução ganhou app real.
	verdadeiro(inicio.contains("[\"evolucao\", \"Evolução\", \"evolucao.png\", 1, \"ativo\"]"), "Evolução com rota real")
	verdadeiro(not inicio.contains("\"Dormir\""), "home V4 sem Dormir duplicado")
	var celular := FileAccess.get_file_as_string("res://scenes/celular/celular.gd")
	verdadeiro(celular.contains("\"vagas\": preload(\"res://scenes/celular/app_vagas.gd\")"), "vagas é Linkadão")
	verdadeiro(celular.contains("\"empregos\": preload(\"res://scenes/celular/app_empregos.gd\")"), "empregos é Contratos")
	verdadeiro(celular.contains("\"evolucao\": preload(\"res://scenes/celular/app_evolucao.gd\")"), "evolucao é o app Evolução")


func test_rollback_v3_e_pose_de_contato_fora() -> void:
	verdadeiro(FileAccess.file_exists("res://assets/art/ui/celular_v3/carcaca-paisagem.png"), "arte V3 preservada")
	var manifesto: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/personagem/paper/celular_v2/manifesto.json"))
	verdadeiro(not bool(manifesto.get("pose_aprovada", true)), "pose de contato não aprovada")
	var cena := FileAccess.get_file_as_string("res://scenes/celular/celular.gd")
	verdadeiro(not cena.contains("celular_v2/consultar"), "cena não aplica pose")
	verdadeiro(cena.contains("FiguraPersonagem"), "personagem pelo paper doll")


func test_grupos_respeitam_o_estado_real() -> void:
	igual(StatusCandidaturaV4.grupo("enviada"), "aguardando")
	igual(StatusCandidaturaV4.grupo("sem_resposta"), "aguardando", "ghosting não é rejeição")
	igual(StatusCandidaturaV4.grupo("proposta"), "proxima_etapa", "proposta não é contratado")
	igual(StatusCandidaturaV4.grupo("reprovada"), "nao_selecionado")
	igual(StatusCandidaturaV4.grupo("contratada"), "contratado")
	for neutra in ["expirada", "faltou", "proposta_expirada", "proposta_recusada", "encerrada", "inventada"]:
		igual(StatusCandidaturaV4.grupo(neutra), "", neutra + " fica neutra")
	igual(StatusCandidaturaV4.rotulo_etapa("proposta"), "Proposta na mesa", "rótulo objetivo real")
	igual(StatusCandidaturaV4.cor(""), StatusCandidaturaV4.COR_NEUTRA)


func test_frase_estavel_e_sem_rng_da_partida() -> void:
	var c := {"id": "c7", "etapa": "enviada", "dia_envio": 3, "dia_resultado": 0}
	var a := StatusCandidaturaV4.frase(c)
	verdadeiro(a != "", "frase existe")
	for i in 5:
		igual(StatusCandidaturaV4.frase(c.duplicate()), a, "mesma frase ao rerenderizar")
	var ida_volta: Dictionary = JSON.parse_string(JSON.stringify(c))
	igual(StatusCandidaturaV4.frase(ida_volta), a, "mesma frase depois do JSON")
	var teste := {"id": "c7", "etapa": "teste", "dia_envio": 3, "dia_resultado": 4}
	verdadeiro(StatusCandidaturaV4.dados()["contextuais"]["teste_tecnico"].has(StatusCandidaturaV4.frase(teste)), "contextual só com teste real")
	var fonte := FileAccess.get_file_as_string("res://ui/celular_v4/status_candidatura_v4.gd")
	verdadeiro(not fonte.contains("randi") and not fonte.contains("randf") and not fonte.contains("RandomNumberGenerator"), "sem RNG")


func test_data_honesta() -> void:
	igual(StatusCandidaturaV4.data({"dia_envio": 2, "dia_resultado": 0}), {"rotulo": "Candidatura", "dia": 2})
	igual(StatusCandidaturaV4.data({"dia_envio": 2, "dia_resultado": 5}), {"rotulo": "Atualizada", "dia": 5})
	igual(StatusCandidaturaV4.data({}), {}, "sem data, sem rótulo")


func test_historico_so_com_campos_salvos() -> void:
	var s := Simulation.nova_partida({"semente": 3})
	var linhas := StatusCandidaturaV4.historico(s, {"id": "c1", "etapa": "enviada", "dia_envio": 1})
	igual(linhas.size(), 1, "só o envio")
	var com_teste := StatusCandidaturaV4.historico(s, {"id": "c1", "etapa": "aprovada", "dia_envio": 1, "acertos": 4, "nivel": "junior", "dia_resultado": 2})
	verdadeiro(com_teste.any(func(l): return str(l).contains("4 de 5")), "acertos reais")
