extends CanvasLayer
## Troca de cena com um fade curto. Com "Reduzir movimento" ligado, troca direto.

const DURACAO := 0.2

var _cortina: ColorRect


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_cortina = ColorRect.new()
	_cortina.color = Paleta.TINTA
	_cortina.modulate.a = 0.0
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_cortina)


func ir_para(caminho: String) -> void:
	get_tree().paused = false
	if Settings.reduzir_movimento:
		get_tree().change_scene_to_file(caminho)
		return
	_cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(_cortina, "modulate:a", 1.0, DURACAO)
	await t.finished
	get_tree().change_scene_to_file(caminho)
	await get_tree().process_frame
	t = create_tween()
	t.tween_property(_cortina, "modulate:a", 0.0, DURACAO)
	await t.finished
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
