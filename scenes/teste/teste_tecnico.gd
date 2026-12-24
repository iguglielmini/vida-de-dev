extends Control
## Teste técnico do processo seletivo: perguntas com cronômetro, nota mínima por nível.
## A stack da vaga elimina alternativas erradas; cansaço diminui o tempo.
## O teste gasta 1 hora do dia do jogo.

const CENA_CASA := "res://scenes/casa/casa.tscn"
const MINUTOS_GASTOS := 60
const COR_CERTA := Color("2b9a68")
const COR_ERRADA := Color("c83c52")

@onready var _url: Label = %Url
@onready var _tempo: Label = %Tempo
@onready var _vaga: Label = %Vaga
@onready var _progresso: Label = %Progresso
@onready var _barra: ProgressBar = %BarraTempo
@onready var _tipo: Label = %Tipo
@onready var _enunciado: Label = %Enunciado
@onready var _opcoes: GridContainer = %Opcoes
@onready var _feedback: Label = %Feedback
@onready var _proxima: Button = %Proxima

var _teste: Dictionary
var _candidatura: Dictionary
var _indice := -1          # -1 = tela de apresentação
var _acertos := 0
var _restante := 0.0
var _respondida := false
var _terminou := false
var _botoes: Array[Button] = []


func _exit_tree() -> void:
	Game.retomar(Game.MOTIVO_TESTE)


func _ready() -> void:
	if Game.state == null:
		Game.novo_jogo() # rodar a cena direto no editor (F6)
	_candidatura = ProcessoSeletivo.candidatura(Game.state, Game.teste_candidatura)
	if _candidatura.is_empty() or _candidatura["etapa"] != "teste":
		_preparar_exemplo()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	_teste = ProcessoSeletivo.montar_teste(Game.state, _candidatura, BancoPerguntas.todas(), rng)
	_proxima.pressed.connect(_avancar)
	_url.text = "testes.contrataja.dev/%s" % str(_candidatura["empresa"]).to_lower().replace(" ", "-")
	_vaga.text = "%s · %s" % [_candidatura["empresa"], _candidatura["cargo"]]
	_vaga.tooltip_text = _vaga.text
	_apresentacao()
	Game.rodando = false
	Game.pausar(Game.MOTIVO_TESTE, Game.TIPO_AUTOMATICA)


func _process(delta: float) -> void:
	if _indice < 0 or _respondida or _terminou:
		return
	_restante -= delta
	_barra.value = maxf(_restante, 0.0)
	_tempo.text = "%ds" % ceili(maxf(_restante, 0.0))
	_tempo.add_theme_color_override("font_color", Paleta.ROSA if _restante <= 5.0 else Paleta.AMARELO)
	if _restante <= 0.0:
		_responder(-1)


func _unhandled_input(event: InputEvent) -> void:
	# Teclas 1 a 4 respondem, para jogar no teclado.
	if event is InputEventKey and event.pressed and not event.echo and _indice >= 0 and not _respondida:
		var n: int = event.keycode - KEY_1
		if n >= 0 and n < _botoes.size() and not _botoes[n].disabled:
			_responder(n)


func _apresentacao() -> void:
	var total: int = _teste["perguntas"].size()
	var ajudas := 0
	for p in _teste["perguntas"]:
		if p["eliminada"] >= 0:
			ajudas += 1
	_tipo.hide()
	_barra.hide()
	_tempo.text = ""
	_progresso.text = "Nota mínima %d%% · %d acertos de %d" % [_teste["nota_minima"], _teste["necessarios"], total]
	var linhas := [
		"%d perguntas, %d segundos cada. Tempo esgotado conta como erro." % [total, _teste["segundos"]],
		"Sua stack elimina uma alternativa errada em %d pergunta%s." % [ajudas, "" if ajudas == 1 else "s"],
	]
	if Game.state.energia < ProcessoSeletivo.ENERGIA_CANSADO:
		linhas.append("Você está cansado: %d segundos a menos por pergunta." % ProcessoSeletivo.PENALIDADE_CANSACO)
	linhas.append("O teste leva 1 hora do seu dia. Pode responder tocando ou com as teclas 1 a 4.")
	_enunciado.text = "\n".join(linhas)
	_limpar_opcoes()
	_feedback.text = ""
	_proxima.text = "Começar o teste ▶"
	_proxima.show()
	_proxima.grab_focus()


func _avancar() -> void:
	if _terminou:
		Transicao.ir_para(CENA_CASA)
		return
	_indice += 1
	if _indice >= _teste["perguntas"].size():
		_finalizar()
		return
	_mostrar_pergunta(_teste["perguntas"][_indice])


func _mostrar_pergunta(p: Dictionary) -> void:
	_respondida = false
	_restante = float(_teste["segundos"])
	_barra.max_value = _restante
	_barra.value = _restante
	_barra.show()
	_tipo.show()
	_tipo.text = "SITUAÇÃO DE TRABALHO" if p["tipo"] == "fluxo" else "CONCEITO"
	_progresso.text = "Pergunta %d de %d · acertos %d · mínimo %d" % [_indice + 1, _teste["perguntas"].size(), _acertos, _teste["necessarios"]]
	_enunciado.text = p["enunciado"]
	_feedback.text = ""
	_proxima.hide()
	_limpar_opcoes()
	for i in 4:
		var b := Button.new()
		b.text = "%d. %s" % [i + 1, p["opcoes"][i]]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(0, 54)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 18)
		if i == p["eliminada"]:
			b.disabled = true
			b.text = "✗ " + str(p["opcoes"][i])
			b.tooltip_text = "Sua stack eliminou esta alternativa"
		b.pressed.connect(_responder.bind(i))
		_opcoes.add_child(b)
		_botoes.append(b)
	for b in _botoes:
		if not b.disabled:
			b.grab_focus()
			break


func _responder(escolha: int) -> void:
	if _respondida:
		return
	_respondida = true
	var p: Dictionary = _teste["perguntas"][_indice]
	var certa: int = p["correta"]
	var acertou := escolha == certa
	if acertou:
		_acertos += 1
	for i in _botoes.size():
		var b := _botoes[i]
		b.disabled = true
		if i == certa:
			_pintar(b, COR_CERTA)
		elif i == escolha:
			_pintar(b, COR_ERRADA)
	var inicio := "Certo!" if acertou else ("Tempo esgotado." if escolha < 0 else "Errou.")
	_feedback.text = "%s %s" % [inicio, p["explicacao"]]
	_feedback.add_theme_color_override("font_color", Paleta.VERDE if acertou else Paleta.ROSA)
	_progresso.text = "Pergunta %d de %d · acertos %d · mínimo %d" % [_indice + 1, _teste["perguntas"].size(), _acertos, _teste["necessarios"]]
	var ultima: bool = _indice == _teste["perguntas"].size() - 1
	_proxima.text = "Ver resultado ▶" if ultima else "Próxima ▶"
	_proxima.show()
	_proxima.grab_focus()


func _finalizar() -> void:
	_terminou = true
	var total: int = _teste["perguntas"].size()
	var aprovado: bool = _acertos >= _teste["necessarios"]
	if not _candidatura.get("exemplo", false):
		ProcessoSeletivo.registrar_resultado(Game.state, _candidatura["id"], _acertos)
		Simulation.avancar_tempo(Game.state, MINUTOS_GASTOS)
		Game.salvar()
	_limpar_opcoes()
	_barra.hide()
	_tempo.text = ""
	_tipo.show()
	_tipo.text = "APROVADO" if aprovado else "REPROVADO"
	_tipo.add_theme_color_override("font_color", Paleta.VERDE if aprovado else Paleta.ROSA)
	_progresso.text = "%d de %d · %d%% · mínimo %d%%" % [_acertos, total, roundi(100.0 * _acertos / total), _teste["nota_minima"]]
	if aprovado:
		_enunciado.text = "Mandou bem! O RH vai mandar mensagem para marcar a entrevista."
	else:
		_enunciado.text = "Não foi dessa vez. Estude a stack da vaga (pontos de atributo ajudam) e tente de novo daqui a %d dias." % ProcessoSeletivo.DIAS_PARA_REFAZER
	_feedback.text = ""
	_proxima.text = "Voltar pra casa ▶"
	_proxima.show()
	_proxima.grab_focus()


func _limpar_opcoes() -> void:
	for b in _botoes:
		b.queue_free()
	_botoes.clear()


func _pintar(b: Button, cor: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = cor
	sb.border_color = Paleta.TINTA
	sb.set_border_width_all(2)
	sb.set_content_margin_all(8)
	b.add_theme_stylebox_override("disabled", sb)
	b.add_theme_color_override("font_disabled_color", Paleta.PAPEL)


## Sem candidatura (cena rodada direto no editor): monta um teste de exemplo.
func _preparar_exemplo() -> void:
	_candidatura = {
		"id": "", "empresa": "Exemplo", "cargo": "Júnior React", "nivel": "junior",
		"stack": "front", "etapa": "teste", "exemplo": true,
	}
