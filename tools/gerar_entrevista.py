# Gera data/entrevista.json: perguntas da entrevista com a Lia, do RH.
# Cada alternativa mexe na impressão e no nervoso e tem a reação da recrutadora.
import json, sys

Q = []
def q(pergunta, *opcoes):
    Q.append({"pergunta": pergunta, "opcoes": [
        {"texto": t, "impressao": i, "nervoso": n, "fala": f} for (t, i, n, f) in opcoes]})

q("Pra começar, me fala um pouco de você.",
  ("Conto minha trajetória em 1 minuto e o que eu busco aqui", 12, -5, "Ótimo, bem objetivo!"),
  ("Começo pela infância e chego no ensino médio em 10 minutos", -6, 5, "Hm... vamos acelerar um pouquinho?"),
  ("Leio meu LinkedIn em voz alta", -4, 8, "Ah, isso eu já tinha lido."),
  ("Fico em silêncio esperando outra pergunta", -10, 15, "...Tudo bem aí? A câmera travou?"))
q("Por que você quer trabalhar com a gente?",
  ("Li sobre o produto e gostei de como vocês resolvem o problema X", 12, -4, "Que bom que pesquisou sobre a empresa!"),
  ("Preciso pagar o aluguel", 2, 0, "Haha, sincero. Mas além disso?"),
  ("Vi que tem ping-pong no escritório", -4, 2, "Temos, sim. E trabalho também."),
  ("Mandei currículo pra 300 vagas, essa respondeu", -8, 4, "Agradeço a sinceridade, eu acho."))
q("Me conta de um bug difícil que você resolveu.",
  ("Explico o problema, como investiguei e o que aprendi", 14, -5, "Gostei do raciocínio passo a passo."),
  ("Reiniciei o servidor e sumiu", -2, 3, "E descobriu a causa depois?"),
  ("Nunca tive bug, meu código é perfeito", -12, 6, "Interessante... anotado."),
  ("Culpo o colega que fez aquele código", -10, 4, "E como vocês resolveram juntos?"))
q("Qual o seu maior defeito?",
  ("Às vezes demoro a pedir ajuda, e estou trabalhando nisso", 10, -3, "Autoconhecimento conta muito."),
  ("Sou perfeccionista demais", -3, 2, "Essa resposta eu ouço todo dia, viu."),
  ("Não tenho defeitos", -10, 5, "Hmm. Todo mundo tem algum."),
  ("Chego atrasado, mas compenso indo embora cedo", -12, 3, "...Vou fingir que não ouvi essa."))
q("Como você lida com prazo apertado?",
  ("Priorizo com o time, aviso cedo o que não vai caber e entrego o essencial", 12, -3, "Isso é maturidade."),
  ("Viro a noite tomando energético", -4, 6, "Não queremos ninguém em burnout aqui. Em tese."),
  ("Corto os testes pra ganhar tempo", -8, 3, "Isso costuma sair caro depois."),
  ("Peço pro prazo mudar sozinho", -6, 4, "Prazo raramente muda sozinho."))
q("Você discordou de alguém do time. O que faz?",
  ("Converso com dados e argumentos e, se o time decidir diferente, sigo junto", 12, -3, "Discordar e seguir junto, perfeito."),
  ("Faço do meu jeito escondido", -10, 4, "Isso dá conflito, né?"),
  ("Fico quieto e reclamo depois no almoço", -6, 3, "Entendo... mas comunicação é importante."),
  ("Mando um áudio de 7 minutos", -4, 2, "Haha, prefiro texto, mas ok."))
q("Onde você se vê daqui a 5 anos?",
  ("Mais sênior, ajudando outras pessoas e resolvendo problemas maiores", 10, -2, "Ótima visão de crescimento."),
  ("Na sua cadeira", 0, 4, "Haha, ambicioso! Gostei. Acho."),
  ("Morando na praia sem trabalhar", -2, 0, "Não te culpo."),
  ("Não sei nem onde me vejo amanhã", -6, 6, "Sem problema, vamos com calma."))
q("Como você aprende uma tecnologia nova?",
  ("Documentação oficial, um projeto pequeno e pergunto pra quem sabe", 12, -3, "Bem prático, gostei."),
  ("Assisto vídeo em 2x até pegar no sono", -2, 2, "Funciona pra algumas pessoas."),
  ("Espero a empresa pagar um curso", -4, 2, "A gente tem verba, mas a iniciativa conta."),
  ("Peço pra IA fazer tudo e não leio", -8, 3, "Hm, e quando dá errado?"))
q("Você trabalha bem em equipe?",
  ("Sim, por exemplo: pareei com um colega e entregamos antes", 10, -3, "Exemplo concreto, ótimo."),
  ("Trabalho melhor sozinho, de fone, sem falar com ninguém", -6, 2, "Aqui tem bastante colaboração..."),
  ("Depende de quem for do time", -2, 2, "Justo, mas e no geral?"),
  ("Só se não tiver reunião", -4, 1, "Temos algumas reuniões. Muitas, na verdade."))
q("O que você faz quando não sabe uma resposta no trabalho?",
  ("Digo que não sei, pesquiso e volto com a resposta", 12, -4, "Honestidade é ouro."),
  ("Invento alguma coisa com confiança", -10, 5, "Isso é perigoso em produção."),
  ("Mudo de assunto", -6, 4, "Percebi, haha."),
  ("Fico em pânico", -4, 10, "Respira. Aqui ninguém sabe tudo."))
q("Qual sua pretensão salarial?",
  ("Digo uma faixa coerente com o mercado e com a vaga", 10, -2, "Faixa realista, dá pra conversar."),
  ("O que vocês pagarem tá bom", -2, 2, "Cuidado pra não se desvalorizar."),
  ("Um milhão por mês e um carro", -8, 2, "Hahaha. Não."),
  ("Fico vermelho e não respondo", -4, 8, "Pode pensar e me mandar depois."))
q("Já trabalhou remoto? Como se organiza?",
  ("Rotina com horários, tarefas visíveis no quadro e comunicação clara", 12, -3, "Organizado, ótimo."),
  ("Trabalho de pijama na cama", -3, 1, "Confortável, pelo menos."),
  ("Fico online no Slack e vou à praia", -10, 3, "...Anotado."),
  ("Me perco, mas meu cachorro me lembra das reuniões", 2, 1, "Haha, que bom ter ajuda!"))
q("Alguma pergunta para mim?",
  ("Como é o dia a dia do time e como medem sucesso aqui?", 12, -4, "Ótima pergunta! Deixa eu te contar..."),
  ("Quando são as férias?", -4, 2, "Depois de 12 meses, como manda a lei."),
  ("Não, nenhuma", -6, 2, "Ok... pena, sempre gosto de perguntas."),
  ("Posso levar meu pet pro escritório?", 2, 0, "Haha, na sexta pode!"))
q("Conta uma vez em que você errou feio.",
  ("Conto o erro, o que fiz para corrigir e o que mudei depois", 12, -4, "Assumir o erro mostra maturidade."),
  ("Nunca errei", -12, 6, "Hmm, todo mundo erra."),
  ("Subi direto em produção numa sexta, mas foi culpa do processo", -2, 4, "E o que você mudaria no processo?"),
  ("Prefiro não falar disso", -6, 6, "Tudo bem... mas seria legal saber."))
q("Por que deveríamos contratar você e não outra pessoa?",
  ("Mostro como minha experiência resolve o que a vaga pede", 12, -3, "Bem conectado com a vaga."),
  ("Porque eu preciso mais", -4, 4, "Entendo, mas o que você traz para o time?"),
  ("Sou barato", -6, 2, "Valor não é só preço..."),
  ("Os outros candidatos são piores", -10, 3, "Você nem conhece eles!"))

out = sys.argv[1] if len(sys.argv) > 1 else "entrevista.json"
json.dump({"versao": 1, "perguntas": Q}, open(out, "w"), ensure_ascii=False, indent=1)
print(len(Q), "perguntas")
