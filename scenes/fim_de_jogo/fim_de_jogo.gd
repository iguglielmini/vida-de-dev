extends Control
## Tela de Fim de Jogo: aposentadoria, burnout, AVC por estresse ou falência.
## Segue o padrão do projeto: tela cheia + Fundo + Palco 844×390 + BonecoDev animado.

const CENA_NOVO_JOGO := "res://scenes/novo_jogo/novo_jogo.tscn"
const CENA_MENU := "res://scenes/menu/tela_inicial.tscn"

@onready var _fundo: ColorRect = $Fundo
@onready var _palco: Control = $Palco
@onready var _titulo: Label = %Titulo
@onready var _subtitulo: Label = %Subtitulo
@onready var _texto: Label = %Texto
@onready var _resumo: Label = %Resumo
@onready var _vitrine: Control = %Vitrine
@onready var _novo: Button = %NovaCarreira
@onready var _menu: Button = %VoltarMenu

var _boneco: FiguraPersonagem
var _efeitos: Control
var _tipo := "burnout"
var _tempo := 0.0
var _base_x := 16.0
var _base_y := 8.0


func _ready() -> void:
	Game.rodando = false
	_fundo.color = Paleta.FUNDO_MENU
	if Game.state == null:
		Game.novo_jogo()
	var fim: Dictionary = Game.state.fim_de_jogo
	if fim.is_empty():
		fim = {
			"tipo": "burnout",
			"titulo": "FIM DA CARREIRA",
			"texto": "O expediente terminou antes da aposentadoria.",
			"dia": Game.state.dia,
			"saldo": Game.state.saldo,
			"moeda": Game.state.moeda,
			"entregas": int(Game.state.saude.get("entregas_totais", 0)),
			"demissoes": int(Game.state.saude.get("demissoes", 0)),
			"skills": 0,
			"empresa": str(Game.state.emprego.get("empresa", "")),
		}
	_tipo = str(fim.get("tipo", "burnout"))
	_titulo.text = str(fim.get("titulo", "FIM DE JOGO"))
	var cor := Paleta.VERDE if _tipo == "aposentadoria" else (Paleta.AMARELO if _tipo == "falencia" else Paleta.ROSA)
	_titulo.add_theme_color_override("font_color", cor)
	_subtitulo.text = "Vitória financeira · %s" % GameClock.formatar_data(int(fim.get("dia", 1))) if _tipo == "aposentadoria" else "Carreira encerrada em %s" % GameClock.formatar_data(int(fim.get("dia", 1)))
	_texto.text = str(fim.get("texto", ""))
	_resumo.text = "Dev: %s · %d dia(s) vividos\nSaldo final: %s · Pet: %s\nEntregas: %d · Skills: %d · Demissões: %d" % [
		Game.state.nome,
		int(fim.get("dia", Game.state.dia)),
		Finance.formatar_moeda(int(fim.get("saldo", Game.state.saldo)), str(fim.get("moeda", Game.state.moeda))),
		Catalogo.descrever_pet(Game.state.pet),
		int(fim.get("entregas", 0)),
		int(fim.get("skills", 0)),
		int(fim.get("demissoes", 0)),
	]

	_efeitos = Control.new()
	_efeitos.size = _vitrine.size
	_efeitos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_efeitos.draw.connect(_desenhar_efeitos)
	_vitrine.add_child(_efeitos)

	_boneco = FiguraPersonagem.new()
	_boneco.definir(Game.state.personagem.duplicate(true), false, 2)
	_boneco.definir_expressao(Expressoes.do_fim(_tipo))
	if _boneco.usa_paper():
		_base_x = 46.0
		_base_y = 40.0
	_boneco.position = Vector2(_base_x, _base_y)
	_vitrine.add_child(_boneco)

	_novo.pressed.connect(func(): Transicao.ir_para(CENA_NOVO_JOGO))
	_menu.pressed.connect(func(): Transicao.ir_para(CENA_MENU))
	_novo.grab_focus()
	if not Settings.reduzir_movimento:
		_palco.modulate.a = 0.0
		create_tween().tween_property(_palco, "modulate:a", 1.0, 0.3)


func _process(delta: float) -> void:
	if _boneco == null:
		return
	if Settings.reduzir_movimento:
		_boneco.position = Vector2(_base_x, _base_y)
		return
	_tempo += delta
	if _tipo == "aposentadoria":
		_boneco.position = Vector2(_base_x, _base_y - absf(sin(_tempo * 4.0)) * 10.0)
	elif _tipo in ["burnout", "avc"]:
		_boneco.position = Vector2(_base_x + roundf(sin(_tempo * 28.0) * 1.5), _base_y + roundf(sin(_tempo * 2.0)))
	else:
		_boneco.position = Vector2(_base_x, _base_y + roundf(sin(_tempo * 1.5) * 2.0))
	if _efeitos != null:
		_efeitos.queue_redraw()


func _desenhar_efeitos() -> void:
	var w := _efeitos.size.x
	var h := _efeitos.size.y
	_efeitos.draw_rect(Rect2(16, h - 30, w - 32, 10), Paleta.TINTA)
	if _tipo == "aposentadoria":
		var cores := [Paleta.AMARELO, Paleta.VERDE, Paleta.AZUL_FOCO, Paleta.ROSA]
		for i in 10:
			var x := fmod(22.0 + i * 21.0, w - 24.0)
			var y := 16.0 + float((i * 37) % int(h - 60)) if Settings.reduzir_movimento else fmod(float(i * 31) + _tempo * 42.0, h - 42.0)
			_efeitos.draw_rect(Rect2(x, y, 5, 5), cores[i % cores.size()])
	elif _tipo in ["burnout", "avc"]:
		var cor := Paleta.VERMELHO if _tipo == "avc" else Paleta.ROSA
		var raio := 38.0 if Settings.reduzir_movimento else 34.0 + sin(_tempo * 6.0) * 6.0
		_efeitos.draw_rect(Rect2(w / 2.0 - raio, 18, raio * 2.0, 6), cor)
