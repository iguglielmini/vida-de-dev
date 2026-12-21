# GameState

`GameState` só guarda dados. Dinheiro é `int` em centavos da moeda da região.

Campos atuais: nome, personagem, pet, origem, região, moeda, dia, minuto, saldo, aluguel, próximo aluguel, dívidas, extrato, contas, folhas, energia, humor, estresse, stacks, dias de trabalho, trabalho, veículos, emprego, candidaturas, mensagens, contador de ids, vagas, semente, saúde e fim de jogo.

Stacks: `front`, `back`, `mobile`, `devops` e `dados`, de 0 a 5. Dias de trabalho padrão: segunda a sexta. Pet vazio significa sem pet. O pet guarda tipo, raça, nome e necessidades. Não há atributo de Networking, Foco ou equivalente no save. Emprego vazio significa sem vínculo. `fim_de_jogo` vazio significa partida em curso.

Valores iniciais no script: saldo 150000, aluguel 65000, energia 100, humor 70, estresse 10. `Simulation.nova_partida` substitui vários deles pela origem e pela região escolhidas.

`personagem` passa por `Aparencia.normalizar` ao carregar. Expressão gravada no dicionário é o id permanente ou o papel do NPC. O quadro de piscar, fala e respiração não é campo do save.

`from_dict` converte números do JSON com `int()`. Listas aninhadas de contrato, extrato, contas e folhas também são normalizadas.

Dia 1 é segunda. O minuto começa em `GameClock.INICIO_DIA` (420, 07:00) e o dia jogável termina em 1380 (23:00).
