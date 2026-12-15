class_name Transporte
extends RefCounted
## Valores de jogo em centavos, ajustados ao custo da região; não são tarifas reais.
const MODOS := {
	"onibus": {"nome": "Ônibus", "minutos": 120, "custo": 500, "energia": 5, "preco": 0},
	"app": {"nome": "Carro por app", "minutos": 60, "custo": 3000, "energia": 2, "preco": 0},
	"carro": {"nome": "Carro próprio", "minutos": 45, "custo": 1500, "energia": 3, "preco": 3500000},
	"moto": {"nome": "Moto própria", "minutos": 35, "custo": 700, "energia": 7, "preco": 1200000},
	"bicicleta": {"nome": "Bicicleta", "minutos": 90, "custo": 0, "energia": 25, "preco": 90000},
	"pe": {"nome": "Voltar a pé", "minutos": 180, "custo": 0, "energia": 35, "preco": 0},
}

static func preco(s: GameState, modo: String) -> int:
	return Catalogo.parcela_na_regiao(int(MODOS.get(modo, {}).get("preco", 0)), s.aluguel)

static func proprio(modo: String) -> bool:
	return modo in ["carro", "moto", "bicicleta"]

static func custo(s: GameState, modo: String, volta: bool = false) -> int:
	if not MODOS.has(modo):
		return 0
	# Combustível de ida e volta reservado na saída; ninguém fica preso sem gasolina.
	if proprio(modo) and volta:
		return 0
	return Catalogo.parcela_na_regiao(int(MODOS[modo]["custo"]) * (2 if proprio(modo) else 1), s.aluguel)

static func comprar(s: GameState, modo: String) -> Array[String]:
	if not proprio(modo) or s.veiculos.has(modo) or s.saldo < preco(s, modo):
		return []
	Banco.registrar(s, -preco(s, modo), "Compra · " + str(MODOS[modo]["nome"]), "transporte")
	s.veiculos.append(modo)
	return ["veiculo_comprado", "banco_atualizado"]

static func pode_viajar(s: GameState, modo: String, volta: bool) -> bool:
	if not MODOS.has(modo) or (modo == "pe" and not volta):
		return false
	if proprio(modo) and not s.veiculos.has(modo):
		return false
	if volta:
		var ida := str(s.trabalho.get("jornada", {}).get("transporte", ""))
		if proprio(ida) and modo != ida:
			return false
		if not proprio(ida) and proprio(modo):
			return false # veículo ficou em casa
	return s.saldo >= custo(s, modo, volta)

static func cancela(s: GameState, tentativa: int, volta: bool) -> bool:
	if tentativa > 0:
		return false # o segundo motorista garante a corrida; não há bloqueio infinito
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([s.semente, s.dia, "cancelamento", volta])
	return rng.randf() < 0.25
