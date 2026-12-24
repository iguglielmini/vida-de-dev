# Minigames

`core/desafios_trabalho.gd` e `ui/computador_trabalho.gd`.

Há três atividades por especialidade: front, mobile, back, devops e dados. Cada uma tem quatro alternativas embaralhadas: uma correta, uma parcial com bug e duas erradas. Front e mobile mostram prévia. Back e dados mostram comando. DevOps monta três nós e acumula o erro das etapas.

O ticket vai para andamento ao ser pego, para revisão depois da solução correta ou parcial, e só conclui com revisão correta. Parcial marca BUG e não conta entrega. A variante acompanha o ticket entre sprints.

Cada desafio dura 60 minutos de jogo, mais 30 com o poder de tempo. O prazo corre fora da tela. A pausa do jogo pausa o cronômetro. O tempo de decisão conta no bloco de 90 minutos.

Habilidades vão de 0 a 5. N1 elimina um erro. N2 dá +30 minutos. N3 elimina um erro e a alternativa com bug. N5 de dados libera a Claudete, que responde certo. Cada poder vale uma vez por desafio. O nível lê o maior entre a stack congelada e o atributo da Evolução ÷ 20. Mobile usa Front-end e Dados usa IA só nesse adaptador; isso não converte stack nem torna as especializações equivalentes.

A contratação congela a stack. Um desafio antigo mantém as alternativas até ser respondido.

Durante o desafio, se a combinação for paper doll, um recorte de 56×52 mostra o rosto do jogador. Esse recorte pisca. Não é a vez de fala.

## Planejado para a V1 (não implementado)

Minigames de IA e QA, estagiário, dificuldade da tarefa separada do cargo e XP por tarefa. Os desafios de Mobile e Dados continuam. Ver [ADR 0018](../decisions/v1/0018-remoto-e-minigames.md). Área de estudos com perguntas e XP: [ADR 0019](../decisions/v1/0019-estudo-e-banco-de-questoes.md).
