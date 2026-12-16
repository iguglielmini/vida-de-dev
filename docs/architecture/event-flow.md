# Fluxo de eventos

Uma regra muda o `GameState` e devolve nomes de evento. `Game._emitir` dispara `evento(nome)` para cada um. As cenas escutam. O relógio emite `tempo_mudou` quando o minuto do jogo muda.

```mermaid
sequenceDiagram
  participant Cena
  participant Game
  participant Core
  participant State as GameState
  Cena->>Game: acao_trabalho / dormir / pagar_conta
  Game->>Core: função estática
  Core->>State: altera campos
  Core-->>Game: Array de eventos
  Game-->>Cena: sinal evento
  Game->>Game: salvar quando a ação pede
```

Eventos que as regras emitem hoje incluem, entre outros:

`fim_do_dia`, `dia_novo`, `acordou_cansado`, `aluguel_cobrado`, `mensagem_nova`, `candidatura_enviada`, `teste_aprovado`, `teste_reprovado`, `entrevista_aprovada`, `entrevista_reprovada`, `lembrete`, `vagas_novas`, `contratado`, `proposta_recusada`, `proposta_expirada`, `hora_trabalho`, `trabalho_atualizado`, `motorista_cancelou`, `veiculo_comprado`, `banco_atualizado`, `salario_recebido`, `conta_vencendo`, `alerta_saude`, `aviso_demissao`, `demitido`, `aviso_falencia`.

A lista completa é o conjunto de strings devolvidas por `core/`. Não há enumeração central. Um nome novo precisa de quem escuta, ou o sinal passa sem efeito visual.

`Expressoes.EVENTOS` traduz parte desses nomes em rosto temporário. Isso é apresentação, não uma segunda regra de jogo.
