class_name AppCelular
extends Control
## Base dos apps do celular. Cada app monta a interface em montar(), dentro da área
## de conteúdo da tela (548×204), e pode usar "celular" para trocar de app ou avisar.

const LARGURA := 548.0
const ALTURA := 204.0

var celular: Celular


func _ready() -> void:
	size = Vector2(LARGURA, ALTURA)
	montar()


## Nome no topo da tela, em amarelo.
func titulo() -> String:
	return ""


## Texto curto à direita do título, em verde.
func subtitulo() -> String:
	return ""


func montar() -> void:
	pass


func primeiro_foco() -> Control:
	return null
