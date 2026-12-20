class_name ContatoPalcoV21B
extends RefCounted
## Funções puras de âncora, para adaptar a Vitrine/PoseContatoNovoJogo existente.
## Não instancia nó, compositor, relógio ou lógica de gameplay.
const DEV_FOOT := Vector2(64, 244)
const PET_FOOT := Vector2(64, 104)
const PET_W := 128

static func cover(view: Rect2, source: Vector2) -> Transform2D:
	var f := maxf(view.size.x / source.x, view.size.y / source.y)
	var origin := view.position + (view.size - source * f) * 0.5
	return Transform2D(Vector2(f, 0), Vector2(0, f), origin)

static func origin_dev(foot: Vector2) -> Vector2:
	return foot - DEV_FOOT

static func crown(point: Vector2, mirrored: bool) -> Vector2:
	return Vector2(PET_W - 1 - point.x if mirrored else point.x, point.y)

## Posiciona uma vez a partir do quadro de contato. Não reposicionar por quadro.
## Mantém o mesmo chão para pet e dev. O erro vertical fica exposto, não mascarado.
static func contact(dev_foot: Vector2, hand: Vector2, head_px: Vector2, mirrored: bool) -> Dictionary:
	var hand_world := origin_dev(dev_foot) + hand
	var h := crown(head_px, mirrored)
	var pet_origin := Vector2(roundf(hand_world.x - h.x), dev_foot.y - PET_FOOT.y)
	var err := hand_world - (pet_origin + h)
	return {"pet_origin":pet_origin, "hand":hand_world, "crown":pet_origin + h, "error":err,
		"within_tolerance":absf(err.x)<=3 and absf(err.y)<=3}

static func contact_error(dev_foot: Vector2, hand: Vector2, pet_origin: Vector2, head_px: Vector2, mirrored: bool) -> Vector2:
	return (origin_dev(dev_foot) + hand) - (pet_origin + crown(head_px, mirrored))

## PaperDoll.montar já aplica deslocamento da altura e respiração às camadas da cabeça.
## Se usar composição original transladada, subtraia esse dy no encaixe do pescoço.
static func head_shift(neck_pose: Vector2, neck_unshifted: Vector2, baked_dy: int) -> Vector2:
	return neck_pose - (neck_unshifted + Vector2(0, baked_dy))

## Aquário: usar UM compositor existente em camada entre corpo e palmas;
## escala uniforme de apresentação; não duplicar peixe como imagem colada + compositor.
static func tank_origin(dev_foot: Vector2, left_hand: Vector2, right_hand: Vector2, tank_scale: float) -> Vector2:
	var support := (left_hand + right_hand) * 0.5
	return origin_dev(dev_foot) + support - PET_FOOT * tank_scale
