# Diretórios

```text
core/           Regras puras e dados de partida
autoload/       Settings, SaveSystem, UiTheme, Transicao, Game
ui/             Peças de interface e o paper doll
scenes/         Telas jogáveis e o Character Lab
assets/         PNG, fontes OFL, manifests de personagem
data/           perguntas.json e entrevista.json
tools/          Geradores Python e validar_paper.py
tests/          test_*.gd e verificar_*.gd
docs/           Esta documentação
referencia/     Material de apoio, fora do jogo
```

`tools/` tem `.gdignore` para o Godot não importar Python. `.godot/` é cache local e não entra no Git.

## core/

| Arquivo | Responsabilidade |
|---|---|
| `game_state.gd` | Dados da partida, schema 13, `migrar` |
| `game_clock.gd` | 07:00–23:00, 300 s reais por dia |
| `calendario.gd` / `feriados.gd` | Data civil e feriados |
| `simulation.gd` | Nova partida, avançar tempo, dormir |
| `finance.gd` | INSS, CLT, formatação |
| `banco.gd` | Extrato, contas, folhas |
| `catalogo.gd` | Pets, origens, regiões, vagas antigas, chefes, recrutadores |
| `aparencia.gd` | Ids de aparência e normalização do save |
| `catalogo_paper.gd` | Caminhos da coleção aprovada |
| `contrato_personagem.gd` | Lê `prova.json` |
| `expressoes.gd` | Rosto a partir de energia, estresse, humor e contexto |
| `processo_seletivo.gd` | Candidatura até entrevista |
| `contratacao.gd` | Proposta, emprego, pagamentos |
| `banco_perguntas.gd` | Lê `data/*.json` |
| `gerador_vagas.gd` | Feed do Linkadão |
| `trabalho.gd` | Jornada, sprint, colegas |
| `agenda_trabalho.gd` | Daily |
| `desafios_trabalho.gd` | Minigames por especialidade |
| `transporte.gd` | Deslocamento e garagem |
| `consequencias.gd` | Saúde, pet, PIP, fins de jogo |

## ui/

`FiguraPersonagem`, `PaperDoll`, `ControladorExpressao`, `BonecoDev`, `RetratoDev`, `Vitrine`, `Moradores`, `AmbienteTrabalho` em `ambiente_trabalho.gd`, `ComputadorTrabalho`, `ConviteDaily`, `Paleta`, `EfeitoDesligar`, `CamadaRolante`. O tema vem do autoload `UiTheme`.

## scenes/

`abertura`, `menu/tela_inicial`, `opcoes`, `novo_jogo`, `mudanca`, `casa`, `celular`, `teste/teste_tecnico`, `entrevista`, `trabalho`, `fim_de_jogo`, `dev/character_lab`.
