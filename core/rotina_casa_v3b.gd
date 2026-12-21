class_name RotinaCasaV3B
extends RefCounted
## Rotina visual inicial da quitinete. Sem economia, save ou benefício.
## Atividade sem pose compatível termina em repouso no ponto válido.

const ATIVIDADES: Array[String] = [
	"janela",
	"observar",
	"mesa",
	"cama",
	"geladeira",
	"circular",
	"descansar",
]

const FUTURAS: Array[String] = [
	"dormir",
	"acordar",
	"sentar",
	"levantar",
	"programar",
	"cafe",
	"geladeira_abrir",
	"cozinhar",
	"comer",
	"beber",
	"celular",
	"carinho_pet",
	"alimentar_pet",
	"aquario",
	"limpar",
]


static func destinos(piso: Rect2) -> Dictionary:
	var y := piso.position.y + piso.size.y * 0.62
	return {
		"janela": Vector2(piso.position.x + 96.0, y),
		"observar": Vector2(piso.position.x + piso.size.x * 0.42, y + 4.0),
		"mesa": Vector2(piso.position.x + 230.0, y - 4.0),
		"cama": Vector2(piso.position.x + 70.0, y + 6.0),
		"geladeira": Vector2(piso.position.x + piso.size.x * 0.72, y - 2.0),
		"circular": Vector2(piso.position.x + piso.size.x * 0.50, y + 8.0),
		"descansar": Vector2(piso.position.x + piso.size.x * 0.38, y + 2.0),
		"porta": Vector2(piso.end.x - 36.0, piso.position.y + 10.0),
		"dentro": Vector2(piso.end.x - 90.0, y),
	}


static func proxima(indice: int) -> String:
	return ATIVIDADES[posmod(indice, ATIVIDADES.size())]


static func pose_disponivel(atividade: String) -> bool:
	return atividade in ["observar", "circular", "descansar", "janela", "mesa", "cama", "geladeira"]
