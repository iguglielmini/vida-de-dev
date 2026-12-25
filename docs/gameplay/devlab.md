# DevLab (estudos)

Estado: CANDIDATO A ACEITE VISUAL/FUNCIONAL ([ADR 0019](../decisions/v1/0019-estudo-e-banco-de-questoes.md)). Direção visual aprovada nas cinco pranchas de `referencia/devlab_v1/`; a implementação ainda não foi aceita.

## Acesso

Toque no notebook da quitinete (`Palco/AcessoDevLab`, área mínima de 42×42) ou no app **Estudos** do celular (página 2). Pelo celular, o app guarda o telefone e a casa abre o mesmo DevLab; se estiver bloqueado, o motivo aparece na home do celular e ele continua aberto. Abre sobre a casa inteira, sem a HUD por trás. Fica bloqueado, com o motivo em aviso e sem mexer no relógio nem no save, quando:

- a distribuição inicial de pontos ainda não foi feita;
- o jogo está em pausa manual;
- o expediente está em andamento, em trânsito ou no escritório;
- a decisão de entrada ou a chamada da daily está aberta;
- passou das 23:00.

## Fluxo

Início (cinco áreas com atributo e progresso) → trilha da área (custo, faixa e último resultado de cada desafio) → desafio → resultado → revisão ou histórico. Voltar à quitinete fecha só o DevLab.

## Regras aprovadas (2026-12-24)

| Faixa | Atributo | Minutos | Energia | XP correta | XP parcial |
|---|---|---:|---:|---:|---:|
| 1 | 1–20 | 20 | 5 | 15 | 7 |
| 2 | 21–40 | 30 | 7 | 25 | 12 |
| 3 | 41–60 | 40 | 9 | 35 | 17 |
| 4 | 61–80 | 50 | 11 | 45 | 22 |
| 5 | 81–100 | 60 | 13 | 55 | 27 |

- Errada paga 0 XP, mas cobra tempo e energia.
- Repetir um desafio paga só a diferença para o melhor XP já ganho nele.
- Revisar e abrir o histórico não pagam nada.
- O relógio fica parado com o DevLab aberto. O custo de tempo e energia é cobrado ao confirmar. Se o aviso de entrada do expediente ou a chamada da daily cair no meio, o relógio para ali e o resto do custo é descartado.
- Cancelar antes de confirmar não custa nada. Fechar o DevLab cancela a tentativa aberta.
- Estudo não gera card de bug, não muda confiança, não sobe stack e não dá ponto de atributo: os pontos continuam vindo dos níveis.

## Modos (pilotos de estado finito)

Code Debugger, Layout Builder, System Design, Incident Room, Query Master, AI Lab e Test Lab. Nenhum executa código, SQL, infraestrutura ou IA: tudo é cenário fixo com validador. Os quizzes têm 4 alternativas (1 correta, 1 parcial, 2 inadequadas) embaralhadas pela semente da tentativa. Layout, grafo e QA valem por critérios: todos atendidos = correta; 60% ou mais, descontadas as penalidades = parcial.

## Save

`GameState.estudos` (schema 16): histórico por desafio (melhor XP, melhor e última classe, tentativas, versão), últimas 50 tentativas aplicadas (idempotência) e tentativa aberta. Save 15 entra vazio.
