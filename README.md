# Vida de Dev

Simulador satírico da carreira de quem desenvolve software. Pixel art, português do Brasil, pensado para celular na horizontal. O jogador cria o personagem, escolhe pet, origem e região, muda para uma quitinete e conduz a carreira pelo celular: vagas, teste, entrevista, emprego, contas, transporte e expediente.

A graça está na sátira do processo seletivo e do dia de trabalho. Os nomes de empresa são inventados. A arte dos personagens aprovados é pixel art detalhada, com anatomia adulta estilizada, no canvas 128×256.

## Stack

- Godot 4.8 estável, GDScript, sem C#.
- Renderer `gl_compatibility` no desktop e no mobile.
- Viewport 844×390, stretch `canvas_items`, aspecto `expand`, filtro Nearest.
- Fontes OFL: VT323 e Press Start 2P.
- Versão do projeto em `project.godot`: 0.1.0.
- Save schema 16.

O áudio usa os arquivos autorizados: trilha do título, digitação, clique, erro, vibração, bug e ambiente do expediente. Não há preset de exportação versionado.

No ritmo normal, 1 hora de jogo dura 60 segundos reais. A HUD da casa controla pausa, normal, rápido e muito rápido.

## Requisitos

- Godot 4.8 padrão.
- Python 3, para validar o paper doll e regenerar os bancos de perguntas.
- macOS: `brew install --cask godot` deixa o comando `godot` no PATH.
- Windows: instale o Godot 4.8 e coloque o executável no PATH com o nome `godot`, ou chame o `.exe` pelo caminho completo nos comandos abaixo.

## Abrir o jogo

```bash
godot --path .
```

No editor: Importar, escolher `project.godot`, F5. A primeira abertura importa as imagens e cria `.godot/`, que fica fora do Git. A cena inicial é a abertura.

Exportar para Android ou iOS ainda pede os modelos de exportação e um preset criado no editor. Esse preset não está no repositório.

## Testes

```bash
godot --headless --import
godot --headless -s tests/rodar_testes.gd
godot --headless -s tests/verificar_regressoes.gd
python3 tools/validar_paper.py
python3 tools/validar_caminhada_v3a.py
python3 tools/validar_moradia_v3b.py
python3 tools/validar_moradias_v12.py
```

Em 2026-12-21, depois do Celular V3 candidato: 331 testes de regra, 0 falharam. O baseline imediatamente anterior nesta árvore era 326. `validar_celular_v3.py` conferiu 21 PNGs. O detalhe está em [docs/technical/testing.md](docs/technical/testing.md).

Capturas, com janela:

```bash
godot -s tests/verificar_celular.gd -- --capturas
```

Os PNG saem em `/tmp/`.

## Estrutura

```text
core/       Regras puras. Sem nó e sem autoload
autoload/   Settings, SaveSystem, UiTheme, Transicao, Game, Som
scenes/     Telas
ui/         Paper doll, figura, tema, expediente
assets/     PNG, fontes, WAV de áudio e a coleção de personagem
data/       Perguntas geradas
tools/      Python. Ignorado pelo Godot
tests/      test_*.gd e verificar_*.gd
docs/       Documentação detalhada
```

O mapa completo está em [docs/architecture/directory-structure.md](docs/architecture/directory-structure.md).

## O que já dá para jogar

Criação de personagem, pet, origem e região, com introdução na própria quitinete. Casa com relógio. Celular com Linkadão, mensagens, empregos, banco, agenda, saúde, expediente e garagem. Teste técnico, entrevista, proposta e contratação CLT ou PJ. Expediente com deslocamento, onboarding, daily, sprint e minigames por especialidade. Saúde, PIP, demissão e quatro fins: aposentadoria, burnout, AVC e falência.

Personagem completo usa o paper doll: dois sexos, quatro corpos, três alturas, três roupas, quatro cabelos, barbas, bigode, óculos, nove expressões, piscar, fala e respiração. Longo e cacheado usam a revisão `cabelos_frontais_v2`, aprovada pelo proprietário em 2026-12-19. Combinação sem arquivo continua no desenho antigo. O posto de costas V2 também foi aprovado nessa data. O menu inicial V2 está na tela inicial como candidato visual, ainda sem aceite do proprietário. Os pets V2 estão na criação, na confirmação e na casa como candidato visual, ainda sem aceite do proprietário. As animações e os comportamentos autônomos de pets V2 estão na casa e na mudança como candidato, ainda sem aceite visual nem de gameplay. O Novo Jogo V2.1 está no fluxo de criação como candidato visual, ainda sem aceite do proprietário. O popup de validação da criação e a composição do palco também são candidatos, ainda sem aceite visual. A alimentação e a hidratação autônomas esperam a definição de disponibilidade de recursos. A moradia V3B.1 está na quitinete como candidata: porta modular, chegada e circulação nas aparências com pose. O aceite visual ainda não foi registrado.

A prioridade atual do projeto é visual: identidade, interfaces, cenários, mobília, pixel art, consistência entre personagem, pet e ambiente, animações, transições e experiência em Android e iOS. Novas funcionalidades dos pets ficam adiadas. O ADR 0011 registra o sistema RPG de pets como PROPOSTO. Os bônus sugeridos não existem no catálogo atual de habilidades.

## O que ainda não está no jogo

Freela jogável, startup, contratar pessoas, upgrade de casa e de setup, trilha sonora e sprites de veículo. Também não estão no jogo a compra de ração, o estoque doméstico, os potes, o passeio com cão, a limpeza do aquário, a cama, o brinquedo, os indicadores de necessidade, os balões de pensamento, o painel de decisão e os bônus de RPG dos pets. A pose frontal de programar foi reprovada. O posto de costas aprovado cobre as 72 geometrias quando cabelo e acessórios têm arte. Os 10 defaults do V1 e do V2A continuam nos sprites originais. Cabelo `baguncado`, `cavanhaque` e barba feminina continuam em pé. Mochila, Imóveis, Casa e AbreFácil aparecem desligados no celular.

As versões do produto estão definidas no [ADR 0014](docs/decisions/0014-escopo-e-evolucao-do-jogo.md): V1 é o MVP (atributos, XP, estudo, remoto, minigames, financiamento, moradias, pets), V2 é a rede social satírica do Linkadão e V3 é networking. Atributos, XP, estudo e financiamento novo ainda não estão no jogo. Mapa por versão: [docs/decisions/README-RELEASES.md](docs/decisions/README-RELEASES.md).

O roadmap está em [docs/roadmap/development.md](docs/roadmap/development.md) e [docs/roadmap/art-production.md](docs/roadmap/art-production.md).

## Desenvolvimento

Leia [AGENTS.md](AGENTS.md) antes de mudar regra ou arte. O resumo operacional é [CLAUDE.md](CLAUDE.md). O índice da documentação é [docs/README.md](docs/README.md).

Regra de domínio em `core/`, com teste. Dinheiro em centavos. Campo novo no save sobe `SCHEMA_VERSION`. Não redesenhe PNG aprovado. Toda animação de enfeite respeita reduzir movimento. Ao implementar ou substituir uma funcionalidade, atualize a documentação na mesma tarefa.
