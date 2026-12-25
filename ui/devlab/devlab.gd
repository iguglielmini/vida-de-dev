class_name DevLab
extends Control
## DevLab V1 (ADR 0019): componente de UI dos estudos. Origem: pacote devlab_v1
## (demo/ui/devlab/devlab.gd), adaptado: ids de área do jogo (`back`), fonte VT323 do
## UiTheme, cabeçalho com o XP real da Progressao e resultado canônico vindo do domínio.
## Não acessa Game, SaveSystem nem relógio: emite pedidos e recebe respostas.
signal iniciar_pedido(desafio_id: String)
signal confirmar_pedido(resultado: Dictionary)
signal cancelar_pedido
signal sair_pedido
@export var fonte_ui: Font
@export var fonte_codigo: Font
const ICONS := "res://assets/art/ui/evolucao_v1/icones/"
const NAMES := {"front":"Front-end","back":"Back-end","devops":"DevOps","ia":"IA","qa":"QA"}
const FILES := {"front":"front","back":"backend","devops":"devops","ia":"ia","qa":"qa"}
const MODES := {"debugger":"Code Debugger","layout":"Layout Builder","system":"System Design","incident":"Incident Room","query":"Query Master","ai":"AI Lab","qa":"Test Lab"}
const DIFFICULTY := ["Fundamentos","Aplicação","Intermediário","Avançado","Especialista"]
const BG := Color("#101222")
const PANEL := Color("#222338")
const LINE := Color("#826aa4")
const GOLD := Color("#ffd16f")
const TEXT := Color("#f4e8d4")
const TEAL := Color("#68d8d0")
const RED := Color("#df514e")
var catalogo: Array = []
var perfil: Dictionary = {}
var sessao: DevLabSessao = DevLabSessao.new() # tipo explícito: lido por JanelaDevLab e pelos testes
var tela := ""
var area := "front"
var selected := ""
var demo_livre := false
var _base: Control
var _d: Dictionary = {}
var _opcoes: Array = []
var _escolha := ""
var _layout: Dictionary = {}
var _preview_width := 375
var _edges: Array = []
var _evidence_page := 0
var _from := ""
var _cases: Array = []
var _option_buttons := {}
var _qa_buttons := {}
var _qa_counter: Label
var _confirm: Button
var _result: Dictionary = {}
var _pending := false
var _message: Label
var _dialog: ConfirmationDialog

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP # nada da casa por trás recebe toque (DL-20)
	# Autoload lido pela árvore: este script é class_name e pode compilar antes dos
	# autoloads existirem (ex.: tipado num script de teste rodado com -s).
	var ui_tema: Node = get_node_or_null("/root/UiTheme")
	if fonte_ui == null and ui_tema != null:
		var tema: Theme = ui_tema.get("tema") as Theme
		if tema != null:
			fonte_ui = tema.default_font

func configurar(items: Array, profile: Dictionary, all_demo := false) -> void:
	catalogo = items.duplicate(true)
	perfil = profile.duplicate(true)
	demo_livre = false # produção: nunca libera todas as faixas (all_demo é só da prova isolada)
	mostrar_inicio()

func _style(fill: Color, stroke: Color, thick := 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = stroke
	s.set_border_width_all(thick)
	s.set_corner_radius_all(4)
	s.anti_aliasing = false
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	return s

func _place(c: Control, x: float,y: float,w: float,h: float) -> void:
	c.position = Vector2(x,y)
	c.size = Vector2(w,h)

func _label(parent: Control, text: String, x: float,y: float,w: float,h: float, size_: int=16, color_: Color=TEXT, wrap_: bool=false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size",size_)
	l.add_theme_color_override("font_color",color_)
	if fonte_ui:
		l.add_theme_font_override("font",fonte_ui)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap_ else TextServer.AUTOWRAP_OFF
	l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING if wrap_ else TextServer.OVERRUN_TRIM_ELLIPSIS
	l.clip_text = not wrap_
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap_:
		# Sem largura mínima o Label com quebra calcula a altura com largura 0 (uma palavra
		# por linha), cresce além de `h` e o texto centralizado desce para fora da caixa.
		l.custom_minimum_size = Vector2(w, 0)
	parent.add_child(l)
	_place(l,x,y,w,h)
	return l

func _button_theme(b: Button, chosen: bool=false, primary: bool=false) -> void:
	var fill := GOLD if primary else PANEL
	var ink := BG if primary else TEXT
	b.add_theme_stylebox_override("normal",_style(fill,GOLD if chosen or primary else LINE,2 if chosen else 1))
	b.add_theme_stylebox_override("hover",_style(fill.lightened(.1),GOLD,2))
	b.add_theme_stylebox_override("pressed",_style(fill.darkened(.15),GOLD,2))
	b.add_theme_stylebox_override("disabled",_style(PANEL.darkened(.35),LINE.darkened(.35)))
	var focus := _style(Color.TRANSPARENT,TEAL,2)
	focus.draw_center = false
	b.add_theme_stylebox_override("focus",focus)
	for k in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(k,ink)
	b.add_theme_color_override("font_disabled_color",TEXT.darkened(.42))
	b.add_theme_font_size_override("font_size",16)
	if fonte_ui:
		b.add_theme_font_override("font",fonte_ui)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _button(parent: Control, txt: String, x: float,y: float,w: float,h: float, callback: Callable, primary: bool=false, chosen: bool=false) -> Button:
	var b := Button.new()
	b.text = txt
	_button_theme(b,chosen,primary)
	b.custom_minimum_size = Vector2(42,42)
	parent.add_child(b)
	_place(b,x,y,w,h)
	b.pressed.connect(callback)
	return b

func _panel(x: float,y: float,w: float,h: float) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel",_style(PANEL.darkened(.1),LINE))
	_base.add_child(p)
	_place(p,x,y,w,h)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func _rule(y: int) -> void:
	var line := ColorRect.new()
	line.color = LINE
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_base.add_child(line)
	_place(line,8,y,828,1)

func _icon(parent: Control, name_: String,x: float,y: float,w: float,h: float) -> void:
	var t := TextureRect.new()
	t.texture = load(ICONS+name_+".png") as Texture2D
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	_place(t,x,y,w,h)

func _screen(name_: String, title_: String) -> void:
	tela = name_
	if is_instance_valid(_base):
		remove_child(_base)
		_base.queue_free()
	_base = Control.new()
	_base.name = "Tela_"+name_
	add_child(_base)
	_place(_base,0,0,844,390)
	_base.clip_contents = true
	var bg := ColorRect.new()
	bg.color = BG
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_base.add_child(bg)
	_place(bg,0,0,844,390)
	_label(_base,"DEV LAB  /  "+title_,12,7,410,34,18,GOLD)
	var lvl := int(perfil.get("nivel",1))
	var xp_text := "Nível %d · %d/%d XP" % [lvl,int(perfil.get("xp_faixa",0)),int(perfil.get("xp_proxima",0))] if not bool(perfil.get("nivel_maximo",false)) else "Nível %d · máximo" % lvl
	var status := _label(_base,xp_text,421,7,265,34,15,TEXT)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_icon(_base,"energia",697,8,28,30)
	var en := _label(_base,"%d%%"%int(perfil.get("energia",0)),730,7,100,34,17,TEAL)
	en.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rule(44)
	_rule(339)
	_message = _label(_base,"",310,344,312,42,14,RED,true)
	_message.hide()
	_confirm = null

func _scroll(parent: Control, x: float,y: float,w: float,h: float) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.follow_focus = true
	parent.add_child(sc)
	_place(sc,x,y,w,h)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation",6)
	sc.add_child(v)
	return v

func _flow_label(v: VBoxContainer, txt: String, width: float, size_: int=16, color_: Color=TEXT) -> Label:
	var l := Label.new()
	l.text = txt
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",size_)
	l.add_theme_color_override("font_color",color_)
	var font: Font = fonte_ui if fonte_ui else ThemeDB.fallback_font
	if fonte_ui:
		l.add_theme_font_override("font",fonte_ui)
	l.custom_minimum_size.y = ceilf(font.get_multiline_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,maxf(20,width-24),size_).y)+3
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(l)
	return l

func _flow_button(v: VBoxContainer, txt: String, width: float, cb: Callable, chosen: bool=false, primary: bool=false) -> Button:
	var b := Button.new()
	b.text = txt
	_button_theme(b,chosen,primary)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var f: Font = fonte_ui if fonte_ui else ThemeDB.fallback_font
	b.custom_minimum_size.y = maxf(42,ceilf(f.get_multiline_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,maxf(20,width-40),16).y)+14)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(b)
	b.pressed.connect(cb)
	return b

func _skill(a: String) -> int:
	return int(perfil.get("atributos",{}).get(a,1))

func _history(id: String) -> Dictionary:
	return perfil.get("historico",{}).get(id,{})

func _area_progress(a: String) -> String:
	var complete := 0
	var total := 0
	for d in catalogo:
		if d.area==a:
			total += 1
			if _history(d.id).get("melhor_classe","")=="correta":
				complete += 1
	return "%d/%d"%[complete,total]

func _find(id: String) -> Dictionary:
	for item in catalogo:
		if item.id == id:
			return item
	return {}

func _allowed(d: Dictionary) -> bool:
	return DevLabRegras.habilitado(d,_skill(d.area)) # produção: sempre pelo atributo real

func mostrar_inicio() -> void:
	_screen("inicio","Estudos")
	for i in range(DevLabRegras.AREAS.size()):
		var a: String = DevLabRegras.AREAS[i]
		var x := 12+(i%3)*274
		var y := 54+floori(i/3.0)*95
		var b := _button(_base,"",x,y,262,86,mostrar_trilhas.bind(a),false,area==a)
		_icon(b,FILES[a],12,14,48,48)
		_label(b,NAMES[a],72,12,180,30,18)
		_label(b,"%d/100 · %s feitos"%[_skill(a),_area_progress(a)],72,47,180,22,15,TEAL)
		var bar := ColorRect.new()
		bar.color = TEAL
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(bar)
		_place(bar,72,72,150*_skill(a)/100.0,4)
	_panel(560,149,262,86)
	_label(_base,"Treine. Erre no laboratório.",571,155,240,35,14,TEAL,true)
	_label(_base,"Não em produção.",571,194,240,28,15,TEXT)
	var first := ""
	for d in catalogo:
		if _allowed(d) and _history(d.id).is_empty() and int(perfil.get("energia",0))>=int(DevLabRegras.custo(int(d.faixa)).energia):
			first = d.id
			break
	_panel(12,248,810,78)
	var recommendation := _find(first)
	_label(_base,"Próximo: "+String(recommendation.get("titulo","Revisar desafios")),24,263,540,35,17)
	var next_btn := _button(_base,"Estudar",602,264,205,46,iniciar_pedido.emit.bind(first),true)
	next_btn.disabled = first.is_empty()
	if first.is_empty():
		next_btn.tooltip_text = "Sem desafio recomendado disponível; confira trilhas e energia."
	_button(_base,"Voltar à quitinete",12,344,190,42,sair_pedido.emit)
	_button(_base,"Histórico",672,344,160,42,mostrar_historico)

func mostrar_trilhas(a: String) -> void:
	area = a
	selected = ""
	_screen("trilhas",NAMES[area]+" · "+_area_progress(area))
	for i in range(DevLabRegras.AREAS.size()):
		var id: String = DevLabRegras.AREAS[i]
		_button(_base,NAMES[id],12,54+55*i,172,46,mostrar_trilhas.bind(id),false,id==area)
	var v := _scroll(_base,198,54,634,278)
	for d in catalogo:
		if d.area != a:
			continue
		var locked := not _allowed(d)
		var h := _history(d.id)
		var c: Dictionary = DevLabRegras.custo(int(d.faixa))
		var b := _flow_button(v,"%s · %s\n%s · %d min · −%d energia · %s" % [d.titulo,DIFFICULTY[int(d.faixa)-1],MODES[d.modo],c.minutos,c.energia,String(h.get("ultima_classe","Novo"))],618,iniciar_pedido.emit.bind(d.id))
		b.disabled = locked or int(perfil.get("energia",0))<int(c.energia)
		if locked:
			b.text += "\nRequer habilidade %d+"%((int(d.faixa)-1)*20+1)
		elif int(perfil.get("energia",0)) < int(c.energia):
			b.text += "\nEnergia insuficiente"
	_button(_base,"Voltar",12,344,130,42,mostrar_inicio)
	_button(_base,"Histórico",672,344,160,42,mostrar_historico)

func informar_rejeicao(motivo: String) -> void:
	if is_instance_valid(_message):
		_message.text = motivo
		if tela == "pendente":
			# No rodapé desta tela fica o botão de tentar de novo: o aviso sobe para o corpo.
			_place(_message,16,140,812,48)
			_message.add_theme_font_size_override("font_size",16)
		_message.show()

## Atualiza o perfil fora de uma tentativa (ex.: energia mudou) e redesenha a tela atual.
func atualizar_perfil(profile: Dictionary) -> void:
	if _pending or tela == "desafio":
		return
	perfil = profile.duplicate(true)
	match tela:
		"inicio": mostrar_inicio()
		"trilhas": mostrar_trilhas(area)
		"historico": mostrar_historico()

func abrir_desafio(id: String,tentativa: String) -> bool:
	var d := _find(id)
	if d.is_empty():
		return false
	var h := _history(id)
	if not sessao.iniciar(d,_skill(d.area),int(perfil.get("energia",0)),tentativa,int(h.get("melhor_xp",0)),demo_livre):
		return false
	_d = d
	area = d.area
	_escolha = ""
	_edges = []
	_cases = []
	_from = ""
	_preview_width = 375
	_evidence_page = 0
	_pending = false
	_result = {}
	_opcoes = DevLabRegras.embaralhar(d.get("alternativas",[]),hash(tentativa))
	if d.modo=="layout":
		_layout = {"mobile":d.config.mobile_cols[0],"desktop":d.config.desktop_cols[0],"gap":d.config.gaps[0],"altura":d.config.button_heights[0]}
	_render_desafio()
	return true

func _render_desafio() -> void:
	_screen("desafio",MODES[_d.modo]+" · "+DIFFICULTY[int(_d.faixa)-1])
	match _d.modo:
		"layout": _render_layout()
		"system": _render_system()
		"qa": _render_qa()
		_: _render_quiz()
	_button(_base,"Voltar",12,344,130,42,_pedir_cancelar)
	_confirm = _button(_base,"Confirmar" if _d.modo in ["debugger","incident","query","ai"] else "Validar",635,344,197,42,_submit,true)
	_confirm.disabled = _pending or (_d.modo in ["debugger","incident","query","ai"] and _escolha.is_empty()) or (_d.modo=="qa" and _cases.is_empty())

func _render_quiz() -> void:
	_option_buttons.clear()
	_panel(12,53,356,278)
	_label(_base,_d.topico,22,58,337,28,16,TEAL)
	if _d.modo in ["debugger","query"]:
		var editor := CodeEdit.new()
		editor.name = "EvidenciaCodigo"
		editor.text = _d.evidencia
		editor.editable = false
		editor.gutters_draw_line_numbers = true
		editor.add_theme_font_size_override("font_size",15)
		if fonte_codigo:
			editor.add_theme_font_override("font",fonte_codigo)
		elif fonte_ui:
			editor.add_theme_font_override("font",fonte_ui)
		var hl := CodeHighlighter.new()
		for key in ["const","async","await","function","return","SELECT","FROM","WHERE","ORDER","BY","LIMIT","if","throw"]:
			hl.add_keyword_color(key,GOLD)
		hl.number_color = TEAL
		hl.symbol_color = Color("#bca3dc")
		hl.function_color = TEAL
		hl.member_variable_color = TEXT
		# Somente leitura não pode esmaecer o código (contraste no celular).
		editor.add_theme_color_override("font_readonly_color", TEXT)
		editor.add_theme_color_override("font_color", TEXT)
		editor.syntax_highlighter = hl
		_base.add_child(editor)
		_place(editor,22,92,336,125 if _d.modo=="query" else 227)
		if _d.modo=="query":
			var plan := _scroll(_base,22,221,336,104)
			_flow_label(plan,"PLANO SIMULADO",326,14,TEAL)
			for line in _d.get("visual",{}).get("plano",[]):
				_flow_label(plan,line,326,14)
	elif _d.modo=="incident":
		_incident_evidence()
	elif _d.modo=="ai":
		_ai_evidence()
	else:
		var evidence := _scroll(_base,22,92,336,227)
		_flow_label(evidence,"EVIDÊNCIAS",330,16,TEAL)
		_flow_label(evidence,_d.evidencia,330,16,TEXT)
	_panel(380,53,452,278)
	var v := _scroll(_base,389,59,435,265)
	_flow_label(v,_d.titulo,420,17,TEAL)
	_flow_label(v,_d.cena,420,16)
	for opt in _opcoes:
		var b := _flow_button(v,opt.texto,420,_select_option.bind(opt.id),_escolha==opt.id)
		_option_buttons[opt.id] = b
	# Ordem de alternativas estável durante a tentativa; nenhuma classe aparece.

func _incident_evidence() -> void:
	var visual: Dictionary = _d.get("visual",{})
	var metrics: Array = visual.get("metricas",[])
	for i in range(metrics.size()):
		var x := 22+i*112
		_panel(x,92,106,54)
		_label(_base,String(metrics[i][0]),x+5,94,96,20,13,TEXT)
		_label(_base,String(metrics[i][1]),x+5,116,96,25,15,GOLD)
	var chart: Dictionary = visual.get("grafico",{})
	var vals: Array = chart.get("valores",[])
	_label(_base,String(chart.get("label","Métrica simulada")),22,149,336,22,14,TEAL)
	if vals.size()>1:
		var high := 1.0
		for value in vals:
			high = maxf(high,float(value))
		for i in range(3):
			var grid := ColorRect.new()
			grid.color = LINE.darkened(.5)
			grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_base.add_child(grid)
			_place(grid,22,176+i*24,336,1)
		var line := Line2D.new()
		line.width = 2
		line.default_color = TEAL
		for i in range(vals.size()):
			line.add_point(Vector2(26+328*i/float(vals.size()-1),225-48*float(vals[i])/high))
		_base.add_child(line)
	var ev := _scroll(_base,22,235,336,89)
	_flow_label(ev,"Logs / evidências",326,14,GOLD)
	_flow_label(ev,_d.evidencia,326,14)

func _ai_evidence() -> void:
	var pipeline: Array = _d.get("visual",{}).get("pipeline",[])
	_label(_base,"Fluxo simulado",22,91,336,24,14,TEAL)
	for i in range(pipeline.size()):
		var x := 22+i*84
		_panel(x,120,80,42)
		var l := _label(_base,String(pipeline[i]),x+4,122,72,38,13,TEXT,true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if i<pipeline.size()-1:
			_label(_base,"›",x+76,123,10,36,15,GOLD)
	var ev := _scroll(_base,22,170,336,154)
	_flow_label(ev,"EVIDÊNCIAS",326,14,TEAL)
	_flow_label(ev,_d.evidencia,326,15)

func _select_option(id: String) -> void:
	if _pending:
		return
	_escolha = id
	for key in _option_buttons:
		_button_theme(_option_buttons[key],key==id)
	if is_instance_valid(_confirm):
		_confirm.disabled = false

func _cycle(field: String, values: Array) -> void:
	var idx := values.find(_layout[field])
	_layout[field] = values[(idx+1)%values.size()]
	_render_desafio()

func _set_preview(w: int) -> void:
	_preview_width = w
	_render_desafio()

func _render_layout() -> void:
	_panel(12,53,218,278)
	_label(_base,"Configuração",22,58,195,30,16,TEAL)
	_button(_base,"Mobile: %d col."%_layout.mobile,22,92,198,42,_cycle.bind("mobile",_d.config.mobile_cols))
	_button(_base,"Tablet: %d col."%_layout.desktop,22,141,198,42,_cycle.bind("desktop",_d.config.desktop_cols))
	_button(_base,"Gap: %d px"%_layout.gap,22,190,198,42,_cycle.bind("gap",_d.config.gaps))
	_button(_base,"CTA: %d px"%_layout.altura,22,239,198,42,_cycle.bind("altura",_d.config.button_heights))
	_button(_base,"Reiniciar",22,286,198,42,_reset_layout)
	_panel(240,53,336,278)
	_button(_base,"375 px",251,58,150,42,_set_preview.bind(375),false,_preview_width==375)
	_button(_base,"768 px",410,58,155,42,_set_preview.bind(768),false,_preview_width==768)
	# Representação em escala do viewport: não usa minúsculos CTAs interativos.
	var cols: int = int(_layout.mobile) if _preview_width==375 else int(_layout.desktop)
	var display_w := 310.0
	var scale_ := display_w/_preview_width
	var card_width := (_preview_width-32-(cols-1)*int(_layout.gap))/float(cols)
	var canvas := ColorRect.new()
	canvas.color = Color("#e9e4d5")
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_base.add_child(canvas)
	_place(canvas,253,109,310,210)
	var head := ColorRect.new()
	head.color = Color("#4a3967")
	canvas.add_child(head)
	_place(head,0,0,310,25)
	var cell_w := card_width*scale_
	var cgap := int(_layout.gap)*scale_
	var margin := 16*scale_
	for i in range(4):
		var row := floori(i/float(cols))
		var x := margin+(i%cols)*(cell_w+cgap)
		var y := 31+row*43.0
		var p := ColorRect.new()
		p.color = Color("#bcaad3")
		canvas.add_child(p)
		_place(p,x,y,cell_w,40)
		var cta := ColorRect.new()
		cta.color = Color("#665187")
		p.add_child(cta)
		var h := clampf(int(_layout.altura)*scale_*.55,4,17)
		_place(cta,3,40-h-3,maxf(1,cell_w-6),h)
	_panel(586,53,246,278)
	var v := _scroll(_base,595,59,228,265)
	_flow_label(v,_d.titulo,220,17,TEAL)
	_flow_label(v,_d.cena,220,15)
	_flow_label(v,_d.evidencia,220,14)

func _reset_layout() -> void:
	_layout = {"mobile":_d.config.mobile_cols[0],"desktop":_d.config.desktop_cols[0],"gap":_d.config.gaps[0],"altura":_d.config.button_heights[0]}
	_render_desafio()

func _render_system() -> void:
	_panel(12,53,490,278)
	_label(_base,"Toque origem → destino",22,58,468,28,16,TEAL)
	var nodes: Array = _d.config.nodes
	var locations := {}
	for i in range(nodes.size()):
		locations[nodes[i]] = Vector2(26+(i%3)*154,96+floori(i/3.0)*84)
	for edge in _edges:
		var pair: PackedStringArray = edge.split(">")
		var a: Vector2 = locations[pair[0]]+Vector2(70,24)
		var b: Vector2 = locations[pair[1]]+Vector2(70,24)
		var dir := (b-a).normalized()
		var offset := minf(70.0/maxf(absf(dir.x),0.0001),24.0/maxf(absf(dir.y),0.0001))
		var start := a+dir*(offset+1)
		var end := b-dir*(offset+1)
		var line := Line2D.new()
		line.width = 2
		line.default_color = GOLD
		line.add_point(start)
		line.add_point(end)
		line.add_point(end-dir*8+dir.orthogonal()*4)
		line.add_point(end)
		line.add_point(end-dir*8-dir.orthogonal()*4)
		_base.add_child(line)
	for id in nodes:
		var pos: Vector2 = locations[id]
		_button(_base,id,pos.x,pos.y,140,48,_pick_node.bind(id),false,_from==id)
	_label(_base,"Origem: "+(_from if not _from.is_empty() else "nenhuma"),22,246,468,27,15)
	_button(_base,"Desfazer",22,285,145,42,_undo_edge)
	_button(_base,"Limpar",174,285,145,42,_clear_edges)
	_panel(514,53,318,278)
	var v := _scroll(_base,524,59,300,265)
	_flow_label(v,_d.titulo,288,17,TEAL)
	_flow_label(v,_d.cena,288,15)
	_flow_label(v,_d.evidencia,288,14)
	_flow_label(v,"Conexões (%d)"%_edges.size(),288,15,GOLD)
	for edge in _edges:
		_flow_label(v,edge.replace(">"," → "),288,14)

func _pick_node(id: String) -> void:
	if _from.is_empty():
		_from = id
	elif _from==id:
		_from = ""
	else:
		var edge := _from+">"+id
		if edge in _edges:
			_edges.erase(edge)
		else:
			_edges.append(edge)
		_from = ""
	_render_desafio()

func _undo_edge() -> void:
	if not _edges.is_empty():
		_edges.pop_back()
	_from = ""
	_render_desafio()

func _clear_edges() -> void:
	_edges.clear()
	_from = ""
	_render_desafio()

func _render_qa() -> void:
	_qa_buttons.clear()
	_panel(12,53,372,278)
	var ev := _scroll(_base,22,59,350,265)
	_flow_label(ev,_d.titulo,340,17,TEAL)
	_flow_label(ev,_d.cena,340,15)
	_flow_label(ev,_d.evidencia,340,15)
	_panel(396,53,436,278)
	var v := _scroll(_base,406,59,416,265)
	_qa_counter = _flow_label(v,"Selecionados: %d / %d"%[_cases.size(),int(_d.config.budget)],400,16,GOLD)
	for item in _d.config.cases:
		var on: bool = item.id in _cases
		var b := _flow_button(v,("✓ " if on else "□ ")+String(item.texto),400,_toggle_case.bind(item.id),on)
		b.disabled = not on and _cases.size()>=int(_d.config.budget)
		_qa_buttons[item.id] = b
	_button(_base,"Reiniciar",153,344,150,42,_limpar_cases)

func _toggle_case(id: String) -> void:
	if id in _cases:
		_cases.erase(id)
	elif _cases.size()<int(_d.config.budget):
		_cases.append(id)
	_update_qa()

func _update_qa() -> void:
	_qa_counter.text = "Selecionados: %d / %d"%[_cases.size(),int(_d.config.budget)]
	for item in _d.config.cases:
		var b: Button = _qa_buttons[item.id]
		var on: bool = item.id in _cases
		b.text = ("✓ " if on else "□ ")+String(item.texto)
		_button_theme(b,on)
		b.disabled = not on and _cases.size()>=int(_d.config.budget)
	if is_instance_valid(_confirm):
		_confirm.disabled = _cases.is_empty()

func _limpar_cases() -> void:
	_cases.clear()
	_update_qa()

func _submit() -> void:
	if _pending:
		return
	var data := {}
	match _d.modo:
		"layout": data = _layout.duplicate(true)
		"system": data = {"arestas":_edges.duplicate()}
		"qa": data = {"casos":_cases.duplicate()}
		_: data = {"alternativa":_escolha}
	var result: Dictionary = sessao.confirmar(data)
	if not bool(result.ok):
		_message.text = result.motivo
		_message.show()
		return
	_pending = true
	# Adaptador síncrono ou assíncrono; UI bloqueada até confirmar persistência.
	_result = result
	_screen("pendente","Registrando resultado")
	_label(_base,"Gravando seu resultado…",16,85,812,48,18,TEAL)
	_button(_base,"Tentar gravar novamente",228,344,388,42,_retry_commit)
	confirmar_pedido.emit(result.duplicate(true))

func _retry_commit() -> void:
	if _pending and sessao.estado=="pendente":
		confirmar_pedido.emit(_result.duplicate(true))

## O domínio confirmou e gravou. `resultado` é o canônico (Estudos.aplicar); a UI troca o
## que calculou localmente por ele antes de mostrar.
func confirmar_aplicacao(attempt: String, profile: Dictionary, resultado := {}) -> bool:
	if not sessao.registrar_confirmacao(attempt):
		return false
	perfil = profile.duplicate(true)
	if not resultado.is_empty():
		_result = resultado.duplicate(true)
	_pending = false
	_render_result()
	return true

func _pedir_cancelar() -> void:
	if _pending:
		return
	_dialog = ConfirmationDialog.new()
	_dialog.title = "Sair do desafio?"
	_dialog.dialog_text = "Cancelar esta tentativa? Nenhum XP será concedido."
	_dialog.get_ok_button().text = "Cancelar tentativa"
	_dialog.get_cancel_button().text = "Continuar estudando"
	_base.add_child(_dialog)
	_dialog.confirmed.connect(cancelar_pedido.emit)
	_dialog.popup_centered(Vector2i(440,160))

func confirmar_cancelamento() -> void:
	if sessao.cancelar():
		mostrar_trilhas(area)

func _render_result() -> void:
	_screen("resultado","Resultado")
	var names := {"correta":"Correta","parcial":"Parcialmente correta","errada":"Inadequada ao cenário"}
	var color_: Color = TEAL if _result.classe=="correta" else GOLD if _result.classe=="parcial" else RED
	_panel(12,53,312,278)
	_label(_base,names[_result.classe],22,62,292,45,20,color_,true)
	_label(_base,"+%d XP"%_result.xp,22,115,292,40,22,GOLD)
	_label(_base,"Tempo: %d min"%_result.minutos,22,170,292,30,16)
	_label(_base,"Energia: −%d"%_result.energia,22,206,292,30,16)
	_label(_base,"Habilidade: %d / 100"%_skill(area),22,246,292,30,16,TEAL)
	_label(_base,"Atributos não são alterados aqui.",22,284,292,28,13,TEXT)
	_panel(336,53,496,278)
	var v := _scroll(_base,346,59,474,265)
	_flow_label(v,"Por quê?",464,18,color_)
	_flow_label(v,_result.explicacao,464,16)
	for c in _result.get("checks",[]):
		_flow_label(v,("✓ " if c.ok else "× ")+String(c.texto),464,15,TEAL if c.ok else RED)
	_flow_label(v,"Conceito para revisar",464,16,GOLD)
	_flow_label(v,_d.conceito,464,15)
	var satire := {"correta":"Você resolveu em minutos o que o time discutiu em quatro reuniões.","parcial":"Funciona. Frase que costuma anteceder dívida técnica.","errada":"Na sua máquina funcionava. Produção discorda."}
	_flow_label(v,satire[_result.classe],464,15,TEAL)
	_button(_base,"Voltar ao DevLab",12,344,190,42,mostrar_inicio)
	_button(_base,"Revisar",212,344,140,42,_review)
	var btn := _button(_base,"Próximo desafio",624,344,208,42,_next,true)
	btn.disabled = _next_id().is_empty()

func _next_id() -> String:
	var found := false
	for d in catalogo:
		if found and d.area==area and _allowed(d) and int(perfil.get("energia",0))>=int(DevLabRegras.custo(int(d.faixa)).energia):
			return d.id
		if d.id==_d.id:
			found = true
	return ""

func _next() -> void:
	var id := _next_id()
	if not id.is_empty():
		iniciar_pedido.emit(id)

func _review() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Conceito"
	dialog.dialog_text = _d.conceito
	_base.add_child(dialog)
	dialog.popup_centered(Vector2i(535,160))

func mostrar_historico() -> void:
	_screen("historico","Histórico")
	var v := _scroll(_base,12,53,820,278)
	var history: Dictionary = perfil.get("historico",{})
	if history.is_empty():
		_flow_label(v,"Nenhuma tentativa registrada.",810,17)
	for id in history:
		var d := _find(id)
		var h: Dictionary = history[id]
		_flow_button(v,"%s · %s · %d tentativa(s) · até %d XP" % [String(d.get("titulo",id)),String(h.get("ultima_classe","")),int(h.get("tentativas",0)),int(h.get("melhor_xp",0))],808,mostrar_trilhas.bind(String(d.get("area","front"))))
	_button(_base,"Voltar",12,344,130,42,mostrar_inicio)
