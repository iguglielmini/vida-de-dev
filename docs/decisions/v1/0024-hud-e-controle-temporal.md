# ADR 0024 — HUD e controle temporal

| Campo | Valor |
|---|---|
| Identificador | ADR-0024 |
| Versão de destino | V1 |
| Status da decisão | CONFIRMADA pelo proprietário em 2026-12-22 (pedido explícito de HUD, velocidades e pausa) |
| Status de execução | IMPLEMENTADA como CANDIDATA A ACEITE VISUAL/FUNCIONAL em 2026-12-22 |
| Aceite visual | PENDENTE de revisão humana em janela real |
| Relacionados | [0002](../0002-core-e-eventos.md), [0003](../0003-persistencia-versionada.md), [0007](../0007-animacao-e-acessibilidade.md), [0014](../0014-escopo-e-evolucao-do-jogo.md), [0015](0015-progressao-origens-e-atributos.md), [0023](0023-entrevista-v2-dialogos.md) |

## Contexto

A casa mostrava data, hora, saldo e energia em chips pequenos. Pausar ficava no rodapé e congelava a árvore. O dia jogável (07:00–23:00) durava 300 segundos reais. Várias cenas ligavam ou desligavam `Game.rodando` por conta própria.

O proprietário pediu HUD nova, quatro controles temporais, modal de pausa e distinção entre pausa manual e automática.

As referências visuais citadas no pedido não estavam anexadas nem no repositório. A integração usou a especificação escrita e a linguagem já aprovada do Celular V4 e da Evolução V1 (navy, lilás, ouro, ícones de energia e humor).

## Problema

Acelerar o dia sem perder minuto, sem pular expediente, daily, vencimento ou virada das 23:00, e sem deixar uma tela retomar o relógio enquanto outra ainda precisa dele parado.

## Decisão

1. O relógio continua em `Game` + `GameClock`. A velocidade multiplica só o acumulador de minutos. `Engine.time_scale` não entra.
2. No ritmo normal, 1 hora de jogo dura 60 segundos reais. Um dia de 16 horas dura 960 segundos. Rápido é 1,5× (40 s por hora). Muito rápido é 3× (20 s por hora).
3. O avanço é minuto a minuto. Evento obrigatório interrompe o restante do quadro. O acumulado fracionário e os minutos ainda não processados ficam para a retomada.
4. Motivos de pausa ficam num mapa central em `Game`. O relógio só anda se `rodando` estiver ligado e o mapa estiver vazio.
5. Pausa manual abre o modal, congela a árvore e bloqueia ações de partida. Pausa automática congela o relógio e deixa a decisão do evento disponível. O modal manual não abre durante pausa automática.
6. A velocidade escolhida vai para `Settings` (`user://config.cfg`). Não entra no save. Sem preferência, o padrão é normal.
7. A HUD da casa passa a ter painel de tempo à esquerda, indicadores à direita e rodapé com Celular e Dormir. Pausar sai do rodapé.

## Velocidades

| Controle | Multiplicador | 1 hora de jogo |
|---|---|---|
| Pausa | 0× | tempo congelado |
| Normal | 1× | 60 s reais |
| Rápido | 1,5× | 40 s reais |
| Muito rápido | 3× | 20 s reais |

A pausa não é uma velocidade gravada. Continuar devolve o ritmo anterior.

## Pausa manual e automática

Pausa manual (`manual`, e a pausa do expediente em `trabalho`):

- bloqueia movimento, piso, celular, dormir, compras, pagamentos, saúde e progressão temporal;
- deixa só o modal, Opções e salvamento.

Pausa automática:

| Motivo | Quando entra | Quando sai |
|---|---|---|
| `introducao` | chegada da partida nova | fim da cinematográfica |
| `gate` | distribuição inicial de atributos | Começar carreira |
| `expediente` | evento `hora_trabalho` | abrir o celular ou entrar no expediente |
| `daily` | convite da daily | entrar ou adiar |
| `entrevista` | cena da entrevista | sair da cena |
| `teste` | cena do teste técnico | sair da cena |
| `fim_do_dia` | 23:00 | dormir |

Prioridade: qualquer motivo segura o relógio. Retomar um motivo não libera o tempo se outro continuar ativo. Trocar velocidade durante pausa automática é ignorado.

## Revisão 2026-12-24 — HUD V1.1 (redesign visual)

A primeira versão visual foi **reprovada** pelo proprietário: molduras exageradas (o 9-patch do painel do celular), componentes desproporcionais, espaço desperdiçado e indicadores parcialmente cortados. A imagem de referência nova citada no pedido não estava anexada nem no repositório; o redesign segue a especificação escrita do pedido. As regras de tempo, pausa e velocidade (seções acima) não mudaram.

- **Estilo:** painéis leves em `TemaHudV1.painel_hud()`: fundo azul-escuro a 90%, borda roxa de 1 px, cantos de 2 px. A moldura do celular saiu da HUD (continua só no modal de pausa). Fontes e paleta mantidas (VT323, título em Press Start, navy, lilás, ouro).
- **Relógio** (10, 8, 200×58): linha 1 com ícone de dia/noite, hora em dourado e data compacta com ano (`GameClock.formatar_data_compacta`, "Seg 01/01/24"); linha 2 com Pausa, Normal (60 s), Rápido (40 s) e Máximo (20 s) por hora de jogo, ícones 16 px em escala 1:1. Só o controle ativo fica dourado; os outros são contorno discreto.
- **Indicadores** (619, 8, 215×58): saldo em verde alinhado à direita (fonte de 20 px desce até 14 px se o valor não couber; nunca corta); energia, humor e estresse lado a lado, ícone de 16 px, percentual e minibarra de 4 px proporcional. As barras grandes empilhadas saíram.
- **Rodapé** (direita, 8 px da borda): Celular, Dormir e Trabalhar com ícones pixel art de 16 px (`celular.png` e `trabalhar.png` novos em `assets/art/ui/hud_v1/icones/`, Dormir usa a lua existente), 30 px de altura, borda de 1 px e 8 px entre botões.
- **Notificação:** selo dourado com o número no canto do botão Celular (até "99+"). O texto do botão não muda mais para "Celular (n)" e o botão não treme mais.
- Nomes de nós e nomes únicos mantidos (`%Hora`, `%Data`, `%Saldo`, `%Energia`…); `LinhaEnergia`/`LinhaHumor`/`LinhaEstresse` passaram para `ChipStatus/Itens/Medidores`.
- Verificador `tests/verificar_hud_v11.gd`: tamanhos e margens, textos inteiros, valores extremos (saldo zero, negativo e com 11 dígitos; medidores 0 e 100), seleção dourada única por clique real, selo e foco por teclado; capturas em 844×390 e 1688×780.

Status do redesign: CANDIDATO A ACEITE VISUAL. Aguarda revisão humana.

## Compatibilidade com saves

Schema continua 15. Nenhum campo novo. Saves antigos carregam. A velocidade padrão, se `config.cfg` não tiver a chave, é normal.

## Critérios de aceite

- As três velocidades avançam o tempo nas proporções acima.
- Pausa manual congela relógio e interações; Continuar devolve o ritmo anterior.
- Opções não avançam o tempo e devolvem o modal.
- Salvar e voltar ao menu só sai depois de `salvar_ok()`. Falha mantém o modal e mostra erro.
- Expediente, daily, 23:00, pagamentos e vencimentos disparam em 3× sem duplicar.
- Saves existentes carregam.
- Entrevista, celular, progressão e expediente seguem jogáveis.
- Capturas em 844×390 e 1688×780, toque e redimensionamento.

Aceite visual humano ainda não foi registrado. A entrega permanece CANDIDATA.

## Rollback

1. Reverter `core/game_clock.gd`, `autoload/game.gd`, `autoload/settings.gd`, `scenes/casa/casa.gd` e `scenes/casa/casa.tscn`.
2. Remover `ui/hud_v1/` e `assets/art/ui/hud_v1/`.
3. Recolocar o botão Pausar no rodapé e o dia de 300 segundos reais.
4. Saves não precisam de migração.

## Pendências

- Revisão visual humana da HUD e do modal.
- Mockups aprovados não estavam no disco; o layout segue o texto do pedido.
- Ícones de sol, lua, velocidades e pausa foram desenhados para esta candidata, fora de um pacote externo.
- O HUD do expediente continua o texto antigo, com Pausar próprio ligado ao mesmo mapa de motivos.
