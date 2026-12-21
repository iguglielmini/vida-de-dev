extends "res://tests/caso_de_teste.gd"
## Contrato do Celular V3: assets, rotas e IDs. Não abre janela.

const ICONES := [
	"linkadao.png", "empregos.png", "banco.png", "mensagens.png", "agenda.png",
	"saude.png", "expediente.png", "garagem.png", "imoveis.png", "casa.png",
	"mochila.png", "startup.png", "estudos.png", "evolucao.png", "vagas.png",
]


func test_carcacas_e_icones_existem() -> void:
	verdadeiro(FileAccess.file_exists("res://assets/art/ui/celular_v3/carcaca-vertical.png"), "carcaça vertical")
	verdadeiro(FileAccess.file_exists("res://assets/art/ui/celular_v3/carcaca-paisagem.png"), "carcaça paisagem")
	verdadeiro(FileAccess.file_exists("res://assets/art/ui/celular_v3/manifesto.json"), "manifesto")
	for nome in ICONES:
		verdadeiro(FileAccess.file_exists("res://assets/art/ui/celular_v3/icones/" + nome), nome)
		var tex: Texture2D = load("res://assets/art/ui/celular_v3/icones/" + nome)
		verdadeiro(tex != null, "textura " + nome)
		igual(tex.get_width(), 44, nome)
		igual(tex.get_height(), 44, nome)
	var vertical: Texture2D = load("res://assets/art/ui/celular_v3/carcaca-vertical.png")
	igual(vertical.get_width(), 190, "largura vertical")
	igual(vertical.get_height(), 354, "altura vertical")
	var paisagem: Texture2D = load("res://assets/art/ui/celular_v3/carcaca-paisagem.png")
	igual(paisagem.get_width(), 720, "largura paisagem")
	igual(paisagem.get_height(), 320, "altura paisagem")


func test_legado_permanece_para_rollback() -> void:
	for nome in ["aparelho.png", "maos.png", "dedos.png", "mangas.png"]:
		verdadeiro(FileAccess.file_exists("res://assets/art/celular/" + nome), nome)


func test_rotas_preservam_ids() -> void:
	var texto := FileAccess.get_file_as_string("res://assets/art/ui/celular_v3/manifesto.json")
	var manifesto: Dictionary = JSON.parse_string(texto)
	var ativos := {}
	for app in manifesto["apps"]:
		if str(app["status"]) == "ativo":
			ativos[str(app["id"])] = str(app["rotulo"])
	igual(ativos.get("vagas", ""), "Linkadão", "vagas")
	igual(ativos.get("empregos", ""), "Contratos", "empregos")
	verdadeiro(ativos.has("vagas") and ativos.has("empregos"), "ids distintos")
	verdadeiro(not ativos.has("estudos"), "estudos sem rota")
	var inicio := FileAccess.get_file_as_string("res://scenes/celular/app_inicio.gd")
	verdadeiro(inicio.contains("[\"vagas\", \"Linkadão\""), "home vagas")
	verdadeiro(inicio.contains("[\"empregos\", \"Contratos\""), "home empregos")
	verdadeiro(inicio.contains("[\"trabalho\", \"Expediente\""), "home expediente")
	verdadeiro(inicio.contains("[\"transporte\", \"Garagem\""), "home garagem")
	var celular := FileAccess.get_file_as_string("res://scenes/celular/celular.gd")
	verdadeiro(celular.contains("\"vagas\":"), "mapa vagas")
	verdadeiro(celular.contains("\"empregos\":"), "mapa empregos")
	verdadeiro(not celular.contains("preload(\"res://assets/art/celular/maos.png\")"), "sem mãos antigas")


func test_poses_candidatas_nao_aprovadas() -> void:
	var texto := FileAccess.get_file_as_string("res://assets/art/personagem/paper/celular_v2/manifesto.json")
	var manifesto: Dictionary = JSON.parse_string(texto)
	verdadeiro(not bool(manifesto.get("pose_aprovada", true)), "pose não aprovada")
	var cena := FileAccess.get_file_as_string("res://scenes/celular/celular.gd")
	verdadeiro(not cena.contains("celular_v2/consultar"), "cena não aplica pose")
	verdadeiro(cena.contains("FiguraPersonagem"), "fallback paper doll")


func test_cena_usa_canvas_layer() -> void:
	var cena := FileAccess.get_file_as_string("res://scenes/celular/celular.tscn")
	verdadeiro(cena.contains("CanvasLayer"), "camada")
	verdadeiro(cena.contains("carcaca-vertical.png"), "vertical")
	verdadeiro(cena.contains("carcaca-paisagem.png"), "paisagem")
	verdadeiro(not cena.contains("assets/art/celular/maos.png"), "sem mãos na cena")
	verdadeiro(cena.contains("offset_left = 32"), "conteúdo 548")
	verdadeiro(cena.contains("Overlay"), "overlay de popup")
