# Vida de Dev: guia operacional

Jogo em Godot 4.8 com GDScript. O código, os assets integrados e os testes são a fonte da verdade. Este arquivo é o resumo operacional. O contexto completo para agentes está em `AGENTS.md`. O detalhe está em `docs/`.

## Regra permanente

Sempre que uma funcionalidade for implementada, modificada, removida ou substituída, atualize a documentação correspondente na mesma tarefa.

Nenhuma implementação está concluída se código e documentação divergirem. Ao terminar, confira código, assets integrados, testes executados, documentação, roadmap e pendências. A implementação atual prevalece sobre qualquer texto anterior.

Não documente plano como se estivesse pronto. Asset no disco não significa integração, teste ou aprovação visual.

Pacote novo entra em `_arquivo_local/pacotes/recebidos/` e, depois de integrado, em `_arquivo_local/pacotes/importados/`. Nenhum ZIP fica na raiz. Texto de integração fica em `docs/art/production/`. Prévia fica em `referencia/`. Sprite usado pelo jogo fica em `assets/`. Relatório e temporário ficam em `_arquivo_local/`. Não sobrescreva arte aprovada sem autorização.

## Antes de implementar

Leia o [ADR 0014](docs/decisions/0014-escopo-e-evolucao-do-jogo.md) e confira a versão de destino em [README-RELEASES.md](docs/decisions/README-RELEASES.md). Só entra código de decisão CONFIRMADA, com parâmetros aprovados, na versão aberta. V2 e V3 não começam no MVP. A prioridade visual continua valendo.

## Comandos

```bash
godot --headless --import
godot --headless -s tests/rodar_testes.gd
godot --headless -s tests/verificar_regressoes.gd
python3 tools/validar_paper.py
python3 tools/validar_menu_inicial_v2.py
python3 tools/validar_pets_v2.py
python3 tools/validar_pets_v2_anim.py
python3 tools/validar_pets_v2_completo.py
python3 tools/validar_v21b_piloto.py
python3 tools/validar_novo_jogo_v2.py
python3 tools/validar_moradias_v1.py
python3 tools/validar_moradias_v12.py
python3 tools/validar_caminhada_v3a.py
python3 tools/validar_moradia_v3b.py
python3 tools/validar_digitacao.py
python3 tools/validar_audio.py
python3 tools/validar_celular_v4.py
python3 tools/validar_evolucao_v1.py
godot --headless -s tests/verificar_evolucao.gd
godot --headless -s tests/verificar_videochamada_v3.gd
godot --headless -s tests/verificar_refinamento_visual.gd
```

Capturas com janela: `godot -s tests/verificar_<nome>.gd -- --capturas`. Saída em `/tmp/`.

## Arquitetura

- `core/`: regras puras. Funções estáticas recebem `GameState` e devolvem `Array[String]`. Sem nós, cenas ou autoloads.
- Autoloads: `Settings`, `SaveSystem`, `UiTheme`, `Transicao`, `Game`, `Som`.
- Cenas leem `Game.state` e reagem a `tempo_mudou` e `evento`.
- Personagem completo: `FiguraPersonagem` + `PaperDoll`. `BonecoDev` e `RetratoDev` só cobrem combinação incompleta.
- `ControladorExpressao` lê `CatalogoPaper` com `load()`, não pelo nome global.
- Save em `user://save.json`. `SCHEMA_VERSION` atual: 14. Campo novo exige `to_dict`, `from_dict` e passo em `migrar`.

## Convenções

- Domínio em português. API do Godot em inglês. Indentação com tab. Tipagem estática.
- Dinheiro em centavos (`int`). Formate na interface com `Finance`.
- JSON de save devolve `float`: use `int()`.
- `:=` não infere `Variant`. Divisão inteira gera aviso: use `>> 1`, `int(x / n.0)` ou `@warning_ignore`.
- Em autoload, `load()`, não `preload()`.
- Cores só pela `Paleta`. Estilo pelo tema (`theme_type_variation`).
- Cena nova: raiz em tela cheia, `Fundo`, `Palco` 844×390 centralizado.
- App do celular: no máximo 548×204. Texto longo em `ScrollContainer`. Botões numa barra fixa.

## Restrições

- Toda animação de enfeite respeita `Settings.reduzir_movimento` e tem pose parada.
- Expressão, piscar, fala e respiração não entram no save.
- Não redesenhe PNG aprovado. Não use `scale` para crescer personagem. Não mova a raiz para simular respiração.
- Não invente diálogo, NPC fixo ou fallback que habilite opção sem arquivo.
- O posto de costas preserva os 10 defaults do V1 e do V2A. Fora desses defaults, `PostoV1` resolve a pose V2 da mesma geometria quando cabelo e acessórios têm arquivo. Aparência sem arte continua no fluxo frontal. Não troque a figura por outro preset. Daily, entrevista e o desktop não recebem essa estação no lugar da cena atual. Mobília e compositor continuam os do V1.
- Cabelo longo e cacheado, masculino e feminino, usam `cabelos_frontais_v2/` em toda cena frontal com `FiguraPersonagem`. Não substitua a cabeça aprovada pela prancha de referência.
- Não implemente café. O V2 e os cabelos frontais foram aprovados pelo proprietário em 2026-12-19. A caminhada V3A/V3B.1 é candidata. Não troque a aparência do jogador por um piloto incompatível.
- O menu inicial V2 está integrado como candidato em `scenes/menu/tela_inicial.tscn`. Não declare aceite visual antes da revisão. A arte antiga do parallax fica em `assets/art/abertura/` para rollback.
- Os pets V2 estão integrados como candidato. `CatalogoPets` mapeia a raça real para a arte. O id do peixe no save continua `peixe`. Os PNG antigos ficam em `assets/art/pets/` para rollback. Não declare aceite visual antes da revisão.
- As animações de pets V2 estão integradas como candidato em `assets/art/pets/v2_anim/`. `CompositorPet` anima a casa, a mudança e a prévia do Novo Jogo V2. O rollback estático V2 permanece em `assets/art/pets/v2/`. Não declare aceite visual antes da revisão.
- Os comportamentos autônomos dos pets V2 estão integrados como candidato. `NecessidadesPet` grava os déficits no save (schema 14 em diante; hoje 15). A casa não autoriza comida nem água enquanto não houver regra de estoque. Não declare aceite de gameplay antes da revisão.
- O ADR 0011 está PROPOSTO. Não implemente funcionalidade nova de pet nesta prioridade. Não crie segunda fonte de verdade, atributo paralelo, nem duplique economia, inventário, relógio, save ou `CompositorPet`. Os bônus propostos não existem em `s.stacks`. A prioridade atual é a evolução visual do jogo.
- O Novo Jogo V2.1 é candidato. O contato experimental vale só para o piloto `m_musculoso_alto_moletom` com Pug, Laranja ou peixe. Não use o piloto como substituto das outras geometrias. Não declare aceite visual antes da revisão.
- O popup de validação do Novo Jogo é candidato. `PopupNotificacao` apresenta o erro. `ValidacaoNovoJogo` decide o bloqueio. Sem pet não pede nome do animal. Não declare aceite visual antes da revisão.
- A composição do palco do Novo Jogo é candidata. `AncorasPalcoNovoJogo` posiciona personagem, pet e fumaça a partir da arte do estúdio. Não declare aceite visual antes da revisão.
- As moradias V1 são candidatas. A quitinete jogável usa `CompositorMoradia`. Apartamento e casa ficam no laboratório. Região sem paisagem usa vista neutra. Não use o piloto ilustrado como personagem. Não declare aceite visual antes da revisão.
- A correção V1.1 é candidata. O pet anda com posição lógica contínua. Caixas no piso e potes separados ainda esperam revisão visual.
- A moradia V3B.1 é candidata. A casa jogável anda só nos presets com arte. Altura alta ainda não atravessa a porta.
- A mobília V1.2 é candidata. A quitinete inicial usa cama horizontal e estação em 3/4. Upgrade, apartamento e casa continuam no V1. A chegada espera o personagem e o pet saírem do vão. Não declare aceite visual antes da revisão.
- A introdução de partida nova é candidata. Novo Jogo abre direto a quitinete, e `CinematicaChegada` acompanha a chegada de `Moradores` com relógio parado. `scenes/mudanca` é rollback. Aparência sem caminhada ou sem passagem entra por corte curto. Teste: `godot --headless -s tests/verificar_introducao.gd`.
- O Celular V4 é candidato a aceite em janela real. Telefone retrato fixo à direita e um painel único à esquerda; nada gira para paisagem. `vagas` é Linkadão. `empregos` é Contratos. Overlay em `CanvasLayer`. Linkadão V4 no painel inteiro, candidatura com confirmação e status apenas apresentados (`StatusCandidaturaV4`). V3 só para rollback em `referencia/celular/v3_rollback/`. Pose de contato não entra enquanto `pose_aprovada` for falso. Não declare aceite visual antes da revisão.
- A progressão do lote Evolução V1 é candidata (ADR 0015, schema 15). `Progressao` é a única fonte de XP e pontos; a interface chama `Game.atribuir_ponto`, que só confirma depois de gravar. Distribuição inicial obrigatória depois da chegada (`GateHabilidades`, z 405, abaixo da pausa) e app Evolução na página 2 do celular. `s.stacks` 0–5 segue intacto com os consumidores atuais. Nenhuma fonte de XP e nenhum efeito de atributo estão ligados. Não declare aceite antes da revisão.
- O DevLab V1 (ADR 0019, schema 16) é candidato: notebook da quitinete → `JanelaDevLab` → `DevLab`. Regras e catálogo em `core/estudos.gd`, `core/devlab_regras.gd` e `data/devlab/`. Relógio parado com o DevLab aberto (`Game.MOTIVO_ESTUDO`); só a confirmação consome tempo e energia. Os sete modos são pilotos de estado finito; não finja simulação completa. Não declare aceite antes da revisão.
- A Entrevista V2 é candidata a aceite visual e funcional (ADR 0023). Videochamada em notebook, 7 respostas com delta de −3 a +5, diálogos em `data/entrevista_v2/dialogos.json`, motor `DialogoEntrevista`. Aprovado vira proposta, não contrato. Sem campo novo no save. Rollback em `referencia/entrevista_v2/rollback_v1/`. Não declare aceite antes da revisão.
- A Videochamada V3 das reuniões do expediente é candidata a aceite visual e funcional (ADR 0025). `ui/videochamada_v3/` apresenta; `ui/videochamada_trabalho.gd` adapta as ações de `Trabalho`. Palco inteiro, sem botões globais por trás, relógio parado (`daily` e `Game.MOTIVO_REUNIAO`). O principal aproxima o busto em 2×. Daily e conversa desligam Encerrar. Onboarding e call só usam a resposta de saída existente. Todo colega e o chefe Tito declaram `cabelo` com arte. Teste: `godot --headless -s tests/verificar_videochamada_v3.gd`. Não declare aceite antes da revisão.
- O Kanban do expediente é candidato a aceite visual e funcional (ADR 0025). Cabeçalho com o relógio oficial, indicadores da sprint, daily em faixa própria, três colunas e botões escuros. Teste: `godot --headless -s tests/verificar_refinamento_visual.gd`. Não declare aceite antes da revisão. Lote 4 não começou.
- A HUD e o controle temporal são candidatos (ADR 0024). Normal: 1 hora de jogo em 60 s reais. Pausar fica na HUD. Motivos de pausa ficam em `Game`. Não declare aceite antes da revisão.

## Fluxo

1. Leia `AGENTS.md` e o documento de `docs/` da área.
2. Mude a regra em `core/` com teste em `tests/test_*.gd`.
3. Rode a suíte antes de encerrar.
4. Atualize `docs/`, o roadmap e, se a mudança for visível para quem joga ou para outro agente, `AGENTS.md` e `CLAUDE.md`.
