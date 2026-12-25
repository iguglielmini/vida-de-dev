# Diretórios

```text
core/            Regras puras e dados de partida
autoload/        Settings, SaveSystem, UiTheme, Transicao, Game, Som
ui/              Peças de interface e o paper doll
scenes/          Telas jogáveis e o Character Lab
assets/          PNG renderizados, fontes OFL, WAV de áudio, manifests de personagem
data/            perguntas.json, entrevista.json (rollback) e entrevista_v2/dialogos.json
tools/           Geradores Python e validadores
tests/           test_*.gd e verificar_*.gd
docs/            Esta documentação, inclusive docs/art/production/
referencia/      Prévia e prancha, fora do jogo. Tem .gdignore
_arquivo_local/  ZIP, backup, relatório e temporário. Tem .gdignore
```

`tools/`, `referencia/` e `_arquivo_local/` têm `.gdignore`. `.godot/` é cache local. ZIP novo não fica na raiz.

## core/

| Arquivo | Responsabilidade |
|---|---|
| `game_state.gd` | Dados da partida, schema 16, `migrar` |
| `estudos.gd` | DevLab: acesso, tentativa, aplicação e histórico (ADR 0019) |
| `devlab_regras.gd`, `devlab_sessao.gd` | DevLab: avaliação pura dos sete modos e estado da tentativa na UI |
| `game_clock.gd` | 07:00–23:00; no ritmo normal, 960 s reais por dia |
| `calendario.gd` / `feriados.gd` | Data civil e feriados |
| `simulation.gd` | Nova partida, avançar tempo, dormir |
| `finance.gd` | INSS, CLT, formatação |
| `banco.gd` | Extrato, contas, folhas |
| `catalogo.gd` | Pets, origens, regiões, vagas antigas, chefes, recrutadores |
| `catalogo_pets.gd` | Arte dos pets: id real, chave V2, SpriteFrames, cache e fallback |
| `catalogo_novo_jogo_v2.gd` | Arte, propostas visuais e resolvedor de pose do Novo Jogo V2 |
| `catalogo_moradias_v1.gd` | Manifesto, região, período, mobília, revisão V1.2 e âncoras das moradias |
| `catalogo_caminhada_v3a.gd` | Piloto candidato de caminhada: preset exato, fase e caminhos |
| `catalogo_caminhada_v3b.gd` | Preset exato V3B.1 com barba longa e óculos |
| `catalogo_caminhada.gd` | Resolvedor único V3A/V3B.1, sem trocar aparência |
| `catalogo_porta_v3b.gd` | Batente, sete quadros e altura livre da porta |
| `navegacao_piso_moradia.gd` | Planeja pontos livres no piso. Não desloca o ator |
| `rotina_casa_v3b.gd` | Rotina visual inicial e atividades futuras sem pose |
| `contato_palco_v21b.gd` | Matemática de âncora do piloto de contato. Não desenha. |
| `ancoras_palco_novo_jogo.gd` | Âncoras do palco do Novo Jogo, da arte do estúdio para a vitrine |
| `validacao_novo_jogo.gd` | Nome do dev, nome do pet, origem e região na criação |
| `pets_v2/necessidades_pet.gd` | Déficits do pet no save e contexto da casa |
| `pets_v2/comportamento_pet_v2.gd` | Máquina de estados do pet, sem cena e sem save |
| `pets_v2/motor_rota_pet_v2.gd` | Interpolação entre pontos já validados |
| `aparencia.gd` | Ids de aparência e normalização do save |
| `catalogo_paper.gd` | Caminhos da coleção aprovada |
| `contrato_personagem.gd` | Lê `prova.json` |
| `expressoes.gd` | Rosto a partir de energia, estresse, humor e contexto |
| `processo_seletivo.gd` | Candidatura até entrevista |
| `contratacao.gd` | Proposta, emprego, pagamentos |
| `banco_perguntas.gd` | Lê `data/*.json` |
| `dialogo_entrevista.gd` | Entrevista V2: catálogo de diálogos, validação, sessão, embaralhamento e registro pelo `ProcessoSeletivo` |
| `gerador_vagas.gd` | Feed do Linkadão. Sorteia a empresa no catálogo do Linkadão |
| `catalogo_linkadao.gd` | Lê `data/linkadao/`: empresas, integração, identidade e textos |
| `linkadao.gd` | Oportunidade para a tela, filtros, busca, estado do botão e candidatura pelo `ProcessoSeletivo` |
| `trabalho.gd` | Jornada, sprint, colegas |
| `agenda_trabalho.gd` | Daily |
| `desafios_trabalho.gd` | Minigames por especialidade |
| `transporte.gd` | Deslocamento e garagem |
| `consequencias.gd` | Saúde, pet, PIP, fins de jogo |
| `posto_v1.gd` | Resolvedor do posto de costas: defaults V1 e V2A, e pose V2 modular |

## ui/

`FiguraPersonagem`, `PaperDoll`, `PostoTrabalho` em `posto_trabalho.gd`, `MenuInicialArte` em `menu_inicial_arte.gd`, `ControladorExpressao`, `BonecoDev`, `RetratoDev`, `Vitrine`, `PopupNotificacao` em `popup_notificacao.gd`, `Moradores`, `CompositorPet` em `compositor_pet.gd`, `CompositorMoradia` em `compositor_moradia.gd`, `SombraMoradia` em `sombra_moradia.gd`, `AmbienteTrabalho` em `ambiente_trabalho.gd`, `ComputadorTrabalho`, `ConviteDaily`, `ToastProgresso` em `toast_progresso.gd`, `VideochamadaTrabalho` em `videochamada_trabalho.gd` (adaptador das reuniões do expediente), `VideochamadaV3` em `videochamada_v3/videochamada_v3.gd` (apresentação reutilizável das reuniões; tema da Entrevista V2), `Paleta`, `EfeitoDesligar`, `SomDigitacao` em `som_digitacao.gd`, `CamadaRolante`, `TemaHudV1` em `hud_v1/tema_hud_v1.gd`. O tema vem do autoload `UiTheme`. O Novo Jogo usa o tema local `TemaNovoJogoV2`. A entrevista V2 usa `TemaEntrevistaV2` em `tema_entrevista_v2.gd`, que lê `assets/art/ui/entrevista_v2/`. O celular V3 desenha a home vertical e os apps em paisagem.

## scenes/

`abertura`, `menu/tela_inicial`, `opcoes`, `novo_jogo`, `mudanca`, `casa`, `celular`, `teste/teste_tecnico`, `entrevista`, `trabalho`, `fim_de_jogo`, `dev/character_lab`, `dev/laboratorio_moradias`.
