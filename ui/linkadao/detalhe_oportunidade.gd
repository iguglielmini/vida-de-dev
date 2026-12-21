class_name DetalheOportunidade
extends Control
## Detalhe de uma vaga do Linkadão: identidade da empresa, sátira, remuneração, requisitos,
## vantagens (verde), desvantagens (rosa), cultura e o botão do próximo passo.
## O texto rola no meio; voltar e a ação ficam numa barra fixa embaixo, sempre visíveis.

signal voltar_pedido
signal acao_pedida(acao: String)

const ALTURA_TOPO := 38.0
const ALTURA_RODAPE := 30.0

var oportunidade: Dictionary = {}
var _rolagem: ScrollContainer
var _rodape: HBoxContainer
var _acao: Button
var _estado: Label
var _voltar: Button
var _estado_atual: Dictionary = {}


func montar(op: Dictionary, estado: Dictionary, largura: float, altura: float) -> void:
	oportunidade = op
	size = Vector2(largura, altura)
	clip_contents = true
	var fundo := Panel.new()
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.add_theme_stylebox_override("panel", EstiloLinkadao.caixa(Paleta.AZUL_NOITE, Paleta.AZUL, 2, 0))
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)

	# Topo: logo maior, cargo e empresa.
	var topo := HBoxContainer.new()
	topo.position = Vector2(6, 4)
	topo.size = Vector2(largura - 12, ALTURA_TOPO - 6)
	topo.add_theme_constant_override("separation", 8)
	add_child(topo)
	topo.add_child(EstiloLinkadao.logo(op["empresa_id"], op["empresa"], op["cor"]))
	var nomes := VBoxContainer.new()
	nomes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nomes.add_theme_constant_override("separation", -2)
	topo.add_child(nomes)
	var cargo := EstiloLinkadao.rotulo(op["cargo"], 17, Paleta.PAPEL)
	cargo.name = "Cargo"
	nomes.add_child(cargo)
	var linha_empresa := "%s · %s" % [op["empresa"], op["regiao"]]
	if not str(op["setor"]).is_empty():
		linha_empresa = "%s · %s · %s" % [op["empresa"], op["setor"], op["regiao"]]
	var empresa := EstiloLinkadao.rotulo(linha_empresa, 14, Paleta.AZUL_FOCO)
	empresa.name = "Empresa"
	nomes.add_child(empresa)
	var salario := EstiloLinkadao.rotulo(op["salario_texto"], 17, Paleta.AMARELO)
	salario.name = "Salario"
	salario.clip_text = false
	topo.add_child(salario)

	# Corpo rolável.
	_rolagem = ScrollContainer.new()
	_rolagem.name = "Rolagem"
	_rolagem.position = Vector2(6, ALTURA_TOPO)
	_rolagem.size = Vector2(largura - 12, altura - ALTURA_TOPO - ALTURA_RODAPE - 4)
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_rolagem)
	var corpo := VBoxContainer.new()
	corpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corpo.add_theme_constant_override("separation", 3)
	_rolagem.add_child(corpo)
	var largura_texto := largura - 34
	if not str(op["frase"]).is_empty():
		_paragrafo(corpo, "\"%s\"" % op["frase"], Paleta.AMARELO, largura_texto, 16).name = "Frase"
	_dados(corpo, op)
	_secao(corpo, "requisitos", "maleta", Paleta.AZUL_FOCO)
	_paragrafo(corpo, op["requisito"], Paleta.PAPEL, largura_texto)
	_paragrafo(corpo, CatalogoLinkadao.texto("detalhe.teste") % [op["perguntas"], op["nota_minima"]], Paleta.CINZA_CLARO, largura_texto)
	_paragrafo(corpo, CatalogoLinkadao.texto("detalhe.sua_stack") % [op["stack_nome"], op["stack_jogador"]], Paleta.CINZA_CLARO, largura_texto)
	_lista(corpo, "vantagens", "check", Paleta.VERDE, op["vantagens"], largura_texto)
	_lista(corpo, "desvantagens", "xis", Paleta.ROSA, op["desvantagens"], largura_texto)
	_secao(corpo, "cultura", "estrela", Paleta.LILAS)
	for frase in op["descricao"]:
		if str(frase) == str(op["requisito"]):
			continue # feed antigo repetia o requisito na descrição
		_paragrafo(corpo, "\"%s\"" % frase, Paleta.CINZA_CLARO, largura_texto)
	if not op["selos"].is_empty():
		_paragrafo(corpo, " · ".join(op["selos"]), Paleta.AMARELO, largura_texto, 14)
	_paragrafo(corpo, CatalogoLinkadao.texto("detalhe.aviso_ficcao"), Paleta.TEXTO_DESATIVADO, largura_texto, 13)

	# Rodapé fixo.
	_rodape = HBoxContainer.new()
	_rodape.name = "Rodape"
	_rodape.position = Vector2(6, altura - ALTURA_RODAPE - 2)
	_rodape.size = Vector2(largura - 12, ALTURA_RODAPE)
	_rodape.add_theme_constant_override("separation", 8)
	add_child(_rodape)
	_voltar = EstiloLinkadao.botao("◀ " + CatalogoLinkadao.texto("detalhe.voltar", "Voltar"))
	_voltar.name = "Voltar"
	_voltar.pressed.connect(func(): voltar_pedido.emit())
	_rodape.add_child(_voltar)
	_estado = EstiloLinkadao.rotulo("", 15, Paleta.CINZA_CLARO)
	_estado.name = "Estado"
	_estado.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_estado.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_rodape.add_child(_estado)
	_acao = EstiloLinkadao.botao("", true, 16)
	_acao.name = "Acao"
	_acao.pressed.connect(func(): acao_pedida.emit(str(_estado_atual.get("acao", ""))))
	_rodape.add_child(_acao)
	atualizar_estado(estado)


func atualizar_estado(estado: Dictionary) -> void:
	_estado_atual = estado
	var acao := str(estado.get("acao", ""))
	_acao.visible = not acao.is_empty()
	if acao == "candidatar":
		_acao.text = CatalogoLinkadao.texto("detalhe.candidatar", "Candidatar ▶") if estado.get("etapa", "") != "sem_resposta" else str(estado["texto"])
		_estado.text = str(estado.get("dica", ""))
	else:
		_acao.text = str(estado.get("texto", ""))
		_estado.text = "" if _acao.visible else str(estado.get("texto", ""))
	_estado.add_theme_color_override("font_color", Paleta.AMARELO if estado.get("destaque", false) else Paleta.CINZA_CLARO)


func confirmar_envio() -> void:
	EstiloLinkadao.estourar(_estado)


func primeiro_foco() -> Control:
	return _acao if _acao.visible else _voltar


func botao_acao() -> Button:
	return _acao


func botao_voltar() -> Button:
	return _voltar


func rolagem() -> ScrollContainer:
	return _rolagem


func rodape() -> Control:
	return _rodape


func estado_texto() -> String:
	return _acao.text if _acao.visible else _estado.text


## Remuneração, modalidade, contratação, jornada e local numa grade de rótulo e valor.
func _dados(pai: Control, op: Dictionary) -> void:
	var grade := GridContainer.new()
	grade.columns = 2
	grade.add_theme_constant_override("h_separation", 10)
	grade.add_theme_constant_override("v_separation", -2)
	pai.add_child(grade)
	var linhas := [
		["dinheiro", CatalogoLinkadao.texto("detalhe.remuneracao"), "%s · %s" % [op["salario_texto"], op["contratacao"]]],
		["local", CatalogoLinkadao.texto("filtros.modalidade"), "%s · %s" % [Linkadao.nome_modalidade(op["modalidade"]), op["local"]]],
		["relogio", CatalogoLinkadao.texto("detalhe.jornada"), op["escala"]],
	]
	for l in linhas:
		var rotulo := HBoxContainer.new()
		rotulo.add_theme_constant_override("separation", 4)
		rotulo.add_child(EstiloLinkadao.icone(l[0]))
		rotulo.add_child(EstiloLinkadao.rotulo(l[1], 14, Paleta.CINZA_CLARO))
		grade.add_child(rotulo)
		var valor := EstiloLinkadao.rotulo(str(l[2]), 15, Paleta.PAPEL, true)
		valor.custom_minimum_size = Vector2(size.x - 160, 0)
		grade.add_child(valor)


func _secao(pai: Control, chave: String, icone: String, cor: Color) -> void:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
	linha.add_child(EstiloLinkadao.icone(icone))
	var titulo := EstiloLinkadao.rotulo(CatalogoLinkadao.texto("detalhe." + chave, chave).to_upper(), 15, cor)
	titulo.name = "Secao_" + chave
	linha.add_child(titulo)
	pai.add_child(linha)


func _lista(pai: Control, chave: String, icone: String, cor: Color, itens: Array, largura: float) -> void:
	_secao(pai, chave, icone, cor)
	for item in itens:
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 6)
		var marcador := EstiloLinkadao.icone(icone)
		marcador.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		linha.add_child(marcador)
		var r := EstiloLinkadao.rotulo(str(item), 15, cor, true)
		r.custom_minimum_size = Vector2(largura - 18, 0)
		r.name = "Item_" + chave
		linha.add_child(r)
		pai.add_child(linha)


func _paragrafo(pai: Control, texto: String, cor: Color, largura: float, tamanho := 15) -> Label:
	var r := EstiloLinkadao.rotulo(texto, tamanho, cor, true)
	r.custom_minimum_size = Vector2(largura, 0)
	pai.add_child(r)
	return r
