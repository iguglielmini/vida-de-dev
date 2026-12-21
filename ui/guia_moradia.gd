extends Control
## Overlay de âncoras e circulação preliminar. Não é colisão de runtime.

var moradia := "quitinete"
var layout: Dictionary = {}
var ancoras := true
var circulacao := true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _draw() -> void:
	if circulacao:
		var piso := CatalogoMoradiasV1.piso_palco(moradia)
		if piso.size() >= 3:
			draw_colored_polygon(piso, Color(Paleta.VERDE, 0.18))
			var fechado := piso.duplicate()
			fechado.append(piso[0])
			draw_polyline(fechado, Paleta.VERDE, 1.0)
		var faixa := CatalogoMoradiasV1.area_passeio(moradia)
		draw_rect(faixa, Color(Paleta.AMARELO, 0.22), true)
		draw_rect(faixa, Paleta.AMARELO, false, 1.0)
	if not ancoras:
		return
	for peca in CatalogoMoradiasV1.pecas(moradia, layout):
		var area := CatalogoMoradiasV1.area_interacao(peca)
		draw_rect(area, Color(Paleta.AZUL_FOCO, 0.18), true)
		draw_rect(area, Paleta.AZUL_FOCO, false, 1.0)
		var pe := CatalogoMoradiasV1.para_palco(peca["pe_fonte"])
		draw_circle(pe, 2.0, Paleta.ROSA)
	var pe_dev := CatalogoMoradiasV1.pe_personagem(moradia)
	draw_circle(pe_dev, 3.0, Paleta.AMARELO)
	var pe_pet := CatalogoMoradiasV1.pe_pet(moradia)
	draw_circle(pe_pet, 3.0, Paleta.VERDE)
