class_name CatalogoMoradiasV1
extends RefCounted
## Catálogo candidato das moradias V1. Lê o manifesto, converte o canvas fonte
## para o palco e resolve região, período e mobília. Sem preço, save ou relógio próprio.

const MANIFESTO := "res://assets/art/moradias/v1/manifesto.json"
const MANIFESTO_V12 := "res://assets/art/moradias/v1/objetos_revisao_v12/manifesto.json"
const IDS_REVISAO_V12: Array[String] = [
	"cama/01_colchao",
	"mesa/01_simples",
	"cadeira/01_madeira",
	"computador/01_notebook",
	"decoracao/caneca",
]
const CANVAS := Vector2(1024, 474)
const PALCO := Vector2(844, 390)
const MORADIAS: Array[String] = ["quitinete", "apartamento", "casa"]
const PERIODOS: Array[String] = ["manha", "dia", "tarde", "noite"]
const REGIOES: Array[String] = ["paraiba", "sao_paulo", "amazonas"]
const NIVEIS_CAMA: Array[String] = [
	"cama/01_colchao", "cama/02_solteiro", "cama/03_casal", "cama/04_premium",
]
const NIVEIS_COMPUTADOR: Array[String] = [
	"computador/01_notebook", "computador/02_desktop", "computador/03_duplo", "computador/04_triplo",
]
const NIVEIS_GELADEIRA: Array[String] = [
	"geladeira/01_antiga", "geladeira/02_simples", "geladeira/03_duplex", "geladeira/04_premium",
]
const NIVEIS_CADEIRA: Array[String] = [
	"cadeira/01_madeira", "cadeira/02_escritorio", "cadeira/03_gamer", "cadeira/04_ergonomica",
]
const NIVEIS_MESA: Array[String] = ["mesa/01_simples", "mesa/02_melhorada"]
const NIVEIS_SOFA: Array[String] = ["sofa/01_basico", "sofa/02_confortavel"]
const PORTAS: Array[String] = ["porta/00_fechada", "porta/01_entreaberta", "porta/02_aberta"]
const PILOTO_ACOES: Array[String] = [
	"andar_frente", "andar_direita", "andar_esquerda", "andar_costas", "ociosidade",
]

static var _manifesto: Dictionary = {}
static var _manifesto_v12: Dictionary = {}


static func manifesto() -> Dictionary:
	if _manifesto.is_empty():
		var texto := FileAccess.get_file_as_string(MANIFESTO)
		var lido: Variant = JSON.parse_string(texto)
		if typeof(lido) == TYPE_DICTIONARY:
			_manifesto = lido
	return _manifesto


static func recarregar() -> void:
	_manifesto = {}
	_manifesto_v12 = {}
	manifesto()
	manifesto_v12()


static func manifesto_v12() -> Dictionary:
	if _manifesto_v12.is_empty():
		var texto := FileAccess.get_file_as_string(MANIFESTO_V12)
		var lido: Variant = JSON.parse_string(texto)
		if typeof(lido) == TYPE_DICTIONARY:
			_manifesto_v12 = lido
	return _manifesto_v12


static func objeto_v12(id: String) -> Dictionary:
	var todos: Dictionary = manifesto_v12().get("objetos", {})
	if not todos.has(id):
		return {}
	return todos[id]


static func usa_revisao_v12(moradia: String, layout: Dictionary, id: String) -> bool:
	if moradia != "quitinete" or objeto_v12(id).is_empty():
		return false
	match id:
		"cama/01_colchao":
			return _nivel(layout, "cama", 4) == 1
		"mesa/01_simples":
			return _nivel(layout, "mesa", 2) == 1
		"cadeira/01_madeira":
			return _nivel(layout, "cadeira", 4) == 1
		"computador/01_notebook":
			return _nivel(layout, "computador", 4) == 1 and _nivel(layout, "mesa", 2) == 1
		"decoracao/caneca":
			return _nivel(layout, "mesa", 2) == 1
		_:
			return false


static func escala() -> float:
	return PALCO.x / CANVAS.x


static func para_palco(ponto: Vector2) -> Vector2:
	return (ponto * escala()).round()


static func tamanho_palco(tamanho: Vector2) -> Vector2:
	return (tamanho * escala()).round()


static func periodo_de(minuto: int) -> String:
	if minuto < 9 * 60:
		return "manha"
	if minuto < 17 * 60:
		return "dia"
	if minuto < 19 * 60:
		return "tarde"
	return "noite"


static func cor_periodo(periodo: String) -> Color:
	match periodo:
		"manha":
			return Color(0.94, 0.93, 0.90)
		"tarde":
			return Color(1.0, 0.86, 0.75)
		"noite":
			return Color(0.43, 0.48, 0.73)
		_:
			return Color.WHITE


static func id_regiao(grupo: String, lugar: String) -> String:
	if grupo != "brasil":
		return ""
	match lugar:
		"Paraíba":
			return "paraiba"
		"São Paulo":
			return "sao_paulo"
		"Amazonas":
			return "amazonas"
		_:
			return ""


static func paisagem_pronta(grupo: String, lugar: String) -> bool:
	return id_regiao(grupo, lugar) != ""


static func caminho_paisagem(regiao_id: String, periodo: String) -> String:
	if regiao_id == "" or not PERIODOS.has(periodo):
		return ""
	var paisagens: Dictionary = manifesto().get("paisagens", {})
	if not paisagens.has(regiao_id):
		return ""
	var por_periodo: Dictionary = paisagens[regiao_id]
	if not por_periodo.has(periodo):
		return ""
	return str(por_periodo[periodo].get("arquivo", ""))


static func estrutura(moradia: String) -> Dictionary:
	var todas: Dictionary = manifesto().get("estruturas", {})
	if not todas.has(moradia):
		return {}
	return todas[moradia]


static func objeto(id: String) -> Dictionary:
	var todos: Dictionary = manifesto().get("objetos", {})
	if not todos.has(id):
		return {}
	return todos[id]


static func layout_inicial() -> Dictionary:
	return {
		"cama": 1,
		"computador": 1,
		"geladeira": 1,
		"cadeira": 1,
		"mesa": 1,
		"sofa": 1,
		"caixas": true,
		"pet_cama": false,
		"arranhador": false,
		"porta": 0,
	}


static func layout_melhorado() -> Dictionary:
	return {
		"cama": 4,
		"computador": 4,
		"geladeira": 4,
		"cadeira": 4,
		"mesa": 2,
		"sofa": 2,
		"caixas": false,
		"pet_cama": true,
		"arranhador": true,
		"porta": 0,
	}


static func _nivel(layout: Dictionary, chave: String, maximo: int) -> int:
	return clampi(int(layout.get(chave, 1)), 1, maximo)


static func pecas(moradia: String, layout: Dictionary) -> Array[Dictionary]:
	var sala := estrutura(moradia)
	var saida: Array[Dictionary] = []
	if sala.is_empty():
		return saida
	var slots: Dictionary = sala.get("slots", {})
	if slots.has("cama"):
		saida.append(_peca("cama", NIVEIS_CAMA[_nivel(layout, "cama", 4) - 1], slots["cama"], 2))
	if slots.has("sofa"):
		saida.append(_peca("sofa", NIVEIS_SOFA[_nivel(layout, "sofa", 2) - 1], slots["sofa"], 2))
	if slots.has("mesa"):
		saida.append(_peca("mesa", NIVEIS_MESA[_nivel(layout, "mesa", 2) - 1], slots["mesa"], 3))
	if slots.has("computador"):
		saida.append(_peca("computador", NIVEIS_COMPUTADOR[_nivel(layout, "computador", 4) - 1], slots["computador"], 4))
	if slots.has("cafe"):
		saida.append(_peca("cafe", "decoracao/caneca", slots["cafe"], 4))
	if slots.has("pia"):
		saida.append(_peca("pia", "cozinha/pia", slots["pia"], 5))
	if slots.has("fogao"):
		saida.append(_peca("fogao", "cozinha/fogao", slots["fogao"], 5))
	if slots.has("geladeira"):
		saida.append(_peca("geladeira", NIVEIS_GELADEIRA[_nivel(layout, "geladeira", 4) - 1], slots["geladeira"], 5))
	if slots.has("cadeira"):
		saida.append(_peca("cadeira", NIVEIS_CADEIRA[_nivel(layout, "cadeira", 4) - 1], slots["cadeira"], 6))
	if bool(layout.get("caixas", false)) and slots.has("caixas"):
		saida.append(_peca("caixas", "mudanca/caixas", slots["caixas"], 7))
	if bool(layout.get("pet_cama", false)) and slots.has("pet_cama"):
		saida.append(_peca("pet_cama", "pet/cama", slots["pet_cama"], 7))
	if bool(layout.get("arranhador", false)) and slots.has("pet_cama"):
		var base: Array = slots["pet_cama"]
		saida.append(_peca("arranhador", "pet/arranhador", [int(base[0]) + 70, int(base[1])], 7))
	if slots.has("agua"):
		saida.append(_peca("agua", "pet/agua", slots["agua"], 7))
	if slots.has("comida"):
		saida.append(_peca("comida", "pet/comida", slots["comida"], 7))
	_aplicar_revisao_v12(moradia, layout, saida)
	return saida


static func _peca(slot: String, id: String, pe: Array, camada: int) -> Dictionary:
	var ficha := objeto(id)
	return {
		"slot": slot,
		"id": id,
		"arquivo": str(ficha.get("arquivo", "")),
		"pe_fonte": Vector2(int(pe[0]), int(pe[1])),
		"camada": camada,
		"canvas": _vetor(ficha.get("canvas", [0, 0])),
		"ancora": _vetor(ficha.get("ancora", [0, 0])),
		"bbox": ficha.get("bbox", [0, 0, 0, 0]),
	}


static func posicao_objeto(peca: Dictionary) -> Vector2:
	var pe := para_palco(peca["pe_fonte"])
	var ancora: Vector2 = peca["ancora"]
	return pe - tamanho_palco(ancora)


static func tamanho_objeto(peca: Dictionary) -> Vector2:
	return tamanho_palco(peca["canvas"])


static func area_interacao(peca: Dictionary) -> Rect2:
	var bbox: Array = peca.get("bbox", [0, 0, 0, 0])
	var origem := posicao_objeto(peca) + tamanho_palco(Vector2(int(bbox[0]), int(bbox[1])))
	var tamanho := tamanho_palco(Vector2(int(bbox[2]), int(bbox[3])))
	return Rect2(origem, tamanho)


static func retangulo_visivel_fonte(peca: Dictionary) -> Rect2:
	var bbox: Array = peca.get("bbox", [0, 0, 0, 0])
	var pe: Vector2 = peca["pe_fonte"]
	var ancora: Vector2 = peca["ancora"]
	var origem := pe - ancora + Vector2(int(bbox[0]), int(bbox[1]))
	return Rect2(origem, Vector2(int(bbox[2]), int(bbox[3])))


static func piso_palco(moradia: String) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	var sala := estrutura(moradia)
	for item in sala.get("piso", []):
		pontos.append(para_palco(Vector2(int(item[0]), int(item[1]))))
	return pontos


static func pe_personagem(moradia: String) -> Vector2:
	match moradia:
		"apartamento":
			return para_palco(Vector2(500, 400))
		"casa":
			return para_palco(Vector2(500, 400))
		_:
			return para_palco(Vector2(500, 415))


static func pe_pet(moradia: String) -> Vector2:
	var pe := pe_personagem(moradia)
	# Fica acima da faixa do HUD e ainda no piso visível.
	return Vector2(pe.x + 72.0, minf(pe.y + 4.0, 332.0))


static func pe_peixe(_moradia: String) -> Vector2:
	return para_palco(Vector2(250, 300))


static func area_passeio(moradia: String) -> Rect2:
	var piso := piso_palco(moradia)
	if piso.size() < 4:
		return Rect2(120, 330, 560, 36)
	var min_x := piso[0].x
	var max_x := piso[0].x
	var min_y := piso[0].y
	var max_y := piso[0].y
	for p in piso:
		min_x = minf(min_x, p.x)
		max_x = maxf(max_x, p.x)
		min_y = minf(min_y, p.y)
		max_y = maxf(max_y, p.y)
	var pe := pe_pet(moradia)
	return Rect2(min_x + 80.0, pe.y, maxf(80.0, max_x - min_x - 200.0), 8.0)


static func caminho_piloto(acao: String, quadro: int) -> String:
	return "referencia/moradias/v1/piloto_dev/%s/%02d.png" % [acao, quadro]


static func arquivo_estrutura(moradia: String) -> String:
	if moradia == "quitinete":
		return CatalogoPortaV3B.ESTRUTURA
	return str(estrutura(moradia).get("arquivo", ""))


static func piso_retangulo(moradia: String) -> Rect2:
	var pontos := piso_palco(moradia)
	if pontos.size() < 4:
		return Rect2(42, 300, 760, 62)
	var min_x := pontos[0].x
	var max_x := pontos[0].x
	var min_y := pontos[0].y
	var max_y := pontos[0].y
	for p in pontos:
		min_x = minf(min_x, p.x)
		max_x = maxf(max_x, p.x)
		min_y = minf(min_y, p.y)
		max_y = maxf(max_y, p.y)
	var topo := min_y + 6.0
	var fundo := minf(max_y - 2.0, 348.0)
	return Rect2(min_x + 18.0, topo, maxf(80.0, max_x - min_x - 48.0), maxf(28.0, fundo - topo))


static func obstaculos_palco(moradia: String, layout: Dictionary, porta_fechada: bool) -> Array[Rect2]:
	var saida: Array[Rect2] = []
	var piso := piso_retangulo(moradia)
	for peca in pecas(moradia, layout):
		if str(peca.get("camada_v12", "")) == "sobre_mesa":
			continue
		if peca.has("pegada"):
			saida.append(retangulo_fonte_para_palco(peca["pegada"]))
			continue
		var vis := area_interacao(peca)
		var base := vis.end.y
		# Faixa rasa no pé do móvel: bloqueia atravessar e deixa o corredor da frente.
		var topo := maxf(piso.position.y - 4.0, base - 12.0)
		saida.append(Rect2(vis.position.x, topo, vis.size.x, maxf(12.0, base - topo + 2.0)))
	saida.append(Rect2(436.0, 350.0, 400.0, 40.0))
	if porta_fechada and moradia == "quitinete":
		var folha := CatalogoPortaV3B.posicao_folha()
		var tam := CatalogoPortaV3B.tamanho_folha()
		saida.append(Rect2(folha.x - 8.0, piso.position.y, tam.x + 24.0, piso.size.y))
	return saida


static func ponto_porta(moradia: String) -> Vector2:
	var sala := estrutura(moradia)
	var pe: Array = sala.get("entrada", {}).get("pe", [945, 350])
	var ponto := para_palco(Vector2(int(pe[0]), int(pe[1])))
	var piso := piso_retangulo(moradia)
	ponto.y = clampf(maxf(ponto.y, 328.0), piso.position.y + 4.0, piso.end.y - 4.0)
	ponto.x = clampf(ponto.x, piso.position.x + 8.0, piso.end.x - 8.0)
	return ponto


static func ponto_dentro(moradia: String) -> Vector2:
	var porta := ponto_porta(moradia)
	var piso := piso_retangulo(moradia)
	var centro := pe_personagem(moradia)
	centro.y = minf(centro.y, 342.0)
	return centro


static func retangulo_fonte_para_palco(fonte: Variant) -> Rect2:
	if typeof(fonte) != TYPE_ARRAY:
		return Rect2()
	var r: Array = fonte
	if r.size() < 4:
		return Rect2()
	var origem := para_palco(Vector2(int(r[0]), int(r[1])))
	var fim := para_palco(Vector2(int(r[0]) + int(r[2]), int(r[1]) + int(r[3])))
	return Rect2(origem, fim - origem)


static func ponto_aproximacao(moradia: String, acao: String) -> Vector2:
	var pecas_sala := pecas(moradia, layout_inicial())
	for peca in pecas_sala:
		for item in peca.get("interacao", []):
			if typeof(item) != TYPE_DICTIONARY:
				continue
			if str(item.get("acao", "")) != acao:
				continue
			var pe: Array = item.get("posicao_pe", [])
			if pe.size() < 2:
				continue
			var ponto := para_palco(Vector2(int(pe[0]), int(pe[1])))
			var piso := piso_retangulo(moradia)
			ponto.x = clampf(ponto.x, piso.position.x + 8.0, piso.end.x - 8.0)
			ponto.y = clampf(ponto.y, piso.position.y + 8.0, piso.end.y - 6.0)
			return ponto
	return Vector2.ZERO


static func ponto_no_poligono(ponto: Vector2, poligono: Array) -> bool:
	if poligono.size() < 3:
		return false
	var dentro := false
	var j := poligono.size() - 1
	for i in poligono.size():
		var a: Array = poligono[i]
		var b: Array = poligono[j]
		var yi := float(a[1])
		var yj := float(b[1])
		if (yi > ponto.y) != (yj > ponto.y):
			var xi := float(a[0])
			var xj := float(b[0])
			var corte := (xj - xi) * (ponto.y - yi) / (yj - yi) + xi
			if ponto.x < corte:
				dentro = not dentro
		j = i
	return dentro


static func tampo_mesa_fonte(peca_mesa: Dictionary) -> Array:
	var local: Array = peca_mesa.get("tampo_poligono_local", [])
	if local.is_empty():
		return []
	var origem: Vector2 = peca_mesa.get("pos_fonte", Vector2.ZERO)
	var saida: Array = []
	for item in local:
		saida.append([int(origem.x) + int(item[0]), int(origem.y) + int(item[1])])
	return saida


static func _aplicar_revisao_v12(moradia: String, layout: Dictionary, pecas_sala: Array[Dictionary]) -> void:
	if moradia != "quitinete":
		return
	var mesa_pos := Vector2.ZERO
	var mesa_v12 := false
	var slots_mesa: Dictionary = {}
	for i in pecas_sala.size():
		var peca: Dictionary = pecas_sala[i]
		var id := str(peca.get("id", ""))
		if not usa_revisao_v12(moradia, layout, id):
			continue
		var ficha := objeto_v12(id)
		_preencher_v12(peca, ficha)
		if str(peca.get("slot", "")) == "mesa":
			mesa_v12 = true
			mesa_pos = _vetor(ficha.get("pos", [0, 0]))
			slots_mesa = ficha.get("slots_locais", {})
		pecas_sala[i] = peca
	if not mesa_v12:
		return
	for i in pecas_sala.size():
		var peca: Dictionary = pecas_sala[i]
		var slot := str(peca.get("slot", ""))
		if slot != "computador" and slot != "cafe":
			continue
		var chave := "notebook" if slot == "computador" else "caneca"
		if not slots_mesa.has(chave):
			continue
		var local: Array = slots_mesa[chave]
		var ancora: Vector2 = peca["ancora"]
		var pe := mesa_pos + Vector2(int(local[0]), int(local[1]))
		peca["pe_fonte"] = pe
		peca["pos_fonte"] = pe - ancora
		peca["pai"] = "mesa/01_simples"
		pecas_sala[i] = peca


static func _preencher_v12(peca: Dictionary, ficha: Dictionary) -> void:
	var pos := _vetor(ficha.get("pos", [0, 0]))
	var ancora := _vetor(ficha.get("ancora", [0, 0]))
	peca["arquivo"] = str(ficha.get("arquivo", peca.get("arquivo", "")))
	peca["canvas"] = _vetor(ficha.get("canvas", [0, 0]))
	peca["ancora"] = ancora
	peca["bbox"] = ficha.get("bbox_alpha", [0, 0, 0, 0])
	peca["pos_fonte"] = pos
	peca["pe_fonte"] = pos + ancora
	peca["revisao"] = "v12"
	peca["camada_v12"] = str(ficha.get("camada", "movel"))
	if ficha.has("pegada"):
		peca["pegada"] = ficha["pegada"]
	if ficha.has("sombra"):
		peca["sombra"] = ficha["sombra"]
	if ficha.has("interacao"):
		peca["interacao"] = ficha["interacao"]
	if ficha.has("tampo_poligono_local"):
		peca["tampo_poligono_local"] = ficha["tampo_poligono_local"]
	if ficha.has("assento_local"):
		peca["assento_local"] = ficha["assento_local"]
	if ficha.has("contato_base_local"):
		peca["contato_base_local"] = ficha["contato_base_local"]


static func _vetor(valor: Variant) -> Vector2:
	if typeof(valor) != TYPE_ARRAY:
		return Vector2.ZERO
	var a: Array = valor
	if a.size() < 2:
		return Vector2.ZERO
	return Vector2(int(a[0]), int(a[1]))
