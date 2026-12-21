# Persistência

`SaveSystem` grava `user://save.json`. Preferências ficam em `user://config.cfg`, separadas da partida.

`SCHEMA_VERSION` é 14. Cada save antigo sobe degrau a degrau em `GameState.migrar`. Saves antigos não podem quebrar.

| Versão | O que passa a existir |
|---|---|
| 2 | Personagem, pet e região no lugar do campo antigo `regiao` |
| 3 | Candidaturas e mensagens |
| 4 | Resposta do RH, ghosting, convite |
| 5 | Feed do Linkadão e semente |
| 6 | Condições congeladas, proposta e emprego |
| 7 | Banco manual, sem crédito retroativo |
| 8 | Jornada e veículos, sem falta retroativa |
| 9 | Agenda da daily, sem punir o dia da migração |
| 10 | Especialidade, variantes de ticket e desafio |
| 11 | Calendário civil e feriados, sem recalcular o passado |
| 12 | Saúde, fins de jogo, sem punição retroativa |
| 13 | Aparência normalizada, incluindo barba e expressão |
| 14 | Déficits do pet em `s.pet.necessidades`, com valores iniciais no save antigo |

Campo novo entra em `to_dict`, `from_dict` e num passo de `migrar` que incrementa `SCHEMA_VERSION`. Leitura de dado opcional usa `.get(campo, padrão)`.

Animação facial, respiração, rota do pet e ação transitória são estado de nó. Não têm passo de migração. O save guarda só os déficits.
