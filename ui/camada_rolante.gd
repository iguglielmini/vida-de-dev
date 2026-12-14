class_name CamadaRolante
extends Control
## Camada de fundo que rola para a esquerda e repete sem emenda (parallax da cidade).
## Fica parada quando o jogador liga "Reduzir movimento".

@export var textura: Texture2D:
	set(valor):
		textura = valor
		queue_redraw()
## Pixels por segundo. A cidade de longe anda mais devagar que a de perto.
@export var velocidade := 10.0

var _deslocamento := 0.0


func _process(delta: float) -> void:
	if textura == null or Settings.reduzir_movimento:
		return
	_deslocamento = fposmod(_deslocamento + velocidade * delta, float(textura.get_width()))
	queue_redraw()


func _draw() -> void:
	if textura == null:
		return
	var x := -roundf(_deslocamento)
	draw_texture(textura, Vector2(x, 0))
	draw_texture(textura, Vector2(x + textura.get_width(), 0))
