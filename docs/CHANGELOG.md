# Registro

## 2026-12-24 — DevLab V1 candidato (estudos)

[ADR 0019](decisions/v1/0019-estudo-e-banco-de-questoes.md). Save schema 16 (`GameState.estudos`), com migração do 15 sem XP retroativo.

- Acesso pelo notebook da quitinete, só fora do expediente. Relógio parado com o DevLab aberto.
- App **Estudos** do celular (antes "em breve") abre o mesmo DevLab: guarda o celular e a casa abre a janela; bloqueado, mostra o motivo na home. `test_celular_v4` e `verificar_celular_v4_interacao` deixaram de tratar Estudos como planejado (mudança de regra, não regressão).
- Motor puro do pacote (`core/devlab_regras.gd`, `core/devlab_sessao.gd`), domínio `core/estudos.gd`, UI `ui/devlab/devlab.gd` e adaptador `ui/devlab/janela_devlab.gd`. Catálogo piloto de 25 desafios em `data/devlab/catalogo.json`.
- Tabela aprovada: 20–60 min, 5–13 de energia, 15–55 XP na correta, metade na parcial; repetir paga só a diferença para o melhor XP. Save com falha desfaz e permite retentar com o mesmo id.
- Pranchas de direção em `referencia/devlab_v1/`. Ícones da Evolução V1 reaproveitados (hashes idênticos, sem cópia).
- Testes: `tests/test_estudos.gd` e `tests/verificar_devlab_jogo.gd` (novos). Testes que travavam o schema em 15 passaram a 16 por decisão aprovada.

## 2026-12-24 — Refinamento visual e funcional: Kanban e Videochamada V3

[ADR 0025](decisions/v1/0025-expediente-v2.md). Sem schema novo. Sem mudança de XP, Fibonacci, bugs, confiança, pontualidade ou expediente. Status: **CANDIDATA A ACEITE VISUAL/FUNCIONAL**. Lote 4 não começou.

- Videochamada V3: o participante principal aproxima rosto, ombros e busto (escala inteira 2×); câmeras secundárias ficam na escala anterior. Cenário com contraste um pouco maior, sem tingir a figura. Daily e conversa obrigatórias desligam Encerrar e mostram o motivo; onboarding e call do colega mantêm a confirmação e a resposta de saída.
- Tito passou de `cabelo: baguncado` para `curto`, com as outras chaves do cadastro. Chefes, colegas e recrutadores do catálogo de reunião ficam no Paper Doll.
- Quadro do expediente virou Kanban: cabeçalho único com o relógio oficial, indicadores da sprint, daily em faixa própria, três colunas com rolagem independente e botões escuros. Aviso do Zlack fica numa linha própria, sem cobrir cards nem rodapé. A faixa do toast de XP/nível do lote 3 permanece.
- Sprint nova continua com 21 pontos. A diferença 30 versus 32 aparece só em sprint legada de 30 tarefas de 1 ponto depois de um parcial, que abre bug de 2 pontos de retrabalho. Os valores não foram alterados.
- Testes: `tests/test_refinamento_visual.gd` e `tests/verificar_refinamento_visual.gd`. Capturas e GIF em `_arquivo_local/relatorios_validacao/refinamento-visual/`.

## 2026-12-24 — Videochamada V3: reuniões do expediente candidatas

[ADR 0025](decisions/v1/0025-expediente-v2.md), seção Videochamada V3. Integração em [videochamada-v3-integracao.md](art/production/videochamada-v3-integracao.md). Sem schema novo. Status: candidata a aceite visual e funcional.

- Componente de apresentação `ui/videochamada_v3/` (cabeçalho único, câmeras à esquerda, fala e alternativas à direita, rodapé com microfone, câmera e encerrar), no tema e nas molduras da Entrevista V2. `ui/videochamada_trabalho.gd` virou o adaptador das regras existentes.
- Reunião em tela cheia do palco: sem título e HUD repetidos, sem Voltar à casa, Celular, Pausar e Salvar por trás; celular aberto fica escondido e inativo até a reunião acabar.
- Legendas numa faixa de 22 px, uma linha, nome sempre inteiro; cargo só quando cabe.
- Beto e Caio (colegas) caíam no `BonecoDev` por falta de `cabelo` no cadastro; receberam `curto`.
- Relógio parado também no onboarding, na conversa e na call (`Game.MOTIVO_REUNIAO`). Encerrar pede confirmação e só aplica a resposta de saída que já existe.
- Testes: `tests/test_videochamada_v3.gd` e `tests/verificar_videochamada_v3.gd` (novos); `tests/verificar_expediente_lote3.gd` com caminhos de nós atualizados. Capturas e GIFs em `_arquivo_local/relatorios_validacao/videochamada_v3/` (`tools/montar_gif_videochamada_v3.py`).

## 2026-12-24 — Expediente V2, lote 3: daily, reuniões e XP candidatos

[ADR 0025](decisions/v1/0025-expediente-v2.md) e revisão no [0015](decisions/v1/0015-progressao-origens-e-atributos.md). Sem schema novo.

- Fim do +1 stack a cada 3 entregas. Stacks antigas preservadas; poderes do minigame leem o maior entre stack e atributo ÷ 20.
- 50 XP por ponto de atividade concluída, uma vez por card; bug e trabalho antigo não pagam. Toast de XP e de nível na área segura central (`ui/toast_progresso.gd`).
- Daily: ações longas param na chamada, relógio parado durante a reunião, convite com empresa e participantes, opção "Não participar", minigame preservado.
- Onboarding, daily, ausência e call do colega como videochamada no estilo da Entrevista V2 (`ui/videochamada_trabalho.gd`).
- Ajustes após a revisão: Adiar 5 min só uma vez por daily; saldo da ação interrompida retoma depois da daily; resultado, bug e XP uma vez após save/load; distribuição inicial pendente bloqueia o expediente; adaptadores Mobile→Front-end e Dados→IA documentados, sem conversão.
- Testes: `tests/test_expediente_lote3.gd` e `tests/verificar_expediente_lote3.gd` (novos); `test_desafios_trabalho`, `test_agenda_trabalho`, `verificar_posto_v1` e `verificar_posto_v2a` ajustados.

## 2026-12-24 — Expediente V2, lote 2: quadro de sprint candidato

[ADR 0025](decisions/v1/0025-expediente-v2.md). Sem mudança de schema (15); sprint antiga é convertida ao abrir.

- Sprint de 10 dias úteis com features e atividades em pontos Fibonacci (`core/quadro_sprint.gd`). A soma das atividades fecha a pontuação da feature.
- Um desafio decide o card: correta conclui; parcial conclui e abre bug de 2 pontos; errada não conclui e abre bug de 10 pontos. Mesma regra no card de bug. Retrabalho somado à parte.
- 45 desafios novos por stack e senioridade (`data/expediente_v2/desafios.json`); cards pares mantêm os minigames visuais antigos.
- Quadro do desktop redesenhado: cabeçalho com empresa, sprint, feature, prazo, daily e nível; colunas com soma de pontos e rolagem própria; indicadores no rodapé.
- Testes: `tests/test_sprint_v2.gd` (novo) e `tests/verificar_quadro_sprint.gd` (novo). `test_trabalho`, `test_desafios_trabalho` e `verificar_desktop` atualizados para a regra aprovada (correta conclui sem revisão).

## 2026-12-24 — Expediente V2, lote 1: pontualidade candidata

[ADR 0025](decisions/v1/0025-expediente-v2.md). Sem mudança de save (schema 15).

- Causa raiz: o relógio voltava a andar ao abrir o celular e ao entrar na cena do expediente, e o remoto só podia iniciar no minuto exato; a navegação virava atraso.
- Janela de entrada de 30 minutos de jogo (`Trabalho.JANELA_ENTRADA`). Entrar na janela ou às 09:00 em ponto é pontual. Minuto efetivo registrado em `jornada.entrada_minuto`, uma vez.
- Decisão de entrada congela o relógio em qualquer cena (`Trabalho.decisao_entrada_pendente`, sincronizada pela pausa automática `expediente` em `Game`). Modal global com Iniciar/Ir para o trabalho e "Agora não".
- Remoto sem deslocamento; presencial mantém o aviso com 120 minutos e o atraso real do trajeto.
- Testes: `tests/test_pontualidade.gd` e `tests/verificar_pontualidade.gd` (três velocidades). `verificar_hud_relogio` passou a esperar o aviso remoto às 08:30.

## 2026-12-24 — HUD V1.1: redesign candidato

A HUD da casa da primeira versão foi reprovada (molduras exageradas, componentes desproporcionais, indicadores cortados). Redesign pela especificação do proprietário, registrado no [ADR 0024](decisions/v1/0024-hud-e-controle-temporal.md#revisão-2026-12-24--hud-v11-redesign-visual). Sem mudança no relógio, na pausa, nas velocidades ou no save (schema 15).

- Painéis leves (fundo azul-escuro, borda roxa de 1 px), sem a moldura do celular. Margens de 8 a 10 px.
- Relógio 200×58: dia/noite, hora em dourado e data compacta com ano numa linha; Pausa, Normal, Rápido e Máximo na outra, só o ativo em dourado.
- Indicadores 215×58: saldo verde à direita (encolhe até 14 px antes de cortar); energia, humor e estresse lado a lado com percentual e minibarra.
- Rodapé: Celular, Dormir e Trabalhar com ícones de 16 px e 30 px de altura; selo dourado de mensagens no Celular no lugar de "Celular (n)" e da tremida.
- `GameClock.formatar_data_compacta`, `TemaHudV1.painel_hud`/`aplicar_botao_tempo`/`aplicar_botao_rodape`/`aplicar_minibarra`, ícones `celular.png` e `trabalhar.png`.
- Teste novo `tests/verificar_hud_v11.gd` (geometria, extremos, clique real, capturas 1× e 2×).

## 2026-12-22 — HUD e controle temporal candidatos

Candidata a aceite visual e funcional ([ADR 0024](decisions/v1/0024-hud-e-controle-temporal.md)). Sem campo novo no save (schema 15).

- HUD da casa: dia, data, hora, ícone de dia/noite, quatro controles temporais, saldo, energia, humor e estresse com valores reais.
- Relógio em `Game`: normal 1× (1 h = 60 s), rápido 1,5×, muito rápido 3×. Sem `Engine.time_scale`. Avanço minuto a minuto, acumulado preservado na troca de ritmo.
- Pausa manual com modal JOGO PAUSADO. Opções voltam ao modal. Salvar e sair só depois de `salvar_ok()`.
- Pausa automática para introdução, distribuição inicial, expediente, daily, entrevista, teste e fim do dia. Motivos centralizados em `Game`.
- Rodapé da casa: Celular e Dormir. Pausar saiu do rodapé.
- Preferência de velocidade em `Settings`, fora do save. Padrão: normal.
- Testes: `test_game_clock.gd`, `verificar_hud_relogio.gd`. Suíte: 371 testes, 0 falharam (baseline 370).

## 2026-12-22 — Home do celular sem pontos de página

A paginação da home mostra só "1 / 2" entre as setas. Os pontos ao lado do indicador saíram.

## 2026-12-22 — Evolução V1 candidata (progressão RPG)

Candidata a aceite visual e funcional ([ADR 0015](decisions/v1/0015-progressao-origens-e-atributos.md), revisado por merge com o adendo do pacote, que o chamava de "0014"). Sem mudança de economia, entrevista, teste técnico, desafios, stacks legadas ou relógio.

- Pacote `vida-de-dev-evolucao-v1-assets.zip`: só `assets/art/ui/evolucao_v1/` entra no jogo. Mockups, adendo, política candidata e validação em `referencia/evolucao/v1/`; prova isolada rodada em `_arquivo_local/temporarios/evolucao_v1_prova/` (618 checagens e 23 texturas, 0 falhas); `tools/validar_evolucao_v1.py` (350 verificações, 0 falhas). ZIP arquivado em `_arquivo_local/pacotes/importados/`.
- Domínio `core/progressao.gd`: nível 1–100, curva 50×L×(L−1), +1 técnico e +1 livre por nível, oito atributos 1–100, ponto permanente, ID de operação sequencial contra duplo toque e replay, XP uma vez por evento. `Game.atribuir_ponto`, `comecar_carreira` e `conceder_xp` só confirmam depois de gravar.
- Save schema 15: campo `progressao` (decisão do proprietário: separado de `s.stacks`, que continua 0–5 com os consumidores). Save do schema 14 entra no nível da origem, com 0 pontos e sem a distribuição inicial.
- "Defina suas habilidades" (`ui/evolucao_v1/gate_habilidades.gd`) depois da chegada, concluída ou pulada, ou ao carregar um save pendente. Relógio, celular, sono, piso e Esc bloqueados. Confirmação por ponto, sem "−".
- App Evolução (`scenes/celular/app_evolucao.gd`) na página 2 do celular; Estudos continua planejado.
- Dívida da Faculdade mantida na regra do código (decisão do proprietário); ajustes −3/−4 de origem na entrevista não existem no código e não foram criados.
- Testes: `test_progressao.gd` (13), `verificar_evolucao.gd`, `gravar_evolucao_v1.gd`, apoio `tests/apoio_progressao.gd` para os verificadores que abrem a casa. Asserções de schema 14 passaram a 15. Suíte: 370 testes, 0 falharam (baseline 357).

## 2026-12-22 — Entrevista V2 candidata

Candidata a aceite visual e funcional ([ADR 0023](decisions/v1/0023-entrevista-v2-dialogos.md)). Sem mudança de save (schema 14), economia, contrato ou Linkadão social.

- Pacote `vida-de-dev-entrevista-v2-assets.zip` integrado de forma seletiva: só `assets/art/ui/entrevista_v2/` entra no jogo; mockups e documentos do pacote em `referencia/entrevista_v2/`. ZIP arquivado em `_arquivo_local/pacotes/importados/`.
- Cena `scenes/entrevista/` reescrita como videochamada em notebook: conectando, apresentação, conversa e encerramento. Alternativas são botões reais (≥ 42 px, texto quebrável), impacto oculto até a escolha, Encerrar com confirmação. Bustos Paper Doll por âncoras. Microfone e câmera só simulados. Tema `TemaEntrevistaV2`.
- Motor `core/dialogo_entrevista.gd` e `data/entrevista_v2/dialogos.json` (17 árvores, 188 alternativas, ids estáveis, delta −3..+5, ordem embaralhada por semente, escolha atômica por id).
- Balanceamento escolhido pelo proprietário: 7 respostas (`PERGUNTAS_ENTREVISTA` 5 → 7), delta 1:1, nervoso derivado do delta. Davi e Caio trocam cabelo `baguncado` por `curto` para ter Paper Doll.
- Resultado pelo `ProcessoSeletivo`: aprovado vira proposta, nunca "Contratado". "Voltar ao Linkadão" reabre o celular em Candidaturas (`Game.retorno_celular`, fora do save).
- Testes: `tests/test_dialogo_entrevista.gd` e `tests/verificar_entrevista_v2.gd` (entrada real, capturas 1× e 2×, GIF). Suíte: 357 testes, 0 falharam. Rollback em `referencia/entrevista_v2/rollback_v1/`.

## 2026-12-21 — Celular V4 e Linkadão V4

Candidato a aceite em janela real. O V3 paisagem foi reprovado pelo proprietário e ficou só para rollback. Sem mudança de economia, save (schema 14), relógio, catálogo de empresas, habilidades, personagem ou regras de recrutamento.

- Pacote `vida-de-dev-celular-v4-linkadao-assets.zip` integrado de forma seletiva: `assets/art/ui/celular_v4/` (molduras, 15 ícones, 12 glifos, manifesto), tema em `ui/celular_v4/tema_celular_v4.gd`, frases em `data/linkadao/frases_candidaturas_v4.json`, referências em `referencia/celular/v4/`. A prova isolada não entrou. `tools/validar_celular_v4.py` aceita o layout do repositório.
- Celular: telefone retrato fixo em (624,18), home sempre interativa, um painel único em (20,18,584,354) que troca de conteúdo, Esc em camadas, confirmação modal acima de tudo, reduzir movimento sem transição. Home sem Dormir (a quitinete mantém o botão).
- Quitinete: HUD escondido durante a consulta e restaurado ao fechar, com foco no botão Celular.
- Linkadão: Vagas, Detalhe, Candidaturas e detalhe da candidatura no mesmo painel. Candidatura com confirmação; Cancelar não muda nada; uma chamada a `Linkadao.candidatar`. Status com rótulo real e grupo visual (`StatusCandidaturaV4`): proposta não é contratado, ghosting não é rejeição, etapas fora dos grupos ficam neutras. Frase estável por hash, sem RNG da partida.
- Testes: `tests/test_celular_v4.gd` novo; `tests/verificar_linkadao.gd` reescrito para o V4 (a versão V1 está em `referencia/linkadao/v1_rollback/`); `tests/verificar_regressoes.gd` usa a largura 552 do manifesto. Testes e captura do V3 foram para `referencia/celular/v3_rollback/tests/`, então a contagem da suíte muda. Captura: `tests/capturar_celular_v4.gd` e `tools/montar_gif_celular_v4.py`.
- Lacuna: não há histórico de eventos da candidatura no save; o detalhe declara isso.

## 2026-12-21 — Celular V3 candidato

Candidato a aceite visual. Sem mudança de save, economia ou IDs de app.

- Home em smartphone vertical 190×354. Apps reais abrem na carcaça paisagem 720×320, com conteúdo 548×204.
- `vagas` continua Linkadão. `empregos` continua Contratos. Estudos e Evolução são só arte.
- Overlay em `CanvasLayer` acima do mundo e do HUD. Mãos, mangas e dedos antigos saíram da cena e ficaram no disco.
- Pose de contato V2 não entra: o manifesto marca `pose_aprovada` falso.
- Suíte: 331 testes, 0 falharam. Capturas e GIF reais em `_arquivo_local/relatorios_validacao/celular_v3/`.

## 2026-12-21 — Opções da pausa cobrem a casa

Correção. Pausar → Opções deixava o personagem, o pet, o HUD e os botões da casa por cima da janela.

- Causa: a casa desenha o personagem com `z_index` igual ao pé e o HUD em 400. A tela de opções nascia em 0.
- `scenes/opcoes/opcoes.tscn` passa a `z_index` 500. Vale no menu e na pausa.
- `verificar_regressoes.gd` confere que as opções ficam acima do personagem, do HUD e da pausa.

## 2026-12-21 — Hotfix da introdução: chegada na quitinete jogável

Candidato a aceite visual. V1, ADR 0020. Sem mudança de economia, XP, contratação, save ou assets.

- Novo Jogo → Confirmar abre direto `scenes/casa`. A cena antiga `scenes/mudanca` (arte `quitinete_vazia.png`, aviso fixo "3 vagas novas pra você") saiu do fluxo e ficou como rollback, agora com textos reais.
- Nova camada `CinematicaChegada` (`ui/cinematica_chegada.gd`): faixas, legendas, aviso do Linkadão com `s.vagas.size()`, saldo, aluguel e prazo reais, Pular a qualquer momento e Continuar no fim. Não cria cenário nem segunda máquina de chegada.
- `Moradores`: plano de estabelecimento de 1,6 s; corte curto de 0,6 s para aparência sem caminhada ou sem passagem pela porta (antes ela surgia dentro com a porta aberta); Pular cancela rotas e põe personagem e pet em pontos livres (antes podia deixar o personagem no vão); olhar em volta só com repouso direcional.
- `casa.gd`: `Game.chegada_pendente` consumida no `_ready` em todos os caminhos (antes ficava presa com a caminhada desligada); relógio parado e HUD escondido durante a introdução; toque no mundo e celular bloqueados; avisos suspensos até liberar.
- Testes: `tests/verificar_introducao.gd` (18 cenários do pedido, exceto a suíte completa, que é rodada à parte). `tests/qa_moradias_v12.gd` deixou de esperar a cena de mudança. Captura: `tests/capturar_introducao.gd` e `tools/montar_gif_introducao.py`.
- Auditoria de cobertura em `docs/art/moradias.md`: quatro aparências entram andando; gordo/alto e o resto entram por corte.
- Correção: aparência sem caminhada (ex.: barba longa sem óculos) deslizava de frente pela casa na rotina autônoma e no clique. `Moradores.pode_andar()` agora bloqueia rotina, clique e rota sem poses; a figura fica parada. Caso coberto em `verificar_introducao`.
- Ajustes depois da captura real: a porta fecha quando o pet sai do vão (antes esperava ele chegar ao canto, cerca de 10 s com gato); personagem parado na tela final até Continuar; HUD só aparece depois que o aviso sai.
- Resultados rodados no Mac pelo proprietário: `verificar_introducao` 0 falhas, `verificar_moradia_v3b` 0 falhas, `verificar_moradias_v12` 0 falhas, suíte 326 testes 0 falhas (antes dos ajustes finais). GIFs reais em `_arquivo_local/relatorios_validacao/introducao/`.

## 2026-12-21 — Áudio autorizado da trilha-sonora

Os arquivos de `Documents/trilha-sonora` entram no jogo, com crédito e licença. O clique Mellau fica de fora porque é CC BY-NC.

- Importação: `python3 tools/importar_audio_freesound.py`. Validação: `python3 tools/validar_audio.py`.
- Digitação e clique de botão saem de fatias do teclado de aalorv. A trilha do título toca na abertura e no menu. O expediente usa o ambiente de conversa. Celular vibra em mensagem, vaga nova e mudança. Popup de erro e alerta toca o bipe. Bug no expediente toca o squeak.
- Autoload `Som`. Créditos em `docs/technical/audio.md`.
- Suíte: 326 testes, 0 falharam. `verificar_som_digitacao.gd`: 0 falhas. Validadores: 5 WAVs de digitação e 11 WAVs no total, saída 0.

## 2026-12-21 — ADRs e roadmap V1, V2 e V3

Entrega só documental. Nenhum código, save, asset ou cena mudou. Candidata à revisão do proprietário.

- Integrado o pacote `vida-de-dev-adr-roadmap-v1-v2-v3.zip`. Os IDs propostos 0013 a 0021 colidiam com o ADR 0013 (Linkadão V1) e foram renumerados para 0014 a 0022, sem tocar em ADR antigo.
- ADR 0014 na raiz: escopo das versões do produto e governança. ADRs 0015 a 0020 em `docs/decisions/v1/`, 0021 em `v2/`, 0022 em `v3/`, cada pasta com índice. Novo `docs/decisions/README-RELEASES.md`.
- O ADR "Linkadão e recrutamento" do pacote não virou ADR separado, para não duplicar o 0013. A parte nova (atributos e origem na entrevista, estágio) virou o ADR 0017.
- Os ADRs do pacote foram conferidos contra o código: stacks atuais, dívidas de origem, constantes de recrutamento, banco de 69 perguntas sem IA e QA, desafios sem IA e QA, Linkadão e moradias já integrados. As divergências ficaram em cada ADR.
- ADRs 0001 a 0013 ganharam uma seção final "Governança" (versão de destino, estados, dependências, critérios, pendências, compatibilidade) para seguir o modelo novo. Justificativa: o modelo exige esses campos em todos os ADRs. O texto das decisões não mudou.
- Índice de decisões com coluna de versão, modelo e tabela de estados. AGENTS, CLAUDE, README, `docs/README.md`, roadmap e docs de gameplay apontam para os ADRs como planejamento, não como funcionalidade pronta.
- Freela e startup passam a constar como backlog sem versão.

## 2026-12-21 — Caminhada V3B.1 para físico gordo e altura alta

Aprovada pelo proprietário em 2026-12-21. O personagem do proprietário (masculino, gordo, alto, camiseta, cabelo curto, barba longa, óculos, Pintada) andava de frente, deslizando, porque só existia a caminhada do físico médio e altura média.

- `tools/gerar_caminhada_v3b_variante.py` deriva a caminhada da arte V3B.1 para outra combinação de físico e altura. As medidas saem das variantes corporais aprovadas (`expansao_corpos.json`): cabeça sobe 14 px, tronco e pernas esticam por trechos, tronco e pernas alargam a partir do centro com uma faixa protegida para rosto e barba. Pés no mesmo ponto.
- 23 quadros em `assets/art/personagem/paper/caminhada_v3b_gordo_alto/`: quatro direções com quatro quadros, quatro repousos e três de contato com a porta.
- `CatalogoCaminhadaV3B.VARIANTES` liga "físico|altura" ao preset e à pasta. O preset médio continua igual.
- `CatalogoCaminhada.limitacao` agora diz campo a campo o que falta para a caminhada.
- A porta continua recusando altura alta (limitação já registrada); a chegada coloca o personagem dentro e daí ele anda pela casa.

## 2026-12-21 — Clique de digitação na abertura e na saída

Primeiro áudio do jogo. Os dois terminais passam a clicar enquanto o texto aparece.

- WAV originais em `assets/audio/digitacao/`: quatro teclas e um espaço. Gerador: `python3 tools/gerar_digitacao.py`. Validador: `python3 tools/validar_digitacao.py`.
- `SomDigitacao` acompanha o `visible_ratio` e toca no barramento `Efeitos`.
- Abertura e `EfeitoDesligar` usam o mesmo nó. Com reduzir movimento o texto nasce inteiro e não há clique. Pular a abertura corta o som.
- Sem trilha e sem som no restante do jogo.
- Suíte: 321 testes, 0 falharam. `verificar_som_digitacao.gd`: 0 falhas. Validador: 5 WAVs, saída 0.

## 2026-12-21 — Animação do pet na casa segue o deslocamento

Correção. O cachorro andava deitado ou deslizava em pé sem a passada.

- Causa: a animação vinha só do estado do motor do pet. Rotas pedidas pela cena (seguir o dono, entrar pela porta) moviam o pet com o motor em "parado", "dormir" ou "latir". Quando o motor desistia da própria rota por tempo, o pet continuava andando já em "parado".
- `Moradores.acao_visual()`: em rota, toca "andar" (descanso com reduzir movimento). Parado com o motor em "andar", toca o descanso. Fora de rota, a ação do motor.
- Quando o motor começa uma ação (dormir, comer, latir, carinho) ou desiste da própria rota, a rota é cancelada e o pet para onde está. A chegada pela porta não é interrompida.
- O pet só segue o dono quando está à toa.
- Verificação nova: `tests/verificar_animacao_pet_casa.gd`.

## 2026-12-21 — Linkadão V1 candidato

Candidato a aceite visual. Os testes não foram rodados nesta máquina; o proprietário roda no Mac.

- 60 empresas fictícias do pacote `vida-de-dev-linkadao-catalogo-satira-v1` em `data/linkadao/`. 37 entram no feed das quatro regiões do jogo, 23 ficam para expansão. O mapa de inspiração fica em `referencia/linkadao/`, fora do Godot.
- O feed sorteia a empresa do catálogo na região do jogador. A vaga ganha o campo opcional `empresa_id`. Schema continua 14, sem migração.
- App com abas Vagas e Candidaturas, busca, seis filtros, cartão compacto, detalhe com vantagens e desvantagens, estados vazios e popups centrais.
- Logos de 32 px, marca LINKADÃO e ícones gerados por `tools/gerar_identidade_linkadao.py`.
- Animações: abrir e guardar o celular, entrada do app, troca lista e detalhe, seleção pulsando, indicador de vagas novas, toque nos botões e confirmação de candidatura. Todas param com reduzir movimento.
- Esc dentro do Linkadão fecha filtros e detalhe antes de sair do app.
- Testes novos `test_linkadao.gd`, `verificar_linkadao.gd`, `capturar_linkadao_gifs.gd`. Validador `tools/validar_linkadao.py`: 1108 verificações, 0 falhas. Validador do pacote: 485 verificações, 0 falhas.
- ADR [0013](decisions/0013-linkadao-v1.md), PROPOSTO.

## 2026-12-21 — ADR 0012 de melhorias e débito técnico

Só documentação. Nenhum código, asset ou save mudou.

- Novo ADR [0012](decisions/0012-melhorias-e-debito-tecnico.md), PROPOSTO, com sete grupos de melhoria levantados na análise completa do projeto.
- Prioridade alta para tirar `.godot/` do Git (8.562 arquivos de cache versionados) e para fechar a fila de aceite visual.
- `roadmap/technical-debt.md` e o índice de decisões apontam para o ADR.

## 2026-12-21 — Correção da chegada na quitinete V1.2

Candidato a aceite visual. A partida real do Novo Jogo voltou a entrar na quitinete.

- A amostragem do piso passou a 8 pontos por pixel. O atalho da porta raspava as caixas e cancelava a caminhada.
- A chegada só avança quando o personagem alcança o interior. O pet segue `pe_pet`, não um ponto atrás do personagem.
- A porta fecha depois da entrada. Personagem e pet saem do vão e o HUD fica livre.
- Suíte: 302 testes, 0 falharam. `verificar_moradias_v12.gd` espera a chegada completa. O aceite visual ainda não foi registrado.

## 2026-12-21 — Mobília V1.2 candidata

Candidato a aceite visual. A quitinete inicial passa a usar cama horizontal e estação em 3/4.

- Cinco IDs iniciais resolvem para `objetos_revisao_v12/`. Os PNG V1 ficam para rollback.
- Notebook e caneca acompanham a mesa. Cadeira independente, voltada ao notebook.
- Pegadas novas na navegação. Porta V3B.1, HUD, janela, potes, caixas e Posto V2 intactos.
- Upgrade, apartamento e casa continuam no V1. Sem pose de sentar, dormir ou programar.
- Suíte: 301 testes, 0 falharam. Validador V1.2: 97 verificações, 0 falhas.

## 2026-12-21 — Moradia V3B.1 porta e circulação candidatas

Candidato a aceite visual. A casa jogável passa a abrir a porta, receber o personagem e deixá-lo circular nas aparências suportadas.

- Porta modular com batente e sete quadros. Rollback da estrutura em `quitinete.png`.
- Chegada depois do Novo Jogo. Não entra no save e não se repete ao voltar do celular.
- Caminhada na quitinete para os dois presets V3A e o preset V3B.1 com barba longa e óculos.
- Navegação no piso, colisão de mobília e HUD, rotina visual inicial. Sem economia nova e sem mudança de schema.
- Suíte: 294 testes, 0 falharam. Validador V3B.1: 168 verificações, 0 falhas.

## 2026-12-20 — Personagem V3A caminhada candidata

Piloto de caminhada em quatro direções. Continua candidato a aceite visual. A casa jogável não anda.

- `CatalogoCaminhadaV3A` aceita só os dois presets exatos, Pintada e sem acessório. Aparência divergente permanece no Paper Doll frontal.
- `FiguraPersonagem` desenha a passada. Frente reusa cabeça e cabelo curto aprovados. O descanso parado continua na figura aprovada.
- O Character Lab ganhou o modo Caminhada, com deslocamento real, pausa, reinício, reduzir movimento, âncoras e os dois presets. O movimento reusa `MotorRotaPetV2`.
- Sem segundo compositor, relógio, save ou motor de produção. Sem café, porta, sentar ou circulação na moradia jogável.
- Suíte: 289 testes, 0 falharam. Validador: 209 verificações, 0 falhas.

## 2026-12-20 — Moradias V1.1 candidatas

Correção de integração da quitinete jogável. Continua candidato: o aceite visual não foi registrado.

- `Moradores` guarda a posição do pet em ponto flutuante. O sprite arredonda só o desenho. O passo usa velocidade e delta, então o cachorro percorre a faixa em 30, 60, 120 e 144 fps.
- A passada acompanha o deslocamento. O espelho segue a direção. Chegada, cancelamento, pausa e reduzir movimento voltam ao repouso. Continua o mesmo `MotorRotaPetV2`.
- As caixas da quitinete descem para o piso, à frente da geladeira, sem cobrir a porta. O PNG não mudou.
- Os potes de água e ração ficam lado a lado, com folga pela largura visível, nas três moradias.
- Sem mudança de economia, save, necessidades ou regra de gameplay.

## 2026-12-20 — Moradias V1 candidatas

Integração visual candidata do pacote de moradias. Continua candidato: o aceite visual não foi registrado.

- A quitinete jogável passou a `CompositorMoradia`, com estrutura, janela regional, mobília inicial e iluminação por período. `quitinete_vazia.png` fica para rollback.
- `CatalogoMoradiasV1` resolve Paraíba, São Paulo e Amazonas. Outro lugar usa vista neutra.
- Apartamento e casa entram no laboratório `scenes/dev/laboratorio_moradias.tscn`. A troca de nível de móvel não altera o save.
- O fluxo de mudança, a caminhada e a porta animada continuam pendentes. O piloto ilustrado não substitui o paper doll.
- Sem compra, economia nova ou mudança de schema.

## 2026-12-20 — Âncoras do palco do Novo Jogo candidatas

Correção de composição da vitrine. Continua candidato: o aceite visual não foi registrado.

- `AncorasPalcoNovoJogo` converte `floor_anchor`, `coffee_emitter` e `star_emitter` da arte do estúdio para a vitrine.
- Sem pet, o personagem fica no centro do palco, com os pés em `chao_palco`. Com pet terrestre, o par fica centralizado e o animal permanece perto do dev, no mesmo chão.
- A fumaça nasce em `origem_fumaca_cafe`, atrás do personagem, e não acompanha a figura.
- O nome do pet saiu do palco e ficou no painel, abaixo da descrição da raça. Os popups de validação continuam.
- Etapas concluídas e pendentes usam texto claro sobre o chip escuro.
- Contato continua só no piloto `m_musculoso_alto_moletom` com Pug, Laranja ou peixe. As outras combinações permanecem no fallback frontal.
- Sem mudança de economia, save, habilidade ou comportamento de pet.

## 2026-12-20 — Popup de validação do Novo Jogo candidato

As mensagens de erro da criação passaram a um popup modal reutilizável. Continua candidato: o aceite visual não foi registrado.

- `PopupNotificacao` apresenta erro, alerta, informação e sucesso, com ícone pixel art, painel do Novo Jogo e fundo escurecido.
- `ValidacaoNovoJogo` continua a fonte das regras. O popup não decide se o avanço é válido.
- Nome do dev, nome do pet, origem e região usam as mensagens novas. Sem pet não pede nome do animal.
- Ao fechar, o foco volta ao campo inválido e o campo fica destacado. Os dados preenchidos permanecem.
- A animação de abertura e fechamento respeita `reduzir_movimento`.
- Sem mudança de economia, save, habilidade ou comportamento de pet.

## 2026-12-20 — Novo Jogo V2.1 candidato

Correção visual do fluxo de criação e piloto experimental de contato. Continua candidato: o aceite visual não foi registrado.

- Palco dividido em cabeçalho, apresentação e rodapé. O nome não cobre o personagem.
- Miniaturas de físico, altura, cabelo e roupa saem do paper doll. Pele entra na aba Corpo. Sortear e Resetar alteram só a aparência.
- Cartões de pet mostram sprite, raça, proposta de bônus e ônus. Sem pose compatível, o aquário não fica no chão do palco.
- Piloto `m_musculoso_alto_moletom` habilita contato só com Pug, Laranja e peixe, Pintada, cabelo curto e barba longa.
- Um único `CompositorPet` anima o aquário nas mãos. As outras geometrias permanecem no fallback frontal.
- Pacote `vida-de-dev-novo-jogo-v21-correcao-visual.zip` não estava no disco. O layout seguiu os mockups já aprovados em `referencia/novo_jogo/v2/mockups_aprovados/`.
- Sem bônus real, sem estoque, sem balão e sem mudança de save.

## 2026-12-19 — Novo Jogo V2 candidato

O fluxo de criação foi redesenhado com os assets de `assets/art/ui/novo_jogo_v2/`. Continua candidato: o aceite visual não foi registrado.

- Cinco etapas, tema local, palco com estúdio, `FiguraPersonagem` e `CompositorPet`.
- Nome do dev obrigatório. Nome do pet obrigatório quando há animal.
- Bônus e ônus aparecem só como proposta do ADR 0011.
- Poses de contato importadas e ainda desligadas no palco, por falta de alinhamento aprovado.
- Sem bônus real, sem estoque, sem balão e sem mudança de save.

## 2026-12-19 — ADR 0011 ampliado para o sistema RPG de pets

O ADR 0011 foi atualizado, sem criar um segundo documento. O título passou a ser Sistema RPG de Pets: Atributos, Responsabilidades, Necessidades e Interações Contextuais. O status continua PROPOSTO. Nenhuma regra nova foi implementada. Código, assets, cenas, saves e regras permaneceram.

- Os bônus +2 propostos não existem no catálogo real. As habilidades jogáveis continuam as cinco stacks.
- Balões, painel de decisão, necessidades novas, poses do dev com o pet e redesign da etapa Pet ficam como proposta.
- A prioridade visual permanece. As fases 3 a 7 do ADR esperam aprovação específica.

## 2026-12-19 — ADR 0011 proposto e prioridade visual

O sistema de cuidados, recursos e comportamentos autônomos dos Pets V2 foi registrado em `docs/decisions/0011-cuidados-pets-v2.md` com status PROPOSTO. Nenhuma funcionalidade nova de pet foi implementada. Código, assets, cenas, saves e regras permaneceram.

- O candidato atual continua: nove variantes, schema 14, `NecessidadesPet`, `CompositorPet` e motor autônomo. Aceite visual e de gameplay seguem pendentes. Alimentação e hidratação autônomas continuam dependentes da regra de recursos.
- Compra, estoque, potes, passeio, aquário, cama, brinquedo, indicadores e humor gradual ficam como proposta.
- A prioridade do projeto passou a ser a evolução visual. A implementação das novas funcionalidades dos pets ficou adiada.

## 2026-12-19 — comportamentos dos pets V2 candidato

O pacote `vida-de-dev-pets-v2-completo.zip` estava na raiz. Foi extraído em `_arquivo_local/temporarios/pets_v2_completo/` e depois arquivado em `_arquivo_local/pacotes/importados/`. O laboratório do pacote ficou isolado em `_arquivo_local/temporarios/pets_v2_completo_lab/`. IDs, nomes e o peixe `peixe` permaneceram. O schema subiu para 14 para gravar os déficits.

- Sono novo: 16 PNGs e estado `dormir` nos oito pets terrestres. Os 167 PNGs anteriores e os 18 estáticos V2 foram preservados por hash.
- `NecessidadesPet` é a fonte única dos déficits. O motor de cena só espelha o save. A casa não autoriza comida nem água enquanto não houver regra de estoque.
- Baseline antes da edição: 233 testes, 0 falharam. Depois: 243 testes, 0 falharam. Capturas e GIFs em `_arquivo_local/relatorios_validacao/pets_v2_completo/`.
- O aceite visual e de gameplay do proprietário não está registrado. Os comportamentos permanecem candidato.

## 2026-12-19 — animações de pets V2 candidato

O pacote `vida-de-dev-pets-v2-animado.zip` estava na raiz. Foi extraído em `_arquivo_local/temporarios/pets_v2_anim/` e depois arquivado em `_arquivo_local/pacotes/importados/`. IDs, nomes, regras e schema 13 permaneceram. O peixe continua `peixe` no save e usa a arte `peixinho`. Os PNG estáticos V2 não foram substituídos.

- Arte em `assets/art/pets/v2_anim/`: 167 PNGs, 9 `SpriteFrames` e manifesto. Referências em `referencia/pets/v2_anim/`.
- `CompositorPet` anima a casa e a mudança. A prévia de Novo Jogo continua estática. Sem pet não instancia compositor. A quitinete usa comer e beber com pote incorporado.
- Cuidar do pet dispara carinho; observar o aquário dispara observar. Latir, miar, comer e beber ficam na API visual, sem ação nova de gameplay.
- Baseline antes da edição: 221 testes, 0 falharam. Depois: 233 testes, 0 falharam. `validar_pets_v2_anim.py` conferiu 167 PNGs. Capturas em `/tmp/pets-v2-anim-*.png` e cópias em `_arquivo_local/relatorios_validacao/pets_v2_anim/`.
- O aceite visual do proprietário não está registrado. As animações permanecem candidato.

## 2026-12-19 — pets V2 candidato

O pacote `vida-de-dev-pets-v2.zip` estava na raiz. Foi extraído em `_arquivo_local/temporarios/pets_v2/` e depois arquivado em `_arquivo_local/pacotes/importados/`. IDs, nomes, regras e schema 13 permaneceram. O peixe continua `peixe` no save e usa a arte `peixinho`.

- Arte em `assets/art/pets/v2/`: 18 PNGs e manifesto. Referências em `referencia/pets/v2/`. Os PNG antigos 44×34 ficam em `assets/art/pets/` para rollback.
- `CatalogoPets` é o resolvedor único. Sprite 128×112 na vitrine, confirmação, mudança e casa. Ícone 80×80 no cartão. Âncora (64, 104) no chão. Sem pet continua sem textura.
- Baseline antes da edição: 215 testes, 0 falharam. Depois: 221 testes, 0 falharam. `validar_pets_v2.py` conferiu 18 PNGs. Capturas em `/tmp/pets-v2-*.png` e cópias em `_arquivo_local/relatorios_validacao/pets_v2/`.
- O aceite visual do proprietário não está registrado. Os pets V2 permanecem candidato.

## 2026-12-19 — menu inicial V2 candidato

O pacote `vida-de-dev-menu-inicial-v2.zip` estava na raiz. Foi extraído em `_arquivo_local/temporarios/menu_inicial_v2/` e depois arquivado em `_arquivo_local/pacotes/importados/`. A cena real continua `scenes/menu/tela_inicial.tscn`. O `project.godot` e o demo do pacote não substituíram o projeto.

- Arte em `assets/art/menu/inicial_v2/`: 30 PNGs e manifesto. Referências em `referencia/menu_inicial/v2/`.
- `MenuInicialArte` compõe sete camadas e três relógios. Continuar, Novo jogo, Opções e Sair seguem o controlador antigo.
- Sem save, Continuar permanece oculto e Novo jogo recebe o foco. Com save, o resumo usa nome, data e saldo reais.
- Baseline antes da edição: 209 testes, 0 falharam. Depois: 215 testes, 0 falharam. `validar_menu_inicial_v2.py` conferiu 30 PNGs. Capturas em `/tmp/menu-inicial-v2-*.png` e cópias em `_arquivo_local/relatorios_validacao/menu_inicial_v2/`.
- O aceite visual do proprietário não está registrado. O menu V2 permanece candidato.

## 2026-12-19 — aceite visual do V2 e dos cabelos frontais

O proprietário aprovou o Posto de Trabalho V2 e os novos cabelos frontais depois da revisão visual.

- O V2 deixa de ser candidato. A arquitetura, os assets e o comportamento do resolvedor e do compositor permanecem.
- `prova.json` passa a exigir os oito cortes longo e cacheado em `cabelos_frontais_v2/`. Os PNG de rollback em `colecao_aprovada/cabelos/` não foram apagados.
- Character Lab e o resolvedor deixam o rótulo de candidato. Os 10 defaults do V1 e do V2A continuam nos sprites originais.
- Suíte reexecutada: 209 testes, 0 falharam. `validar_paper.py`: obrigatórios 27/27, 544 sprites, saída 0. Validadores V1, V2A, V2 e cabelos frontais saíram 0. As suítes de regressão e de posto passaram.

## 2026-12-19 — posto V2 candidato e cabelos frontais

O pacote `vida-de-dev-posto-trabalho-v2-completo-rev-cabelos.zip` entrou em `assets/art/personagem/paper/posto_v2/` e `assets/art/personagem/paper/cabelos_frontais_v2/`. Os arquivos do V1, do V2A e os cabelos antigos da coleção não foram sobrescritos. A mobília continua no V1.

- Arte importada: 2328 PNGs do posto e 16 PNGs de cabelo, Nearest, sem mipmap, lossless, sem Fix Alpha Border.
- Os 10 defaults do V1 e do V2A continuam nos ids e sprites aprovados. Fora deles, `PostoV1` resolve a pose V2 da mesma geometria. Cabelo ou acessório fora do default usa composição modular no mesmo `PostoTrabalho`.
- Longo e cacheado frontais, masculino e feminino, passam a `cabelos_frontais_v2/` em toda cena com `FiguraPersonagem`. Cabeça, expressão, piscar, fala e respiração não mudaram.
- Character Lab monta a aparência atual no modo Posto. Sem pose válida, não troca por outro preset.
- Suíte: 209 testes, 0 falharam. Validadores V1, V2A, V2, paper e cabelos frontais saíram 0. Capturas em `/tmp/posto-v2-*.png` e em `_arquivo_local/relatorios_validacao/`. O pacote de revisão é `_arquivo_local/vida-de-dev-aceite-visual-v2.zip`. Os oito caminhos antigos de `prova.json` foram investigados: o aviso é de contrato desatualizado, não de PNG perdido. Rollback e arte nova permanecem. Naquele momento o aceite visual do dono ainda não estava registrado. O aceite posterior está na entrada acima.

## 2026-12-19 — falhas antigas de interface

`verificar_regressoes.gd` passou a procurar a data civil do recebimento PJ, `10 Fevereiro 2024`. A folha continua no dia 10. `verificar_trabalho.gd` congela o relógio ao abrir o expediente. Sem isso, o carregamento da cena podia avançar um minuto, a entrada no horário virava atraso e os botões de onboarding não apareciam. A suíte continua 203 testes, 0 falharam. `verificar_regressoes.gd`, `verificar_trabalho.gd`, `verificar_daily.gd` e `verificar_desktop.gd` passaram.

## 2026-12-19 — lote A do posto de costas

O pacote `vida-de-dev-posto-trabalho-v2a.zip` entrou em `assets/art/personagem/paper/posto_v2a/`. A coleção frontal e os arquivos do V1 não foram alterados. A mobília continua no V1.

- Arte importada: 240 PNGs, Nearest, sem mipmap, lossless, sem Fix Alpha Border. `validar_posto_v2a.py` saiu 0 e conferiu os hashes da mobília V1.
- Oito presets novos de camiseta, altura média, quatro físicos, homem cacheado e mulher de cabelo curto. Com o V1, são 10 presets traseiros. Aparência divergente não usa a estação.
- O resolvedor `PostoV1` passou a consultar as duas coleções. O compositor e o relógio continuam únicos.
- Character Lab mostra os dois presets V1 e os oito V2A como demonstração. A sala do expediente segue a mesma regra de identidade e de fase.
- Suíte: 203 testes, 0 falharam. As falhas antigas de `verificar_regressoes.gd` e `verificar_trabalho.gd` continuam. Capturas em `/tmp/posto-v2a-prancha.png`, `/tmp/posto-v2a-prancha-cores.png` e `/tmp/posto-v2a-digitando.gif`. A prancha artística foi aprovada em 18/12/2026. O aceite visual da composição no Godot não está registrado. O V2 não está completo.

## 2026-12-18 — organização da raiz

ZIP, backup, relatório de validação e prévia saíram da raiz. Os contratos de entrega foram para `docs/art/production/`. As referências foram para `referencia/personagens/` e `referencia/posto_trabalho/v1/`. `referencia/` e `_arquivo_local/` têm `.gdignore`. Os binários que já estavam no Git foram movidos e continuam versionados. Nenhum asset de jogo foi apagado.

## 2026-12-18 — piloto do posto de costas

O pacote `vida-de-dev-posto-trabalho-v1.zip` entrou em `assets/art/personagem/paper/posto_v1/`, sem substituir a coleção frontal.

- Arte importada: 66 PNGs, Nearest, sem mipmap, lossless, sem Fix Alpha Border. `validar_posto_v1.py` saiu 0.
- Dois presets jogáveis: homem médio/moletom/cacheado e mulher média/camisa/curto. Aparência divergente não usa a estação.
- Character Lab ganhou o modo optativo Posto V1. A sala do expediente mostra a estação quando a identidade coincide e a conversa não está na tela. O desktop, a daily e o save não mudaram.
- Suíte: 198 testes, 0 falharam. As falhas antigas de `verificar_regressoes.gd` e `verificar_trabalho.gd` continuam. Capturas em `/tmp/posto-v1-*.png`. Aceite visual formal ainda não está registrado. Os outros 70 conjuntos continuam sem essa pose.

Não há versões de jogo além de `0.1.0` em `project.godot`. As versões abaixo são do schema do save, confirmadas em `GameState.migrar`. Datas de cada schema não estão no código e não são inventadas aqui.

## 2026-12-17 — nova auditoria

A documentação foi conferida de novo contra o código, os PNG e os testes desta árvore.

- Schema continua 13. Paper doll continua 128×256. `FiguraPersonagem` continua o desenho principal.
- Suíte: 191 testes, 0 falharam. Demonstrativo PJ e `verificar_trabalho.gd` continuam falhando. Validador: 544 sprites, saída 0.
- Divergências corrigidas no texto: vagas novas por dia podem ser 4 quando o lugar tem índice 70 ou mais; a criação usa `opcoes_*`, não um método `prontos`; a casa usa `quitinete_vazia.png`; o validador não falha só porque um caminho obrigatório antigo está ausente.
- `ControladorExpressao` lê o catálogo por `load()`, com intervalo padrão se o método ainda não existir. Os parâmetros `rotulo` e `sentado` foram renomeados para não esconder função e variável. Essa correção está na árvore e ainda não está num commit.

## 2026-12-16 — auditoria da documentação

A documentação da raiz e `docs/` passaram a descrever a árvore atual.

- Schema 13, paper doll 128×256, `FiguraPersonagem` como desenho principal.
- `BonecoDev` e `RetratoDev` permanecem para combinação incompleta.
- Expressões, piscar, fala e respiração integrados. Pose sentada de três quartos de costas registrada como direção, não como implementação.
- Suíte: 191 testes, 0 falharam. Regressão de interface: 1 falha, demonstrativo PJ. `verificar_trabalho.gd` falhou. Daily, desktop, celular, calendário e consequências passaram. Validador: 544 sprites.

## Schema, do mais antigo ao atual

| Schema | Conteúdo confirmado no migrador |
|---|---|
| 2 | Personagem, pet, região |
| 3 | Candidaturas e mensagens |
| 4 | Resposta, ghosting, convite |
| 5 | Feed e semente |
| 6 | Proposta e emprego |
| 7 | Banco manual |
| 8 | Jornada e veículos |
| 9 | Daily |
| 10 | Desktop e desafios |
| 11 | Calendário civil e feriados |
| 12 | Saúde e fins de jogo |
| 13 | Aparência normalizada |

## Substituído, e ainda no disco

Paper doll v1, desenho procedural como caminho principal, pose frontal de programar. Nenhum desses é o comportamento atual. Os arquivos legados não foram apagados.
