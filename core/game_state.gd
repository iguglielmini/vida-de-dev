class_name GameState
extends RefCounted
## Estado completo de uma partida. Só guarda dados: as regras ficam em Simulation.
## Dinheiro sempre em centavos (int), para não ter erro de arredondamento.

const SCHEMA_VERSION := 1
const DIAS_ENTRE_ALUGUEIS := 30

var nome: String = "Dev"
var regiao: String = "PB"

var dia: int = 1                       # dia 1 é uma segunda-feira
var minuto: int = GameClock.INICIO_DIA # minuto do dia (0 a 1439)

var saldo: int = 120000                # R$ 1.200,00
var aluguel: int = 65000               # R$ 650,00
var proximo_aluguel: int = DIAS_ENTRE_ALUGUEIS

var energia: int = 100
var humor: int = 70
var estresse: int = 10

var dias_de_trabalho: Array[int] = [1, 2, 3, 4, 5] # 1 = segunda ... 7 = domingo


func to_dict() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"nome": nome,
		"regiao": regiao,
		"dia": dia,
		"minuto": minuto,
		"saldo": saldo,
		"aluguel": aluguel,
		"proximo_aluguel": proximo_aluguel,
		"energia": energia,
		"humor": humor,
		"estresse": estresse,
		"dias_de_trabalho": dias_de_trabalho.duplicate(),
	}


## Cria um estado a partir do save. O JSON devolve números como float, por isso os int().
static func from_dict(dados: Dictionary) -> GameState:
	var d := migrar(dados)
	var s := GameState.new()
	s.nome = str(d.get("nome", s.nome))
	s.regiao = str(d.get("regiao", s.regiao))
	s.dia = int(d.get("dia", s.dia))
	s.minuto = int(d.get("minuto", s.minuto))
	s.saldo = int(d.get("saldo", s.saldo))
	s.aluguel = int(d.get("aluguel", s.aluguel))
	s.proximo_aluguel = int(d.get("proximo_aluguel", s.proximo_aluguel))
	s.energia = int(d.get("energia", s.energia))
	s.humor = int(d.get("humor", s.humor))
	s.estresse = int(d.get("estresse", s.estresse))
	var dias: Array = d.get("dias_de_trabalho", [1, 2, 3, 4, 5])
	s.dias_de_trabalho.assign(dias.map(func(x): return int(x)))
	return s


## Atualiza saves antigos para o formato atual. Cada versão nova ganha um passo aqui.
static func migrar(dados: Dictionary) -> Dictionary:
	var d := dados.duplicate(true)
	var versao := int(d.get("schema_version", 1))
	# Exemplo para o futuro:
	# if versao < 2:
	#     d["pet"] = {}
	#     versao = 2
	d["schema_version"] = versao
	return d
