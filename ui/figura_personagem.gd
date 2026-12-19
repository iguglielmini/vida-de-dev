class_name FiguraPersonagem
extends Control
## O mesmo desenho do personagem em qualquer cena.
## Combinação completa usa o PaperDoll. Sem arquivo, fica o desenho provisório.
## A pose padrão é a frontal em pé. A respiração só troca corpo, roupa e um pixel da cabeça.
## O posto troca o desenho inteiro pela pose de costas. Sem rosto frontal em cima.

var _provisorio: BonecoDev
var _paper: PaperDoll
var _rosto := ControladorExpressao.new()
var _sentado := false
var _escala_provisoria := 1
var _quadro_mostrado := ""
var _ar_mostrado := ""
var _posto_quadro := ""
var _posto_ligados: Dictionary = {}
var aparencia: Dictionary = {}


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_provisorio = BonecoDev.new()
	_provisorio.escala = 1
	add_child(_provisorio)
	_paper = PaperDoll.new()
	_paper.visible = false
	add_child(_paper)


func _process(delta: float) -> void:
	if _posto_quadro != "":
		return
	var mudou_emocao := _rosto.avancar(delta)
	if not _paper.visible and not CatalogoPaper.combinacao_pronta(aparencia):
		return
	_rosto.avancar_rosto(delta)
	_rosto.avancar_respiracao(delta)
	var quadro := _quadro_visivel()
	var ar := _ar_visivel()
	if mudou_emocao or quadro != _quadro_mostrado or ar != _ar_mostrado:
		_aplicar(quadro)


func _exit_tree() -> void:
	_rosto.parar_animacao()
	_rosto.parar_respiracao()


func definir(dados: Dictionary, sentado := false, escala_provisoria := 1) -> void:
	aparencia = dados
	_sentado = sentado
	_escala_provisoria = escala_provisoria
	_posto_quadro = ""
	_posto_ligados = {}
	_aplicar()


## Pose de costas do piloto. Recusa aparência sem preset. Não mistura cabeça frontal.
func definir_posto(dados: Dictionary, quadro: String, ligados: Dictionary = {}) -> bool:
	var preset := PostoV1.preset_de(dados)
	if preset == "":
		_posto_quadro = ""
		_posto_ligados = {}
		return false
	aparencia = dados
	_posto_quadro = quadro if quadro != "" else PostoV1.quadro_base()
	_posto_ligados = ligados.duplicate()
	_rosto.parar_animacao()
	_rosto.parar_respiracao()
	_aplicar_posto(preset)
	return true


func em_posto() -> bool:
	return _posto_quadro != ""


func definir_expressao(id: String) -> void:
	if _rosto.definir_expressao(id):
		_aplicar()


func resetar_expressao() -> void:
	if _rosto.resetar_expressao():
		_aplicar()


func tocar_expressao(id: String, duracao: float) -> void:
	if _rosto.tocar_expressao(id, duracao):
		_aplicar()


func definir_base(id: String) -> void:
	if _rosto.definir_base(id):
		_aplicar()


func expressao_atual() -> String:
	return _rosto.expressao_atual()


func comecar_fala(duracao: float = -1.0) -> void:
	_rosto.comecar_fala(duracao)
	_aplicar(_quadro_visivel())


func parar_fala() -> void:
	_rosto.parar_fala()
	_aplicar(_quadro_visivel())


func disparar_piscar() -> void:
	if _rosto.disparar_piscar():
		_aplicar(_quadro_visivel())


func parar_animacao() -> void:
	_rosto.parar_animacao()
	_aplicar(_quadro_visivel())


func esta_falando() -> bool:
	return _rosto.esta_falando()


func _quadro_visivel() -> String:
	if _movimento_reduzido():
		return "base"
	return _rosto.quadro_rosto()


func _ar_visivel() -> String:
	if _movimento_reduzido():
		return "base"
	return _rosto.quadro_respiracao()


func _movimento_reduzido() -> bool:
	if not is_inside_tree():
		return false
	var configs := get_node_or_null("/root/Settings")
	if configs == null:
		return false
	return bool(configs.get("reduzir_movimento"))


func _aplicar(quadro: String = "") -> void:
	if _posto_quadro != "":
		var preset := PostoV1.preset_de(aparencia)
		if preset != "":
			_aplicar_posto(preset)
			return
		_posto_quadro = ""
	if quadro == "":
		quadro = _quadro_visivel()
	_quadro_mostrado = quadro
	_ar_mostrado = _ar_visivel()
	var visual := aparencia.duplicate()
	visual["expressao"] = _rosto.expressao_atual()
	visual["quadro_rosto"] = quadro
	visual["respiracao"] = _ar_mostrado
	var completo := CatalogoPaper.combinacao_pronta(visual)
	_paper.visible = completo
	_provisorio.visible = not completo
	if completo:
		_paper.definir(visual, 1)
		size = _paper.size
	else:
		_provisorio.escala = _escala_provisoria
		_provisorio.sentado = _sentado
		_provisorio.aparencia = aparencia
		size = _provisorio.size
	custom_minimum_size = size


func _aplicar_posto(preset: String) -> void:
	var canvas := PostoV1.canvas_personagem()
	_paper.visible = true
	_provisorio.visible = false
	_paper.texture = PostoTrabalho.textura_personagem(preset, _posto_quadro, aparencia, _posto_ligados)
	_paper.custom_minimum_size = Vector2(canvas)
	_paper.size = Vector2(canvas)
	size = Vector2(canvas)
	custom_minimum_size = size
	_quadro_mostrado = _posto_quadro
	_ar_mostrado = "base"


func usa_paper() -> bool:
	return _paper.visible


func textura() -> Texture2D:
	if _paper.visible:
		return _paper.texture
	return _provisorio.texture


var texture: Texture2D:
	get:
		return textura()


func ancora_pes() -> Vector2:
	if _posto_quadro != "":
		return Vector2(PostoV1.ancora_pes())
	if _paper.visible:
		var pe := ContratoPersonagem.pes()
		return Vector2(pe)
	return Vector2(BonecoDev.CENTRO_X, BonecoDev.LINHA_PE) * float(_provisorio.escala)


## Coloca os olhos dentro de uma câmera. A pose continua o quadro frontal.
func posicao_do_rosto(area: Vector2) -> Vector2:
	if not _paper.visible:
		var rosto := BonecoDev.regiao_rosto(aparencia)
		return Vector2((area.x - size.x) / 2.0, -float(rosto.position.y) * float(_provisorio.escala))
	var sexo := str(aparencia.get("sexo", "m"))
	var pontos := ContratoPersonagem.ancoras(sexo, str(aparencia.get("corpo", "medio")), "medio")
	var olho: Vector2i = pontos["olho_esquerdo"]
	olho.y += CatalogoPaper.deslocamento_cabeca(str(aparencia.get("altura", "medio")))
	var outro: Vector2i = pontos["olho_direito"]
	var centro := (olho.x + outro.x) >> 1
	return Vector2(area.x * 0.5 - float(centro), area.y * 0.42 - float(olho.y))
