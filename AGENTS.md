# Vida de Dev: contexto para agentes

Leia este arquivo antes de mudar o projeto. O código, os PNG integrados e os testes são a fonte da verdade. Se este texto divergir do código, acredite no código e corrija o texto na mesma tarefa.

O detalhe está em `docs/`. Este arquivo existe para uma pessoa, ou um agente, começar sem ler conversas antigas.

## Regra permanente de documentação

Sempre que uma funcionalidade for implementada, modificada, removida ou substituída, atualize a documentação correspondente na mesma tarefa.

Nenhuma implementação está concluída se código e documentação divergirem. Ao terminar, confira:

- código implementado
- assets integrados, não apenas arquivos soltos
- testes executados
- documentação atualizada
- roadmap atualizado
- pendências registradas
- compatibilidade com o comportamento mais recente

Não documente plano como pronto. Não marque uma função como concluída só porque o PNG existe. Separe produção artística, integração, teste automático e aprovação visual.

## Antes de implementar: ADR e versão de destino

As decisões ficam em `docs/decisions/`. Antes de começar qualquer funcionalidade:

1. Leia o [ADR 0014](docs/decisions/0014-escopo-e-evolucao-do-jogo.md) (escopo V1, V2, V3 e governança).
2. Veja a versão de destino em [docs/decisions/README-RELEASES.md](docs/decisions/README-RELEASES.md).
3. Leia o ADR do domínio. Só implemente o que estiver CONFIRMADO, com parâmetros aprovados, numa versão aberta.
4. V2 (rede social) e V3 (networking) não começam no MVP. Não crie campos de save, telas ou dados para elas.
5. Decisão confirmada não é implementação concluída. Registre execução, teste e aceite visual em separado.

V1, V2 e V3 são versões do produto. Pets V2, Novo Jogo V2.1, Moradias V1.2 e Caminhada V3B.1 são revisões internas de asset ou sistema.

## O jogo

Simulador satírico de carreira, pixel art, celular na horizontal, Android e iOS como alvo. O jogador cria o personagem, escolhe pet, origem e região, muda para uma quitinete e usa o celular como menu de vagas, teste, entrevista, trabalho, contas e expediente. Freela e startup estão no backlog, sem versão definida (ADR 0014).

Fins implementados: aposentadoria, burnout, AVC por estresse e falência. Regras em `core/consequencias.gd`.

Textos em português do Brasil, curtos, sem empresas reais. A linha "Na prática" das vagas carrega a sátira. Descrição e requisitos ficam neutros.

## Stack

Godot 4.8, GDScript, sem C#. `project.godot` versão 0.1.0. Viewport 844×390, janela 1688×780, `canvas_items` + `expand`, orientação paisagem, Nearest, `gl_compatibility` no desktop e no mobile. Fontes VT323 e Press Start 2P via `load()` em `UiTheme`.

O áudio usa os arquivos autorizados em `assets/audio/`. `Som` toca trilha do título, ambiente do expediente, clique, erro, vibração e bug. `SomDigitacao` clica nos dois terminais. O clique Mellau (CC BY-NC) não entra. Não há `export_presets.cfg`.

O Celular V4 é candidato a aceite em janela real (o V3 paisagem foi reprovado e ficou só para rollback em `referencia/celular/v3_rollback/`). Smartphone retrato fixo à direita (624,18,190,354), um único painel de app à esquerda (20,18,584,354), home sempre interativa, Esc em camadas (modal → app → painel → celular). IDs intactos: `vagas` é Linkadão, `empregos` é Contratos. Overlay em `CanvasLayer`. Na quitinete o HUD some durante a consulta e volta ao fechar. Pose de contato não entra enquanto `pose_aprovada` for falso. Detalhe em `docs/art/production/celular-v4-integracao.md`.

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
python3 tools/validar_novo_jogo_v2.py
python3 tools/validar_v21b_piloto.py
python3 tools/validar_moradias_v1.py
python3 tools/validar_moradias_v12.py
python3 tools/validar_linkadao.py
python3 tools/validar_digitacao.py
python3 tools/validar_audio.py
python3 tools/validar_celular_v4.py
godot --headless -s tests/verificar_linkadao.gd
godot --headless -s tests/verificar_som_digitacao.gd
godot --headless -s tests/verificar_introducao.gd
python3 tools/validar_caminhada_v3a.py
python3 tools/validar_moradia_v3b.py
```

Capturas com janela: `godot -s tests/verificar_<nome>.gd -- --capturas`, saída em `/tmp/`.

Introdução: `godot -s tests/capturar_introducao.gd` grava os quadros em `_arquivo_local/relatorios_validacao/introducao/` e `python3 tools/montar_gif_introducao.py` monta os GIFs. A introdução de partida nova é a chegada de `Moradores` na quitinete jogável com a camada `CinematicaChegada`. Não volte a usar `scenes/mudanca` nem `quitinete_vazia.png` no fluxo normal. Aparência sem caminhada ou sem passagem entra por corte curto, nunca por caminhada falsa.

Linkadão V4: textos do app em `data/linkadao/textos_v1.json` e frases das candidaturas em `data/linkadao/frases_candidaturas_v4.json`, nunca nos scripts de interface. `StatusCandidaturaV4` só apresenta o estado real. Ver ADR 0013.

Celular V4 com entrada real e geometria contra as molduras: `godot --headless -s tests/verificar_celular_v4_interacao.gd`; com janela, `-- --escala=1 --capturas` e `-- --escala=2 --capturas --gif` gravam em `_arquivo_local/relatorios_validacao/celular_v4_correcao/`. Teste de clique usa evento real de entrada, nunca chamada direta do método.

Entrevista V2 com entrada real: `godot --headless -s tests/verificar_entrevista_v2.gd`; com janela, `-- --escala=1 --capturas` e `-- --escala=2 --capturas --gif` gravam em `_arquivo_local/relatorios_validacao/entrevista_v2/`. Diálogos em `data/entrevista_v2/dialogos.json`, motor `DialogoEntrevista`, nunca texto de diálogo na cena. Fim de entrevista não é contratação: o status vem do domínio. Ver ADR 0023 e `docs/art/production/entrevista-v2-integracao.md`.

Videochamada V3 (reuniões do expediente: daily, onboarding, conversa sobre ausência e call do colega), candidata: `godot --headless -s tests/verificar_videochamada_v3.gd`; com janela, `godot --resolution 844x390 -s tests/verificar_videochamada_v3.gd -- --capturas --gif` (e `1688x780`) gravam em `_arquivo_local/relatorios_validacao/videochamada_v3/<resolução>/`; `python3 tools/montar_gif_videochamada_v3.py` monta os GIFs. `ui/videochamada_v3/` só apresenta; `ui/videochamada_trabalho.gd` monta participantes e Paper Doll e emite as ações de `Trabalho`. O principal usa escala inteira 2×; as câmeras secundárias ficam na escala anterior. Relógio parado pelos motivos `daily` e `reuniao`. Daily e conversa desligam Encerrar e mostram o motivo. Onboarding e call do colega pedem confirmação e só aplicam a resposta de saída que já existe. Colega sem `cabelo` cai no `BonecoDev`: todo colega de `Trabalho.COLEGAS` declara um corte com arte. Tito usa `cabelo: curto`. Ver `docs/art/production/videochamada-v3-integracao.md`.

Kanban do expediente, candidato: `godot --headless -s tests/verificar_refinamento_visual.gd`; com janela, `godot --resolution 844x390 -s tests/verificar_refinamento_visual.gd -- --capturas --gif` (também 1688×780, 1280×720 e 2340×1080) grava em `_arquivo_local/relatorios_validacao/refinamento-visual/<resolução>/`. O quadro usa o relógio oficial, indicadores da sprint, daily em faixa própria e três colunas. Não declare aceite antes da revisão.

Evolução V1 (distribuição inicial e app Evolução): `godot --headless -s tests/verificar_evolucao.gd`; com janela, `godot --resolution 844x390 -s tests/verificar_evolucao.gd -- --capturas` e `--resolution 1688x780` gravam em `_arquivo_local/relatorios_validacao/evolucao_v1/<resolução>/`. GIF: `godot --write-movie _arquivo_local/relatorios_validacao/evolucao_v1/fluxo.avi --fixed-fps 30 --resolution 844x390 -s tests/gravar_evolucao_v1.gd` e `bash tools/video/montar_gif_evolucao_v1.sh` (precisa de ffmpeg). Validador do pacote: `python3 tools/validar_evolucao_v1.py`. Verificadores que abrem a casa precisam concluir a distribuição com `tests/apoio_progressao.gd`.

HUD e controle temporal: `godot --headless -s tests/verificar_hud_relogio.gd`. Capturas: `godot -s tests/capturar_hud_relogio.gd` e `-- --escala=2`. GIF: `python3 tools/montar_gif_hud_relogio.py`. Saída em `_arquivo_local/relatorios_validacao/hud_relogio/`.

Celular V4: `godot -s tests/verificar_linkadao.gd -- --capturas` grava as telas e `godot -s tests/capturar_celular_v4.gd` grava a casa com e sem pet e os quadros do fluxo, tudo em `_arquivo_local/relatorios_validacao/celular_v4/`. `python3 tools/montar_gif_celular_v4.py` monta o GIF. O verificador e a captura do Linkadão V1 e os do Celular V3 ficaram em `referencia/` para rollback.

Resultado da suíte em 2026-12-21, depois do Celular V3 candidato: 331 testes, 0 falharam. O baseline imediatamente anterior nesta árvore era 326. Não reuse o número 331 depois de criar teste. Validador do paper doll: 544 sprites, canvas 128×256, obrigatórios 27/27, saída 0. `python3 tools/validar_pets_v2.py`: 18 PNGs, saída 0. `python3 tools/validar_pets_v2_anim.py`: 183 PNGs, 76 estados, saída 0. `python3 tools/validar_pets_v2_completo.py`: 18 estáticos + 183 animados, 76 estados, 195 entradas, saída 0. `verificar_assets_pets_v2.gd`, `verificar_assets_pets_v2_completo.gd`, `verificar_comportamentos_pets_v2.gd`, `verificar_pets_v2_completo.gd`, `verificar_pets_v2_anim.gd`, `verificar_pets_v2.gd`, `verificar_moradias_v1.gd`, `verificar_moradias_v11.gd` e `verificar_regressoes.gd` passaram. `python3 tools/validar_v21b_piloto.py`: 150 verificações, saída 0. `python3 tools/validar_moradias_v1.py`: 689 verificações, saída 0. `python3 tools/validar_caminhada_v3a.py`: 209 verificações, saída 0. `python3 tools/validar_moradia_v3b.py`: 168 verificações, saída 0. `python3 tools/validar_moradias_v12.py`: 97 verificações, saída 0. `verificar_caminhada_v3a.gd`, `verificar_moradia_v3b.gd` e `verificar_moradias_v12.gd` passaram. O menu inicial V2, os pets V2 estáticos, as animações, os comportamentos autônomos, as moradias V1, a correção V1.1, o piloto de caminhada V3A, a moradia V3B.1, a mobília V1.2 e o Celular V3 estão integrados como candidato. O aceite visual e de gameplay ainda não foi registrado.

## Arquitetura

```mermaid
flowchart LR
  cena[Cena] --> game[Game]
  game --> core[core]
  core --> state[GameState]
  core --> ev[eventos]
  ev --> game
  game --> cena
```

- `core/`: funções estáticas, `GameState` entra, `Array[String]` sai. Sem nó, cena ou autoload.
- Autoloads, nesta ordem: Settings, SaveSystem, UiTheme, Transicao, Game, Som.
- Sinais: `tempo_mudou(state)` e `evento(nome)`.
- Dinheiro em centavos. Formatação só na interface, com `Finance`.
- JSON devolve float. Use `int()`.
- Campo novo: `to_dict`, `from_dict`, passo em `migrar`, `SCHEMA_VERSION` maior. A versão atual é 14.
- Cores só pela `Paleta`. Estilo pelo tema.
- Cena nova: raiz em tela cheia, `Fundo`, `Palco` 844×390 com offsets −422, −195, 422, 195.
- App do celular: no máximo 536×204 (área segura (24,54) do painel V4).

Mapa de arquivos: [docs/architecture/directory-structure.md](docs/architecture/directory-structure.md). Eventos: [docs/architecture/event-flow.md](docs/architecture/event-flow.md). Save: [docs/architecture/persistence.md](docs/architecture/persistence.md).

### Convenções que quebram o parser

Tab. Tipagem estática. `:=` não infere `Variant`. Divisão inteira avisa. Em autoload, `load()`, não `preload()`. Aspas internas em `const` precisam de escape. `class_name` não vê o identificador `Settings`. Procure `/root/Settings` dentro da árvore. `Figura` de teste precisa de `free()`.

## Personagens

`FiguraPersonagem` é o desenho das cenas. Paper doll quando `CatalogoPaper.combinacao_pronta`. Senão, `BonecoDev`. Na criação, a vitrine usa a figura ou, se faltar arquivo, `RetratoDev`.

Contrato vivo: `assets/art/personagem/paper/prova.json`. Canvas 128×256. Pés (64, 244). Camadas blitado em (0, 0), sem escala. Ordem: `cabelo_tras`, `corpo`, `cabeca`, `calca`, `calcado`, `roupa`, `olhos`, `sobrancelhas`, `boca`, `barba`, `bigode`, `cabelo_frente`, `oculos`, `acessorio`. Olhos, sobrancelhas e boca separados não têm arte. A cabeça aprovada já traz o rosto.

Altura desloca só cabeça, cabelos, barba, bigode e óculos: baixo +14, médio 0, alto −14. Corpo, roupa, calça e calçado não se movem.

Coleção integrada: dois sexos, corpos magro, médio, musculoso e gordo, alturas baixa, média e alta, roupas camiseta, moletom e camisa social. São 72 conjuntos. Cabelos raspado, curto, longo e cacheado. Longo e cacheado têm trás e frente. Os quatro cortes longo e cacheado, masculino e feminino, saem de `cabelos_frontais_v2/`. Os PNG antigos em `colecao_aprovada/cabelos/` ficam no disco para rollback. Cabeça, expressão, piscar, fala e respiração continuam os da coleção aprovada. Barba curta e longa já incluem bigode. Bigode independente só no estilo `bigode`. `cavanhaque` não tem arquivo. Óculos nos dois sexos. Camisa xadrez não é peça modular. Polo e blazer não têm conjunto.

Recoloração: `{arquivo}_mapa.png`, verde 0 copia o pixel, outros verdes são sombra. Sem cor escolhida, fica o PNG original. "Pintada" limpa a chave.

NPCs vêm de listas e de `Aparencia.gerar_npc`. Não há um entrevistador único. Cabelo `baguncado` não tem arte de Paper Doll e fica no `BonecoDev`. O chefe Tito usa `cabelo: curto`.

`Aparencia.CAMADAS` e a âncora (64, 120) são do boneco antigo. Não mande no paper doll. `paper/v1/` não é o renderizador.

Detalhe: [docs/art/character-system.md](docs/art/character-system.md), [docs/art/paper-doll.md](docs/art/paper-doll.md).

## Animações

Tudo isto é visual, temporário e fora do save.

- Nove expressões com PNG. Neutro é a cabeça original. As outras trocam só `cabeca`. `core/expressoes.gd` escolhe o id a partir de energia, estresse, humor, fase e evento. Energia abaixo de 30 é cansado. Estresse ≥ 85 é desesperado. Estresse ≥ 80 é irritado.
- Piscar e fala têm relógio próprio. Piscar ganha da fala e a fala retoma. Só quem tem a vez mexe a boca. Entrevista e as conversas do expediente usam isso. Zlack, convite da daily, narração da mudança e a saudação estática de Empregos não mexem a boca. Não existe cena de cliente.
- Respiração troca corpo e roupa no quadro `inspirar`. Calça e calçado ficam. A cabeça sobe 1 px além da altura. A raiz não se move. Não use `scale`.
- `ControladorExpressao` lê o catálogo com `load()`, não pelo nome global, para o reload do editor não quebrar o piscar. Se o método faltar, o intervalo padrão é 2500–5500 ms.
- `reduzir_movimento` mostra expressão atual e corpo base. Pausa e saída da árvore param o processamento.
- O posto de costas consulta três coleções no mesmo resolvedor `PostoV1`. V1 fica em `assets/art/personagem/paper/posto_v1/`: homem médio, moletom, cabelo cacheado; mulher média, camisa social (`camisa` no catálogo, `social` no manifesto), cabelo curto. V2A fica em `assets/art/personagem/paper/posto_v2a/`: oito presets de camiseta, altura média, M/F × magro, médio, musculoso e gordo, cabelo cacheado no homem e curto na mulher. Sem óculos, barba, bigode ou outro acessório. Esses 10 defaults continuam nos ids antigos e nos sprites aprovados. V2 fica em `assets/art/personagem/paper/posto_v2/`: 72 geometrias, M/F × magro, médio, musculoso e gordo × baixo, médio e alto × camiseta, moletom e camisa. Cabelos careca, curto, longo e cacheado. `raspado` vira `careca`. Homem aceita barba curta, longa, bigode e óculos. Mulher aceita óculos. Barba feminina, `cavanhaque` e `baguncado` devolvem vazio. `PostoV1.preset_de` tenta o default legado exato e, se a aparência divergir, a pose V2 da mesma geometria. Não substitua a figura por outro preset e não esconda acessório. A pose de costas não recebe cabeça frontal, piscar, fala nem respiração. Sprite e camada do V2A saem da raiz V2A. Default V2 novo sai de `posto_v2`. Cabelo ou acessório fora do default usa composição modular: `pele_sem_cabeca` sempre em `posto_v2`, roupa no quadro da geometria, cabeça modular, depois barba, bigode e óculos. Mobília sai sempre do V1. Não procure móvel em `posto_v2a` nem em `posto_v2`.
- A estação tem canvas 240×256, escala 1. Personagem 128×256 em (52, 0). Ordem: mesa, monitor, caneca, teclado, mouse, personagem, cadeira. Sprite completo ou camadas, nunca os dois. Digitação: base 180 ms, esquerda 120, base 150, direita 120. Parado e reduzir movimento ficam em base. A pausa congela o relógio. Nada disso entra no save. Não há segundo compositor nem segundo relógio. A altura sentada desloca o tronco em ±7 px, não os ±14 da pose frontal.
- O Character Lab tem o modo optativo Posto. Os botões V1 e V2A continuam como demonstração. Fora desses botões, o laboratório monta a aparência atual. Sem pose válida, mostra o fallback e não troca por outro preset. No expediente, a sala mostra a estação quando `PostoV1.preset_de` reconhece a aparência, a sala está visível e a fase não é daily, justificativa, onboarding, interrupção nem trajeto. Quadro e desafio continuam no desktop. A cobertura aprovada é 72 geometrias.
- O V2 e os cabelos frontais foram aprovados pelo proprietário em 2026-12-19. A pose frontal de programar continua reprovada. ADR 0009. Não implemente café. A caminhada V3A/V3B.1 é candidata. Não troque a aparência do jogador por um piloto incompatível.
- O menu inicial V2 é candidato visual. Não o trate como aprovado. A figura do terraço não substitui `FiguraPersonagem`.
- O Novo Jogo V2.1 é candidato visual em `scenes/novo_jogo/`. Nome do dev e, com pet, nome do pet são obrigatórios. Origem e região também precisam de escolha válida. Bônus de pet na criação são proposta. O palco usa `AncorasPalcoNovoJogo`: sem pet o personagem fica no centro; com pet terrestre o par fica centralizado no mesmo chão. A fumaça nasce na caneca e não segue a figura. O nome do pet fica no painel, abaixo da descrição da raça. O contato experimental entra só no piloto `m_musculoso_alto_moletom` com Pug, Laranja ou peixe. Fora disso, fallback frontal. Sem pose compatível, o aquário não fica no chão do palco. Não declare aceite visual antes da revisão.
- O popup de validação é candidato. `PopupNotificacao` só apresenta o erro. `ValidacaoNovoJogo` decide o bloqueio. Sem pet não pede nome do animal. Ao fechar, o foco volta ao campo inválido. Não declare aceite visual antes da revisão.
- Os pets V2 são candidato visual. `CatalogoPets` resolve a raça. O save continua com `peixe`, não `peixinho`. Sem pet não tem textura. Os PNG antigos em `assets/art/pets/` ficam para rollback. Não declare aceite visual antes da revisão.
- As animações de pets V2 são candidato visual em `assets/art/pets/v2_anim/`. `CompositorPet` usa um `AnimatedSprite2D` por instância e o cache de `SpriteFrames`. Canvas 128×112, âncora (64, 104), Nearest. Cães são desenhados à esquerda e gatos à direita; o compositor espelha sem deslocar o retângulo. Peixe não espelha. `parado` é o PNG V2. A prévia de Novo Jogo V2 usa o mesmo compositor. A casa e a mudança usam o compositor. Sem pet não instancia compositor nem motor. A quitinete não tem pote separado, então comer e beber usam o pote incorporado. Cães e gatos têm `dormir` com dois quadros a 1050 ms. Cuidar do pet dispara carinho; observar o aquário dispara observar. Reduzir movimento congela um quadro significativo e impede o passeio. Não declare aceite visual antes da revisão.
- Os comportamentos autônomos são candidato. `NecessidadesPet` é a fonte única dos déficits em `s.pet.necessidades`. O relógio do jogo cresce os déficits; o quadro da cena só decide e desloca. `ComportamentoPetV2` avalia beber, comer, latir ou miar, dormir, passear e descansar. Cães e gatos andam na faixa `area_passeio`. O peixe nada no aquário. A casa ainda não tem estoque de comida nem de água: o consumo autônomo fica bloqueado até o proprietário definir a regra. Não invente inventário paralelo. Não declare aceite de gameplay antes da revisão.
- O ADR 0011 está PROPOSTO. Não implemente cuidado, recurso, bônus, balão ou comportamento novo de pet sem tarefa explícita. Não crie segunda fonte de verdade, segundo compositor, atributo paralelo, nem economia, inventário, relógio ou save paralelos. Os bônus propostos não existem no catálogo real de stacks. A prioridade atual é visual: identidade, interfaces, cenários, mobília, pixel art, consistência, animação, transição e experiência em Android e iOS.
- As moradias V1 são candidatas. `CatalogoMoradiasV1` e `CompositorMoradia` montam paisagem, estrutura, mobília e iluminação. A quitinete jogável usa essa composição. Apartamento e casa ficam em `scenes/dev/laboratorio_moradias.tscn`. Região sem arte mostra vista neutra. O piloto ilustrado não substitui `FiguraPersonagem`. A introdução de partida nova roda na quitinete jogável; `scenes/mudanca` é rollback. Sem compra e sem campo novo no save. Não declare aceite visual antes da revisão.
- A correção V1.1 também é candidata. `Moradores` guarda o pé do pet em ponto flutuante e arredonda só o sprite. As caixas da quitinete apoiam no piso, à frente da geladeira, fora da porta. Os potes ficam lado a lado. Não declare aceite visual antes da revisão.
- A moradia V3B.1 é candidata. A porta usa batente e sete quadros. A casa jogável anda nos presets V3A e no preset V3B.1 com barba longa e óculos. `CatalogoCaminhada` recusa aparência divergente e não troca a figura. Altura alta ainda não atravessa a porta. A chegada não entra no save. A chegada espera o personagem no interior e o pet em `pe_pet` antes de fechar a porta. As outras 70 geometrias esperam produção. Não declare aceite visual antes da revisão.
- A mobília V1.2 é candidata. Na quitinete inicial, `CatalogoMoradiasV1` resolve cama, mesa, cadeira, notebook e caneca para `objetos_revisao_v12/`. Os IDs do catálogo permanecem. Notebook e caneca acompanham a mesa. Upgrade, apartamento e casa continuam no V1. Os PNG antigos ficam para rollback. A navegação da porta usa amostragem densa. Não declare aceite visual antes da revisão.
- A HUD e o controle temporal são candidatos (ADR 0024). `Game` concentra velocidades e motivos de pausa. Pausa manual abre o modal; pausa automática congela o relógio sem esse modal. A velocidade fica em `Settings`, fora do save. Não declare aceite antes da revisão. Teste: `godot --headless -s tests/verificar_hud_relogio.gd`.

[docs/art/animations.md](docs/art/animations.md)

## Arte

Produção externa, em ZIP com manifesto e texto de integração. O agente importa, aponta caminho, compõe, testa e captura. Não redesenha PNG aprovado. Não substitui arte por geometria. Opção sem arquivo não é habilitada. Não sobrescreva arte aprovada sem autorização.

Entrega nova:

- ZIP entra em `_arquivo_local/pacotes/recebidos/`. Depois de integrado, vai para `_arquivo_local/pacotes/importados/`. Nenhum ZIP fica solto na raiz.
- O texto de integração fica em `docs/art/production/`. Não duplique o que `docs/art/` já descreve como comportamento atual.
- Prévia, prancha, GIF e comparação ficam em `referencia/`. Sprite renderizado fica em `assets/`.
- Relatório de validação e captura temporária ficam em `_arquivo_local/`, não na raiz.
- A mesma tarefa atualiza a documentação do que passou a valer no jogo.

Importação de PNG novo: sem compressão destrutiva, sem mipmap, `fix_alpha_border=false`. O padrão do Godot vem ao contrário. Corrija os `.import` e reimporte.

Pipeline: [docs/art/asset-pipeline.md](docs/art/asset-pipeline.md).

## Regras que já estão no código

Não copie números de memória. Os valores abaixo foram lidos do código nesta auditoria. Se for mudar um número, mude o teste junto.

- Dia jogável 07:00–23:00. No ritmo normal, 960 segundos reais (1 hora = 60 s). Rápido 1,5×. Muito rápido 3×. Dia 1 é segunda.
- Aluguel a cada 30 dias.
- CLT: 40% no dia 15 e o restante no dia 30. PJ: dia 10 ou quinto dia útil, conforme o contrato. Primeiro mês proporcional. Contas só são pagas à mão.
- Teste: júnior 5 perguntas e 60%, pleno 8 e 75%, sênior 10 e 90%. Prazo até 23:00 do terceiro dia. Bloqueio de 30 dias. Ghosting vira "sem resposta" em 10 dias.
- Entrevista às 10h do próximo dia útil. Link abre 15 minutos antes e fecha 1 hora depois. Impressão inicial 50. Faculdade soma 5. Remarcar tira 10. Nervoso 25, ou 50 se cansado. Nervoso ≥ 80 tira 10. Mínimos 55, 65 e 75. Entrevista V2: 7 respostas, delta de −3 a +5 somado 1:1, nervoso derivado do delta (≤ 0 soma 8, 1–3 soma 2, 4–5 tira 4). A chamada gasta 60 minutos.
- Proposta vence às 23:00 do terceiro dia. Aceitar não fecha os outros processos. Aceitar outra proposta encerra o emprego atual.
- Daily: 45 minutos depois da entrada, janela de 30, duração de 15 minutos de jogo ao concluir. Adiar gasta 5 minutos, uma vez por daily. Não participar tira 3 de confiança. Falta tira 6 de confiança uma vez.
- Bloco de trabalho precisa de 90 minutos livres. Sem hora extra. O relógio para às 23:00.
- Transporte, minutos: ônibus 120, app 60, carro 45, moto 35, bicicleta 90, volta a pé 180. Cancelamento do app: 25% na primeira tentativa do trecho.
- Habilidades 0–5. O trabalho não sobe mais stack. N5 de dados libera a Claudete.
- Progressão (ADR 0015, candidato Evolução V1): `GameState.progressao`, schema 15. Nível 1–100, XP para o próximo = nível × 100, limiar 50×L×(L−1), máximo 495.000. Oito atributos 1–100 começando em 1. Origem: Faculdade nível 5 e 10 livres, Bootcamp 2 e 4, Autodidata 1 e 4. Cada nível dá 1 técnico (só hard skills) e 1 livre. Ponto permanente, sem respec. Save do schema 14 entra no nível da origem, 0 pontos, sem distribuição inicial. O expediente concede 50 XP por ponto de atividade concluída. Distribuição inicial pendente bloqueia o trabalho. Linkadão, teste técnico e entrevistas ainda leem `s.stacks`.
- DevLab (ADR 0019, candidato): estudos fora do expediente pelo notebook da quitinete. `GameState.estudos`, schema 16. Motor puro em `core/devlab_regras.gd` e `core/devlab_sessao.gd`, domínio em `core/estudos.gd`, UI em `ui/devlab/`. Catálogo versionado `data/devlab/catalogo.json` (ids estáveis; mudar o exercício exige id novo). XP só por `Progressao.conceder_xp` com evento `estudo:<tentativa>`; repetir paga só a diferença para o melhor XP do id; revisar não paga. A UI nunca decide XP nem custo: `Game.estudo_confirmar` reavalia a submission, grava ou desfaz e só então avança o relógio. Estudo não gera bug, não mexe em confiança nem em stacks.
- Aposentadoria: saldo de 120 aluguéis, sem dívida e sem conta vencida, pela ação de aposentar. Burnout e AVC exigem 3 dias nos limiares de `Consequencias`.

Gameplay: [docs/gameplay/overview.md](docs/gameplay/overview.md).

## O que não fazer

- Não altere regra, pixel, save ou arquitetura numa tarefa que só pede documentação.
- Não invente diálogo, app ou final.
- Não apague `BonecoDev`, `RetratoDev` nem `paper/v1/` sem uma tarefa que migre os casos incompletos.
- Não trate `quitinete.png` e `quitinete_noite.png` como a casa atual. A cena não os usa. O rollback da quitinete pintada é `quitinete_vazia.png`.
- O V2 e os cabelos frontais estão aprovados. Os 10 defaults do V1 e do V2A continuam nos sprites originais. Não apague o rollback em `colecao_aprovada/cabelos/`.
- Não implemente funcionalidade nova de pet enquanto a prioridade visual estiver vigente. O ADR 0011 é proposta, não regra aprovada. Não invente Networking, Foco ou outro atributo fora de `s.stacks` e dos oito de `progressao`. Não escreva em `progressao` fora de `Progressao` e de `Game.atribuir_ponto`/`comecar_carreira`/`conceder_xp`. A fonte de XP do trabalho (50 por ponto) está no ADR 0025. Não ligue efeito novo de atributo em Linkadão, teste ou entrevista sem ADR aprovado.

## Pendências

[docs/roadmap/known-issues.md](docs/roadmap/known-issues.md) e [docs/roadmap/technical-debt.md](docs/roadmap/technical-debt.md).

Decisões: [docs/decisions/README.md](docs/decisions/README.md).

## Fluxo ao acabar uma tarefa

1. Rode a suíte se mexeu em `core/`, save, personagem ou cena.
2. Rode `validar_paper.py` se mexeu em PNG ou manifesto.
3. Atualize o documento da área e, se o comportamento mudou para quem joga ou para o próximo agente, este arquivo.
4. Não faça commit a menos que a tarefa peça.
