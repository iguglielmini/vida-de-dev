class_name NecessidadesPet
extends RefCounted
## Fonte única dos déficits do pet no save. O motor de cena só espelha estes valores.
## Comida e água da quitinete ficam indisponíveis até existir regra de estoque.

const Motor := preload("res://core/pets_v2/comportamento_pet_v2.gd")
## Decisão pendente: sem inventário, a casa não autoriza consumo autônomo.
const RECURSOS_CASA_DISPONIVEIS := false


static func normalizar(pet: Dictionary) -> Dictionary:
	if pet.is_empty():
		return {}
	var saida := {
		"tipo": str(pet.get("tipo", "")),
		"raca": str(pet.get("raca", "")),
		"nome": str(pet.get("nome", "")),
	}
	var motor = Motor.new()
	if not motor.configurar(saida["raca"], pet):
		return saida
	saida["necessidades"] = motor.necessidades.duplicate()
	return saida


static func avancar(s: GameState, minutos: float, dormindo := false) -> void:
	if s.pet.is_empty() or minutos <= 0.0:
		return
	s.pet = normalizar(s.pet)
	var motor = Motor.new()
	if not motor.configurar(str(s.pet.get("raca", "")), s.pet):
		return
	if dormindo:
		motor.estado = "dormir"
	motor.avancar_tempo_jogo(minutos)
	s.pet["necessidades"] = motor.necessidades.duplicate()


static func gravar(s: GameState, necessidades: Dictionary) -> void:
	if s.pet.is_empty():
		return
	s.pet = normalizar(s.pet)
	var atuais: Dictionary = s.pet.get("necessidades", {})
	for chave in atuais:
		if necessidades.has(chave):
			atuais[chave] = clampf(float(necessidades[chave]), 0.0, 100.0)
	s.pet["necessidades"] = atuais


static func minutos_ate_acordar(minuto_atual: int, minuto_acordar: int) -> int:
	var resto_dia := maxi(0, GameClock.FIM_DIA - minuto_atual)
	var noite := (24 * 60 - GameClock.FIM_DIA) + minuto_acordar
	return resto_dia + noite


static func contexto_casa(reduzir: bool, recursos := RECURSOS_CASA_DISPONIVEIS) -> Dictionary:
	return {
		"comida_disponivel": recursos,
		"agua_disponivel": recursos,
		"pode_andar": not reduzir,
		"pote_embutido": true,
		"rota_comida": false,
		"rota_agua": false,
		"rota_sono": false,
		"pode_dormir": true,
	}
