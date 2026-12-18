# Processo seletivo

Implementado em `core/processo_seletivo.gd` e no app Linkadão (`app_vagas.gd`).

O feed nasce com 6 vagas no dia 1. Nos dias seguintes entram de 1 a 3 vagas, e mais uma quando o lugar tem índice de vagas 70 ou mais. O teto é 12 abertas. A vaga dura de 5 a 12 dias. Vaga com processo ativo não some. A semente do save torna o feed determinístico. Tipos de empresa: startup, banco, consultoria, bigtech, agencia, agro. Eles mudam contrato, salário, tempo de resposta e ghosting. O selo "Contratação urgente" responde mais rápido. "Somos uma família" aumenta o ghosting.

Candidatura congela as condições. A empresa responde num intervalo próprio. Ghosting vira "sem resposta" após 10 dias, e a vaga pode ser tentada de novo na hora.

Teste: júnior 5 perguntas e 60%, pleno 8 e 75%, sênior 10 e 90%. O prazo acaba às 23:00 do terceiro dia. Reprovar ou perder o prazo bloqueia a mesma vaga por 30 dias. Energia abaixo de 30 reduz o tempo. Stack aumenta o tempo em 3 segundos por ponto, a partir de 25 segundos.

Aprovado: convite às 8h do dia seguinte. A entrevista em si está em [interviews.md](interviews.md).

Há 69 perguntas de teste em `data/perguntas.json` e 15 de entrevista em `data/entrevista.json`, geradas por `tools/gerar_perguntas.py` e `tools/gerar_entrevista.py`. Não edite o JSON à mão.

A cena do teste é `scenes/teste/teste_tecnico`. Título e progresso ficam em linhas separadas. Perguntas rolam. O botão Próxima fica no rodapé.
