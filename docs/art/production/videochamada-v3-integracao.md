# Videochamada V3: integração no expediente

Status: **CANDIDATA A ACEITE VISUAL E FUNCIONAL** (2026-12-24). O mockup aprovado é a referência de direção, não o aceite desta integração. Decisão de domínio: [ADR 0025](../../decisions/v1/0025-expediente-v2.md), seção Videochamadas. O refinamento do mesmo dia aproxima o principal, passa Tito ao Paper Doll e trava Encerrar nas reuniões obrigatórias.

Pacote: `vida-de-dev-videochamada-v3.zip`, recebido na raiz e movido para `_arquivo_local/pacotes/importados/`. Referência guardada em `referencia/videochamada_v3/` (mockup `daily-v3-aprovada.png`, `layout.json`, prompt, validação do pacote e o componente e o teste da prova como `.txt`). Nada de `referencia/` é carregado pelo jogo (`.gdignore`).

## O que o lote 3 usava (antes)

| Peça | Arquivo | Papel |
|---|---|---|
| Tela do expediente | `scenes/trabalho/trabalho.gd` | Instancia a videochamada, decide visibilidade por fase, recebe `agir(acao, valor)` e chama `Game.acao_trabalho` |
| Videochamada | `ui/videochamada_trabalho.gd` | Montava quadros, legenda, fala e respostas em 820×286, abaixo do título e da HUD textual do expediente, com o rodapé global (Voltar à casa, Celular, Pausar, Salvar e menu) visível |
| Regras | `core/trabalho.gd`, `core/agenda_trabalho.gd` | Ações `onboarding`, `daily`, `justificar`, `interrupcao`, `entrar_daily`, convite, adiar, recusar, 15 min, saldo da ação, desafio deslocado |
| Relógio | `autoload/game.gd` | Motivo automático `daily` (convite e reunião); `expediente` (decisão de entrada) |
| Convite | `ui/convite_daily.gd` | Modal global da daily (inalterado) |
| Participantes | `Catalogo.CHEFES`, `Trabalho.COLEGAS`, `s.personagem` | Aparências normalizadas por `Aparencia.normalizar` |

## Causas dos defeitos da captura

- **Nome letra por letra e cabeçalho repetido**: a videochamada ficava dentro da área do expediente, com o título da empresa e a HUD textual acima e o próprio cabeçalho "AO VIVO" logo abaixo; a etiqueta do quadro era um `PanelContainer` estreito.
- **Beto provisório**: `Trabalho.COLEGAS` não declarava `cabelo` para Beto e Caio. `Aparencia.normalizar` completa com o padrão `baguncado`, que não tem arte; `CatalogoPaper.combinacao_pronta` falhava e a figura caía no `BonecoDev`. Corrigido na origem com `"cabelo": "curto"`, um corte do catálogo existente. Nenhuma outra chave do cadastro mudou. O id do colega no save é o índice, então não há migração.
- **Íris escurecida**: não há `modulate` nem sobreposição na câmera dela. A modulação acumulada da figura foi medida em (1, 1, 1, 1), antes e depois. O tom é o cadastro `pele: 5a3a24` (preservado) com a expressão aprovada `irritado` de `Expressoes.do_cargo("Head de Engenharia")`. O verificador agora garante modulação branca em toda figura e que câmera desligada mostra o ícone sem escurecer o retrato. Se a leitura visual ainda parecer escura, é decisão de arte ou de cadastro, não de código.
- **Ações globais no rodapé**: o rodapé do expediente continuava visível durante a reunião.

## Arquitetura depois

```text
trabalho.gd ──instancia──> videochamada_trabalho.gd (adaptador) ──instancia──> ui/videochamada_v3/videochamada_v3.tscn (apresentação)
     ▲                         │ conteudo(), participantes_da_fase(), Paper Doll, encerrar
     └──── agir(acao, valor) ──┘           ▲ resposta_escolhida(id), microfone/câmera, encerrar_solicitado, encerramento_confirmado
Game.acao_trabalho → Trabalho (única fonte de regra, penalidade e transição)
```

- `ui/videochamada_v3/videochamada_v3.gd` (`class_name VideochamadaV3`): só apresenta. API da prova: `configurar(tipo, empresa, hora, minutos, participantes)`, `slot_camera(id)`, `destacar(id)`, `mostrar_turno(falante, fala, opcoes, aparte)`, sinais `resposta_escolhida(id)`, `microfone_alterado(ligado)`, `camera_alterada(ligada)`, `encerrar_solicitado`. Acréscimos: `area_retrato`, `definir_camera`, `definir_microfone`, `definir_horario`, `pedir_confirmacao`, `encerramento_confirmado`, `liberar_respostas`.
- `ui/videochamada_trabalho.gd`: adaptador. `conteudo(s)` mantém ações, textos e a ordem das respostas (valores 0, 1, 2 das ações de `Trabalho`). Acrescenta `tipo`, `minutos`, `falante`, `texto`, `aparte` e `saida`. `participantes_da_fase(s)` monta principal, você e terceiro opcional. As figuras usam `FiguraPersonagem.posicao_do_rosto`. O principal usa escala inteira 2× para aproximar rosto, ombros e busto, com 2 px lógicos a menos em Y para os ombros ficarem acima da legenda. As câmeras secundárias mantêm `maxi(1, int(altura / 80))`, a mesma regra inteira da Entrevista V2. A Entrevista V2 não foi modificada.
- `scenes/trabalho/trabalho.gd`: a reunião ocupa o palco 844×390, fica por último na árvore e esconde título, HUD textual, rodapé global e celular aberto (o `Control`, o `CanvasLayer` próprio do Celular V4, que não herda a visibilidade, e o processamento com `PROCESS_MODE_DISABLED`; tudo volta como estava). Sem esconder a camada, o celular ficava por cima da reunião e recebia o toque; o verificador cobre esse caso. A pausa manual continua escondendo a reunião e mostrando a tela de pausa com Retomar, sem sobreposição escura sobre os retratos.

## Diferenças em relação à prova

| Prova | Jogo | Motivo |
|---|---|---|
| Cores literais de `layout.json` | `Paleta` (FUNDO_TERMINAL, LILAS, AMARELO, PAPEL, VERDE) e 9-slices aprovados da Entrevista V2 (`CaixaV2`, `RespostaV2`, `IconeV2`, `EncerrarV2`, `PainelV2`, `videomoldura`) | Regra de cor do projeto e herança do tema real |
| `StyleBoxFlat` arredondado | Molduras do pacote Entrevista V2 | Arte aprovada já presente |
| `PROCESS_MODE_ALWAYS` | Herdado (pausável) | Não desbloquear ações em pausa ou modal |
| `assert` de 2–3 participantes | `push_error` e retorno | Não derrubar o jogo |
| Cenário como textura | Id do cenário recortado por `TemaEntrevistaV2.cenario` | Reaproveita o cover com cache |
| Placeholder "Slot Paper Doll" | Figura real | O placeholder não entra em produção |
| Legenda sempre "nome • cargo" com reticências | Cargo só entra se nome e cargo couberem; senão só o nome; o completo fica em `tooltip_text` | Cargo longo não mutila o nome |
| Encerrar emite e só | Confirmação com regra existente (abaixo) | Não sair arbitrariamente |
| Fala única | Fala + aparte do colega em tom secundário | Mockup aprovado |

Medidas do `layout.json` usadas sem alteração: cabeçalho, câmeras (principal 330×156, pequenas 161×108, segunda de largura total com duas pessoas), fala 452×83 com rolagem interna 434×71, respostas 457×156, rodapé com microfone, câmera e encerrar 48×31 e instrução. Fontes VT323: título 19, fala 17, aparte 15, respostas 17, legenda 15, instrução 16. Press Start 2P não foi usada.

## Comportamento

- **Relógio**: a daily já congelava pelo motivo `daily`. Onboarding, conversa e call do colega passam a congelar pelo motivo automático novo `reuniao` de `Game` (`MOTIVO_REUNIAO`), pedido pela tela do expediente enquanto a reunião está visível e liberado ao fechar, ao pausar ou ao sair da cena. A árvore não é pausada. O custo em minutos de cada resposta não mudou.
- **Encerrar** (botão vermelho, Esc ou voltar): onboarding e call do colega pedem confirmação e aplicam a resposta de saída que já existe ("Não prestar atenção · pular em 5 min" e "Fingir que caiu a conexão"), com o mesmo bloqueio de clique duplo. Daily e conversa são obrigatórias: o botão fica desligado, o rodapé diz o motivo e Esc não encerra.
- **Microfone e câmera**: simulados, como na Entrevista V2. Microfone desligado mostra o ícone no seu quadro. Câmera desligada esconde o retrato e mostra o ícone, sem escurecer. Não mexem em regra.
- **Respostas**: opções `{id, texto}` com o índice da ação; a ordem é a de `Trabalho` (não há embaralhamento nessas reuniões). Uma escolha trava a lista; se o controlador recusar (pausa manual), a lista destrava. Foco e hover dourados são iguais em todas e não dizem nada sobre a resposta. A lista rola na vertical e segue o foco. Do último item, a seta para baixo vai ao rodapé.
- **Quem fala**: borda verde discreta no quadro, sem mover ninguém; a figura de quem fala começa a fala (respeita reduzir movimento).
- **Participantes**: daily com gestor, você e o colega do dia; onboarding e conversa (1:1) com gestor e você; call rapidinha com o colega, você e o gestor de câmera desligada (o mesmo elenco de antes). Gestor e colega no escritório; você na quitinete em remoto e no escritório em presencial. A empresa só aparece no cabeçalho.
- **Reunião com PO**: não existe vaga nem fluxo no jogo; não foi criada.

## Testes e evidência

- `tests/test_videochamada_v3.gd` (7 testes de regra): todo colega com arte, cadastro do Beto preservado, gestores com arte, participantes por reunião, cenário por local, ações, ordem, saída e duração, fala e aparte da daily.
- `tests/verificar_videochamada_v3.gd`: entrada real (clique, toque, teclado, roda), geometria contra o layout, legendas, âncora do rosto, modulação, rodapé, clique por trás, clique duplo, encerrar e cancelar, microfone e câmera, retorno ao quadro e ao desafio, textos longos com 4 alternativas, 5 aparências do jogador, celular aberto quando a daily chama, Tito no Paper Doll e movimento ligado. 908 checagens.
- `tests/verificar_expediente_lote3.gd`: caminhos de nós atualizados para a sala V3, com as mesmas asserções.
- Capturas e GIFs: `_arquivo_local/relatorios_validacao/videochamada_v3/` em 844×390, 1688×780, 1280×720 e 2340×1080; `python3 tools/montar_gif_videochamada_v3.py` monta `fluxo-*.gif` e `foco-e-fala-*.gif`.

## Pendências

- Aceite visual e funcional do proprietário nas capturas.
- Tito usa Paper Doll com `cabelo: curto`. `cavanhaque` continua sem arte; `gerar_npc` pode sorteá-lo fora do elenco fixo das reuniões.
- As câmeras secundárias seguem em 1×. O principal está em 2×, proporcional, sem esticar.
- Em 2340×1080, nesta máquina a janela cabe na tela (3024×1964). Uma rodada de `verificar_videochamada_v3.gd` falhou em cliques; reruns e as capturas passaram. A causa continua a observar. A explicação antiga de "janela maior que a tela" não se confirmou neste Mac.
- Não testado em aparelho Android ou iOS real; o toque foi exercitado por `InputEventScreenTouch` no desktop.
- A conversa sobre ausência no presencial depende do trajeto. O verificador força a fase `justificativa`; o caminho do atraso real é coberto por `verificar_pontualidade.gd`.
