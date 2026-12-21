class_name FiguraPersonagem
extends Control
## O mesmo desenho do personagem em qualquer cena.
## Combinação completa usa o PaperDoll. Sem arquivo, fica o desenho provisório.
## A pose padrão é a frontal em pé. A respiração só troca corpo, roupa e um pixel da cabeça.
## O posto troca o desenho inteiro pela pose de costas. Sem rosto frontal em cima.
## A caminhada candidata só entra quando a aparência fecha um preset exato V3A ou V3B.1.

var _provisorio: BonecoDev
var _paper: PaperDoll
var _rosto := ControladorExpressao.new()
var _sentado := false
var _escala_provisoria := 1
var _quadro_mostrado := ""
var _ar_mostrado := ""
var _posto_quadro := ""
var _posto_ligados: Dictionary = {}
var _caminhada_direcao := ""
var _caminhada_quadro := 0
var _caminhada_andando := false
var _repouso_direcao := "frente"
var _alcance := false
var aparencia: Dictionary = {}
static var _texturas_caminhada: Dictionary = {}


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
	if _posto_quadro != "" or _caminhada_andando or _alcance or _repouso_direcao != "frente":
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
	_alcance = false
	_repouso_direcao = "frente"
	_limpar_caminhada()
	_aplicar()


## Pose de costas do piloto. Recusa aparência sem preset. Não mistura cabeça frontal.
func definir_posto(dados: Dictionary, quadro: String, ligados: Dictionary = {}) -> bool:
	var preset := PostoV1.preset_de(dados)
	if preset == "":
		_posto_quadro = ""
		_posto_ligados = {}
		return false
	aparencia = dados
	_limpar_caminhada()
	_posto_quadro = quadro if quadro != "" else PostoV1.quadro_base()
	_posto_ligados = ligados.duplicate()
	_rosto.parar_animacao()
	_rosto.parar_respiracao()
	_aplicar_posto(preset)
	return true


func em_posto() -> bool:
	return _posto_quadro != ""


## Pose de caminhada do piloto. Recusa aparência sem preset. Não troca a figura.
## Parado frontal volta ao Paper Doll. Frente V3A reusa cabeça e cabelo aprovados.
func definir_caminhada(dados: Dictionary, direcao: String, quadro: int, andando: bool, direcao_repouso: String = "frente") -> bool:
	aparencia = dados
	_posto_quadro = ""
	_posto_ligados = {}
	_alcance = false
	_repouso_direcao = direcao_repouso if direcao_repouso in CatalogoCaminhada.DIRECOES else "frente"
	if not andando:
		_limpar_caminhada()
		_aplicar()
		return CatalogoCaminhada.preset_de(dados) != ""
	var preset := CatalogoCaminhada.preset_de(dados)
	if preset == "" or direcao not in CatalogoCaminhada.DIRECOES:
		_limpar_caminhada()
		_aplicar()
		return false
	_caminhada_andando = true
	_caminhada_direcao = direcao
	_caminhada_quadro = clampi(quadro, 0, CatalogoCaminhada.QUADROS - 1)
	_rosto.parar_animacao()
	_rosto.parar_respiracao()
	return _aplicar_caminhada(preset)


func definir_alcance(dados: Dictionary) -> bool:
	aparencia = dados
	_posto_quadro = ""
	_posto_ligados = {}
	_limpar_caminhada()
	_repouso_direcao = "frente"
	var preset := CatalogoCaminhada.preset_de(dados)
	if not CatalogoCaminhada.tem_alcance(preset):
		_alcance = false
		_aplicar()
		return false
	_alcance = true
	_rosto.parar_animacao()
	_rosto.parar_respiracao()
	return _aplicar_alcance()


func em_caminhada() -> bool:
	return _caminhada_andando


func direcao_caminhada() -> String:
	return _caminhada_direcao


func quadro_caminhada() -> int:
	return _caminhada_quadro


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
	if _alcance:
		if _aplicar_alcance():
			return
		_alcance = false
	if _caminhada_andando:
		var piloto := CatalogoCaminhada.preset_de(aparencia)
		if piloto != "" and _aplicar_caminhada(piloto):
			return
		_limpar_caminhada()
	if not _caminhada_andando and _repouso_direcao != "frente":
		var preset_repouso := CatalogoCaminhada.preset_de(aparencia)
		if CatalogoCaminhada.tem_repouso_direcional(preset_repouso) and _aplicar_repouso(preset_repouso):
			return
		_repouso_direcao = "frente"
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


func _limpar_caminhada() -> void:
	_caminhada_andando = false
	_caminhada_direcao = ""
	_caminhada_quadro = 0


func _aplicar_caminhada(preset: String) -> bool:
	var img := _imagem_caminhada(preset, _caminhada_direcao, _caminhada_quadro)
	if img.get_width() != ContratoPersonagem.largura() or img.get_height() != ContratoPersonagem.altura():
		_limpar_caminhada()
		return false
	_paper.visible = true
	_provisorio.visible = false
	_paper.aplicar_imagem(img, 1)
	size = _paper.size
	custom_minimum_size = size
	_quadro_mostrado = "%s_%d" % [_caminhada_direcao, _caminhada_quadro]
	_ar_mostrado = "base"
	return true


func _aplicar_repouso(preset: String) -> bool:
	var img := _imagem_arquivo(CatalogoCaminhadaV3B.relativo_repouso(_repouso_direcao, preset), "%s_repouso_%s" % [preset, _repouso_direcao])
	if img.get_width() != ContratoPersonagem.largura() or img.get_height() != ContratoPersonagem.altura():
		return false
	_paper.visible = true
	_provisorio.visible = false
	_paper.aplicar_imagem(img, 1)
	size = _paper.size
	custom_minimum_size = size
	_quadro_mostrado = "repouso_%s" % _repouso_direcao
	_ar_mostrado = "base"
	return preset != ""


func _aplicar_alcance() -> bool:
	var preset := CatalogoCaminhada.preset_de(aparencia)
	if CatalogoCaminhada.familia(preset) != "v3b":
		preset = CatalogoCaminhadaV3B.PRESET
	var img := _imagem_arquivo(CatalogoCaminhadaV3B.relativo_alcance(preset), "%s_alcance" % preset)
	if img.get_width() != ContratoPersonagem.largura() or img.get_height() != ContratoPersonagem.altura():
		return false
	_paper.visible = true
	_provisorio.visible = false
	_paper.aplicar_imagem(img, 1)
	size = _paper.size
	custom_minimum_size = size
	_quadro_mostrado = "alcance"
	_ar_mostrado = "base"
	return true


func _imagem_caminhada(preset: String, direcao: String, quadro: int) -> Image:
	var chave := "%s_%s_%d" % [preset, direcao, quadro]
	if _texturas_caminhada.has(chave):
		var guardada: Image = _texturas_caminhada[chave]
		return guardada
	var w := ContratoPersonagem.largura()
	var h := ContratoPersonagem.altura()
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	if CatalogoCaminhada.familia(preset) == "v3b":
		var sprite_v3b := _rgba(PaperDoll.carregar(CatalogoCaminhadaV3B.relativo_direcao(direcao, quadro, preset)))
		if sprite_v3b.get_width() != w or sprite_v3b.get_height() != h:
			return Image.new()
		img.blend_rect(sprite_v3b, Rect2i(0, 0, w, h), Vector2i.ZERO)
	elif direcao == "frente":
		var corpo := _rgba(PaperDoll.carregar(CatalogoCaminhadaV3A.relativo_corpo(preset, quadro)))
		if corpo.get_width() != w or corpo.get_height() != h:
			return Image.new()
		img.blend_rect(corpo, Rect2i(0, 0, w, h), Vector2i.ZERO)
		var sexo := str(aparencia.get("sexo", "m"))
		var cabeca := _rgba(PaperDoll.carregar(CatalogoPaper.cabeca(sexo)))
		if cabeca.get_width() == w and cabeca.get_height() == h:
			img.blend_rect(cabeca, Rect2i(0, 0, w, h), Vector2i.ZERO)
		var cabelo := _rgba(PaperDoll.carregar(CatalogoPaper.cabelo_frente(sexo, "curto")))
		if cabelo.get_width() == w and cabelo.get_height() == h:
			img.blend_rect(cabelo, Rect2i(0, 0, w, h), Vector2i.ZERO)
	else:
		var sprite := _rgba(PaperDoll.carregar(CatalogoCaminhadaV3A.relativo_direcao(preset, direcao, quadro)))
		if sprite.get_width() != w or sprite.get_height() != h:
			return Image.new()
		img.blend_rect(sprite, Rect2i(0, 0, w, h), Vector2i.ZERO)
	_texturas_caminhada[chave] = img
	return img


func _imagem_arquivo(relativo: String, chave: String) -> Image:
	if _texturas_caminhada.has(chave):
		var guardada: Image = _texturas_caminhada[chave]
		return guardada
	var img := _rgba(PaperDoll.carregar(relativo))
	_texturas_caminhada[chave] = img
	return img


func _rgba(origem: Image) -> Image:
	if origem.get_width() <= 0:
		return origem
	if origem.get_format() == Image.FORMAT_RGBA8:
		return origem
	var copia := origem.duplicate()
	copia.convert(Image.FORMAT_RGBA8)
	return copia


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
	if _caminhada_andando or _alcance or _repouso_direcao != "frente" or _paper.visible:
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
