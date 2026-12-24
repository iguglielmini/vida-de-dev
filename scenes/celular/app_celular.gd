class_name AppCelular
extends Control
## Base dos apps do celular. Cada app monta a interface em montar(), dentro da área
## de conteúdo do painel (536×204, TemaCelularV4.PAINEL_LEGADO), e pode usar "celular" para trocar de app ou avisar.

const LARGURA := 536.0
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


## Logotipo do app no cabeçalho do celular, no lugar do título em texto. null usa o título.
func marca() -> Texture2D:
	return null


## Esc ou voltar dentro do app (por exemplo, do detalhe para a lista).
## Devolve true quando o app tratou; false deixa o celular voltar ao início.
func voltar() -> bool:
	return false
