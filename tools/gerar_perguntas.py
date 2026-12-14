# Gera data/perguntas.json. A alternativa certa é sempre a primeira aqui; o jogo embaralha.
# tipo: "conceito" (saber) ou "fluxo" (o que fazer numa situação de trabalho)
import json, sys

Q = []
def q(stack, nivel, tipo, enunciado, certa, erradas, explicacao):
    Q.append({"stack": stack, "nivel": nivel, "tipo": tipo, "enunciado": enunciado,
              "opcoes": [certa] + erradas, "explicacao": explicacao})

# ---------------- GERAL (vale para qualquer vaga) ----------------
G = "geral"
q(G, "junior", "conceito", "O que o git commit faz?",
  "Grava as mudanças preparadas no histórico local",
  ["Envia o código direto pra produção", "Pede desculpas formais ao time", "Apaga a branch de outra pessoa"],
  "O commit grava no repositório local. Para mandar ao servidor é o push.")
q(G, "junior", "conceito", "Qual a diferença entre git pull e git fetch?",
  "O fetch só baixa as mudanças; o pull baixa e junta na sua branch",
  ["Nenhuma, é sinônimo de marketing", "O fetch busca café, o pull busca problemas", "O pull só funciona às sextas"],
  "fetch atualiza as referências remotas; pull faz fetch e depois merge ou rebase.")
q(G, "junior", "fluxo", "Primeiro dia na empresa e o projeto não roda na sua máquina. O que você faz?",
  "Lê o README, tenta o passo a passo e pergunta ao time mostrando o erro",
  ["Formata o notebook", "Diz na daily que roda, sim", "Reescreve o projeto em outra linguagem"],
  "Pedir ajuda com o erro em mãos e o que você já tentou economiza tempo de todo mundo.")
q(G, "junior", "conceito", "Numa sprint, o que é a daily?",
  "Uma reunião curta para alinhar o que foi feito, o que vem e os bloqueios",
  ["Uma reunião de 2 horas sobre o fim de semana", "O dia em que o deploy é proibido", "Um café obrigatório com o chefe"],
  "A daily deve ser curta e focada em bloqueios. Ao menos na teoria.")
q(G, "junior", "conceito", "O que é um code review?",
  "Outra pessoa revisa seu código antes de entrar na branch principal",
  ["Uma avaliação do seu salário", "Um review do restaurante do almoço", "Quando o código revisa você"],
  "Revisão de código pega bugs cedo e espalha conhecimento no time.")
q(G, "pleno", "fluxo", "Você achou um bug grave no código de um colega na véspera da entrega. O que faz?",
  "Avisa o colega e o time com o passo a passo para reproduzir",
  ["Corrige escondido e leva o crédito", "Posta no grupo da empresa com print", "Ignora, a culpa não é sua"],
  "Bug compartilhado cedo e sem caça às bruxas é o mais barato de corrigir.")
q(G, "pleno", "conceito", "Para que serve um merge request (pull request)?",
  "Propor mudanças numa branch e discutir antes de juntar",
  ["Pedir aumento por escrito", "Juntar duas empresas", "Fazer merge sem ninguém ver"],
  "É o lugar do review, dos testes automáticos e da conversa sobre a mudança.")
q(G, "pleno", "fluxo", "O PO pediu \"só um botãozinho\" no meio da sprint. O que você faz?",
  "Estima, mostra o impacto na sprint e decide com o time e o PO",
  ["Faz no fim de semana sem contar", "Aceita e corta os testes", "Finge que não leu a mensagem"],
  "Escopo novo tem custo. Deixar visível evita sprint estourada e hora extra escondida.")
q(G, "pleno", "conceito", "O que é débito técnico?",
  "Atalhos no código que deixam mudanças futuras mais caras",
  ["Dívida do cartão corporativo", "O valor do notebook descontado do salário", "Um tipo de cartão de crédito para devs"],
  "Débito técnico tem juros: quanto mais tempo, mais caro mexer.")
q(G, "senior", "fluxo", "O time vive apagando incêndio e não entrega o planejado. Como sênior, o que você propõe?",
  "Medir de onde vêm os incidentes e reservar tempo da sprint para atacar as causas",
  ["Mais horas extras até melhorar", "Trocar todo o framework", "Proibir deploy para sempre"],
  "Dado na mão (origem dos incidentes) transforma reclamação em prioridade de backlog.")
q(G, "senior", "conceito", "Num pós-mortem de incidente, o objetivo principal é:",
  "Entender as causas e evitar que se repita, sem procurar culpado",
  ["Descobrir quem errou e demitir", "Escrever um texto bonito para o cliente", "Provar que o front-end quebrou tudo"],
  "Pós-mortem sem culpa incentiva as pessoas a contarem o que realmente aconteceu.")
q(G, "senior", "fluxo", "Um júnior está travado há dois dias e não pediu ajuda. O que você faz?",
  "Chama para parear, entende o bloqueio e combina de ele pedir ajuda mais cedo",
  ["Reclama na daily", "Faz a tarefa por ele em silêncio", "Espera ele pedir demissão"],
  "Mentorar é parte do trabalho do sênior. Parear resolve o problema e ensina o caminho.")
q(G, "senior", "conceito", "O que é uma ADR (Architecture Decision Record)?",
  "Um registro curto de uma decisão de arquitetura, com contexto e consequências",
  ["Um app de delivery para arquitetos", "Um alarme de deploy remoto", "Uma reunião anual de diretoria"],
  "ADR responde \"por que fizemos assim?\" anos depois, quando ninguém lembra.")
q(G, "senior", "fluxo", "O chefe quer reescrever o sistema inteiro do zero. Qual sua recomendação?",
  "Migrar por partes, substituindo módulos aos poucos com o sistema no ar",
  ["Reescrever tudo em 2 semanas", "Parar a empresa por 6 meses", "Usar a linguagem da moda do momento"],
  "Reescrita total é arriscada. Estrangular o legado aos poucos entrega valor no caminho.")

# ---------------- FRONT-END ----------------
F = "front"
q(F, "junior", "conceito", "Em HTML, qual tag é usada para um link?",
  "<a>", ["<link>", "<href>", "<clique-aqui>"],
  "A tag <a> com o atributo href cria links. A <link> é para CSS e afins.")
q(F, "junior", "conceito", "No CSS, o que o display: flex faz?",
  "Organiza os filhos em linha ou coluna com alinhamento flexível",
  ["Deixa o site mais rápido", "Faz o texto piscar", "Contrata um designer"],
  "Flexbox distribui e alinha elementos em uma direção.")
q(F, "junior", "conceito", "Em JavaScript, qual a diferença entre == e ===?",
  "O === compara valor e tipo; o == converte os tipos antes",
  ["Nenhuma, o terceiro igual é enfeite", "O === é mais lento por ter mais caractere", "O == só funciona em segunda-feira"],
  "Por isso 0 == \"0\" é true e 0 === \"0\" é false.")
q(F, "junior", "fluxo", "O botão funciona no seu navegador mas não no do cliente. Primeiro passo?",
  "Perguntar navegador e versão e reproduzir com o console aberto",
  ["Dizer que na sua máquina funciona", "Pedir para o cliente trocar de computador", "Remover o botão"],
  "Reproduzir o ambiente do usuário e olhar o console mostra o erro real.")
q(F, "junior", "conceito", "No React, o que é uma prop?",
  "Um valor que o componente pai passa para o filho",
  ["Uma propina para o code review", "Um tipo de CSS", "Um bug que propaga"],
  "Props descem do pai para o filho e são só leitura no filho.")
q(F, "pleno", "conceito", "No React, quando o useEffect com array de dependências vazio roda?",
  "Uma vez, depois que o componente aparece na tela",
  ["A cada tecla digitada", "Nunca, array vazio desliga o efeito", "Só em produção"],
  "Com [] ele roda após a montagem (e a limpeza na desmontagem).")
q(F, "pleno", "conceito", "O que é CORS?",
  "Uma regra do navegador que controla requisições entre origens diferentes",
  ["Um framework de CSS", "Um tipo de cookie", "Um erro que o back-end inventa para culpar o front"],
  "O servidor precisa autorizar a origem com os cabeçalhos Access-Control-Allow-*.")
q(F, "pleno", "fluxo", "A tela de listagem trava com 10 mil itens. O que você tenta primeiro?",
  "Paginar ou virtualizar a lista para renderizar só o que aparece",
  ["Pedir um computador mais forte ao usuário", "Colocar um spinner eterno", "Apagar 9 mil itens"],
  "Virtualização desenha só os itens visíveis e resolve a maioria dos casos.")
q(F, "pleno", "conceito", "Por que usar a tag <button> em vez de uma <div> clicável?",
  "O botão já vem com foco, teclado e leitor de tela funcionando",
  ["A div é mais bonita", "Não tem diferença", "O botão gasta menos bateria"],
  "Acessibilidade de graça: Tab, Enter, Espaço e o papel certo para leitores de tela.")
q(F, "senior", "conceito", "O que mede a métrica LCP (Largest Contentful Paint)?",
  "Quanto tempo o maior elemento visível leva para aparecer",
  ["O tamanho do maior arquivo CSS", "Quantas pessoas viram o site", "O tempo do maior deploy"],
  "LCP é uma das Core Web Vitals e mede a sensação de carregamento.")
q(F, "senior", "fluxo", "Três times mexem no mesmo front gigante e vivem quebrando o código uns dos outros. Proposta?",
  "Definir fronteiras claras: módulos com donos, contratos e testes, ou micro-frontends se fizer sentido",
  ["Um único dev pode commitar", "Congelar o front por um ano", "Cada time cria seu próprio site"],
  "Fronteira e dono diminuem conflito. Micro-frontend é ferramenta, não obrigação.")
q(F, "senior", "conceito", "Qual a principal vantagem de renderizar no servidor (SSR)?",
  "Conteúdo chega pronto no primeiro carregamento, bom para SEO e telas lentas",
  ["O servidor fica mais feliz", "Dispensa JavaScript para sempre", "Deixa o CSS opcional"],
  "SSR melhora o primeiro conteúdo visível e a indexação, com custo no servidor.")

# ---------------- BACK-END ----------------
B = "back"
q(B, "junior", "conceito", "Qual verbo HTTP é usado para criar um recurso numa API REST?",
  "POST", ["GET", "DELETE", "YEET"],
  "POST cria, GET lê, PUT/PATCH atualiza e DELETE remove.")
q(B, "junior", "conceito", "O que significa o status HTTP 404?",
  "O recurso não foi encontrado",
  ["O servidor explodiu", "Deu tudo certo", "O dev está de férias"],
  "4xx é erro de quem pediu. 5xx é erro do servidor.")
q(B, "junior", "conceito", "Em SQL, o que faz SELECT * FROM clientes WHERE ativo = true?",
  "Busca todas as colunas dos clientes ativos",
  ["Apaga os clientes inativos", "Ativa todos os clientes", "Manda e-mail para os clientes"],
  "SELECT lê, WHERE filtra. Ninguém foi apagado. Desta vez.")
q(B, "junior", "fluxo", "Você rodou um UPDATE sem WHERE em produção. O que faz primeiro?",
  "Avisa o time na hora e ajuda a restaurar pelo backup",
  ["Desliga o notebook e vai almoçar", "Culpa o estagiário", "Pede demissão por e-mail"],
  "Quanto antes o time souber, menor o estrago. Lição: transação e revisão antes de mexer em produção.")
q(B, "junior", "conceito", "Em Java, o que é uma NullPointerException?",
  "Tentar usar um objeto que é null",
  ["Um ponteiro muito animado", "Um erro de internet", "Quando o Java cansa"],
  "Clássico do Java. Optional e checagens ajudam a evitar.")
q(B, "pleno", "conceito", "O que é um índice num banco de dados?",
  "Uma estrutura que acelera buscas em uma ou mais colunas",
  ["A primeira página do banco", "O sumário da documentação", "Um imposto sobre consultas"],
  "Índice acelera leitura e deixa escrita um pouco mais cara.")
q(B, "pleno", "conceito", "O que significa uma operação ser idempotente?",
  "Repetir a mesma chamada dá o mesmo resultado que fazer uma vez",
  ["Ela só funciona uma vez na vida", "Ela é muito rápida", "Ela não tem testes"],
  "Essencial com filas e retentativas: cobrar duas vezes o mesmo boleto não pode acontecer.")
q(B, "pleno", "fluxo", "A API está lenta e a tela mostra 20 consultas ao banco por requisição. O que você suspeita?",
  "Problema de N+1: uma consulta por item em vez de buscar tudo junto",
  ["O banco está de mau humor", "Falta de RAM no notebook do PO", "O front-end está clicando demais"],
  "Buscar os relacionamentos de uma vez (join ou batch) resolve o N+1.")
q(B, "pleno", "conceito", "Para que serve uma fila de mensagens (SQS, RabbitMQ, Kafka)?",
  "Desacoplar sistemas e processar trabalho de forma assíncrona",
  ["Organizar a fila do almoço", "Guardar senhas", "Substituir o banco de dados"],
  "Quem produz não precisa esperar quem consome. Picos viram fila em vez de erro.")
q(B, "senior", "conceito", "O que é uma DLQ (dead letter queue)?",
  "Uma fila para onde vão as mensagens que falharam várias vezes",
  ["A fila do RH para demissões", "Uma fila que nunca é lida", "Um erro de digitação de DQL"],
  "Ela evita que uma mensagem com problema trave a fila e permite investigar depois.")
q(B, "senior", "fluxo", "O pagamento chama um serviço externo que às vezes demora 30 segundos. Como proteger o sistema?",
  "Timeout, retentativa com espera crescente e circuit breaker",
  ["Esperar o tempo que for preciso", "Tentar de novo infinitamente na hora", "Desligar o serviço externo"],
  "Sem timeout, threads presas derrubam o sistema inteiro em efeito cascata.")
q(B, "senior", "conceito", "No teorema CAP, durante uma partição de rede o sistema precisa escolher entre:",
  "Consistência e disponibilidade",
  ["Café e pão de queijo", "Java e Kotlin", "Deploy e rollback"],
  "Com a rede partida, ou responde (pode estar desatualizado) ou espera (fica indisponível).")
q(B, "senior", "fluxo", "Um job de madrugada processa o mesmo pedido duas vezes de vez em quando. Qual correção?",
  "Tornar o processamento idempotente com uma chave única por pedido",
  ["Rodar o job só uma vez por ano", "Pedir para o cliente não comprar à noite", "Colocar um sleep de 10 segundos"],
  "Chave de idempotência transforma a segunda execução em nada.")

# ---------------- MOBILE ----------------
M = "mobile"
q(M, "junior", "conceito", "No React Native, qual componente mostra texto na tela?",
  "<Text>", ["<p>", "<span>", "<Escreve>"],
  "No React Native não existe HTML. Texto fica sempre dentro de <Text>.")
q(M, "junior", "fluxo", "O app funciona no emulador mas fecha no celular do QA. Primeiro passo?",
  "Ver o log do aparelho (Logcat ou console do Xcode) na hora do erro",
  ["Pedir para o QA comprar outro celular", "Publicar mesmo assim", "Desinstalar o emulador"],
  "O log do aparelho mostra a exceção real. Emulador não é celular de verdade.")
q(M, "junior", "conceito", "Por que não guardar senha em texto puro no armazenamento do app?",
  "Qualquer um com acesso ao aparelho ou backup consegue ler",
  ["Ocupa muito espaço", "A senha esquece", "O app fica mais lento"],
  "Use o armazenamento seguro do sistema (Keychain, Keystore) para dados sensíveis.")
q(M, "pleno", "conceito", "O que é deep link?",
  "Um link que abre uma tela específica dentro do app",
  ["Um link muito longo", "Um link para a deep web", "Um link que só funciona embaixo d'água"],
  "Deep links levam o usuário direto ao conteúdo, como um produto ou um pedido.")
q(M, "pleno", "fluxo", "A lista do app fica travando ao rolar. O que você verifica primeiro?",
  "Se está usando lista virtualizada (FlatList) e imagens otimizadas",
  ["Se o usuário está rolando rápido demais", "Se o celular está carregando", "Nada, celular é assim mesmo"],
  "Renderizar tudo de uma vez e imagens gigantes são as causas mais comuns.")
q(M, "pleno", "conceito", "Por que apps pedem permissão (câmera, localização) na hora do uso?",
  "O usuário entende o motivo e aceita mais, e as lojas exigem justificativa",
  ["Para irritar o usuário", "Porque é mais barato", "Para gastar menos bateria"],
  "Contexto aumenta a aceitação. Pedir tudo no primeiro segundo é recusa garantida.")
q(M, "senior", "conceito", "O que é uma estratégia offline-first?",
  "O app funciona com dados locais e sincroniza quando a internet volta",
  ["O app só funciona sem internet", "Desligar o Wi-Fi para testar", "Lançar primeiro na loja offline"],
  "Bom para totens e lugares com sinal ruim. A parte difícil é resolver conflitos na sincronização.")
q(M, "senior", "fluxo", "Uma versão nova do app quebrou o login e metade dos usuários já atualizou. O que fazer?",
  "Desligar o recurso por feature flag ou corrigir pelo back-end enquanto sai a versão nova",
  ["Pedir para os usuários desinstalarem", "Esperar a revisão da loja sem fazer nada", "Apagar o app da loja"],
  "App não tem rollback instantâneo. Feature flag e controle pelo servidor são a rede de segurança.")
q(M, "senior", "conceito", "Para detectar celular com root ou jailbreak, a ideia é:",
  "Proteger dados sensíveis em apps críticos, como os de banco",
  ["Bloquear quem tem celular antigo", "Aumentar as vendas", "Deixar o app mais bonito"],
  "Aparelho comprometido facilita interceptar dados. Apps financeiros costumam checar.")
q(M, "senior", "fluxo", "O app de banco precisa de login rápido sem perder segurança. Qual combinação?",
  "Biometria do sistema liberando um token guardado no armazenamento seguro",
  ["Senha 1234 para todos", "Login salvo em texto no app", "Pular o login às sextas"],
  "A biometria não envia dado biométrico ao servidor: ela só libera a chave local.")

# ---------------- DEVOPS ----------------
D = "devops"
q(D, "junior", "conceito", "O que é um container (Docker)?",
  "Um pacote com a aplicação e tudo o que ela precisa para rodar igual em qualquer lugar",
  ["Uma caixa de mudança", "Uma máquina física", "Um tipo de banco de dados"],
  "Fim do \"na minha máquina funciona\". Em tese.")
q(D, "junior", "conceito", "O que é CI (integração contínua)?",
  "Cada mudança é testada e construída automaticamente ao subir o código",
  ["Café incluso no contrato", "Uma reunião contínua", "Deploy manual toda noite"],
  "CI pega problemas cedo, a cada push.")
q(D, "junior", "fluxo", "O pipeline ficou vermelho depois do seu commit. O que faz?",
  "Abre o log da etapa que falhou e corrige antes de seguir",
  ["Desliga o pipeline", "Faz outro commit igual para ver se passa", "Muda a cor do pipeline para verde"],
  "Pipeline vermelho é aviso, não decoração. O log mostra onde quebrou.")
q(D, "pleno", "conceito", "Para que serve um rollback?",
  "Voltar para a versão anterior quando o deploy dá problema",
  ["Rolar a página para cima", "Um tipo de pão", "Apagar o histórico do git"],
  "Ter rollback rápido é o que deixa fazer deploy com frequência sem medo.")
q(D, "pleno", "conceito", "O que é infraestrutura como código (Terraform, CDK)?",
  "Descrever servidores e serviços em código versionado em vez de clicar no console",
  ["Programar dentro do servidor", "Comprar servidor pela internet", "Código que roda sem infraestrutura"],
  "Versionar a infraestrutura permite revisar, repetir e desfazer mudanças.")
q(D, "pleno", "fluxo", "O deploy de sexta às 18h quebrou produção. O que faz primeiro?",
  "Rollback para estabilizar e depois investiga com calma",
  ["Corrige direto em produção sem testar", "Vai para o happy hour", "Espera segunda-feira"],
  "Primeiro estabiliza, depois investiga. E talvez repense o deploy de sexta às 18h.")
q(D, "senior", "conceito", "O que são SLI, SLO e SLA?",
  "Indicador medido, meta interna e compromisso com o cliente",
  ["Três tipos de servidor", "Siglas de cargos de diretoria", "Níveis de café da copa"],
  "Ex.: SLI latência, SLO 99% abaixo de 300 ms, SLA com multa se cair de 99,5%.")
q(D, "senior", "fluxo", "Alerta toca de madrugada toda noite e ninguém age. O que você muda?",
  "Revisa os alertas: só alerta o que exige ação, com runbook do que fazer",
  ["Desliga o celular de plantão", "Aumenta o volume do alerta", "Contrata mais gente para ignorar"],
  "Alerta que não exige ação vira ruído e esconde o problema de verdade.")
q(D, "senior", "conceito", "O que é deploy canário?",
  "Liberar a versão nova para uma parte pequena dos usuários antes de todos",
  ["Deploy feito ao som de passarinhos", "Um deploy amarelo", "Deploy só para o chefe"],
  "Se der problema, só uma fatia pequena é afetada e o rollback é rápido.")
q(D, "senior", "fluxo", "A conta da nuvem dobrou de um mês para o outro. Como investiga?",
  "Olha o custo por serviço e por tag para achar o que cresceu",
  ["Muda de nuvem na hora", "Desliga tudo e vê o que reclama", "Pede para o financeiro não olhar"],
  "Tags por time e projeto mostram de onde vem o custo.")

# ---------------- DADOS E IA ----------------
A = "dados"
q(A, "junior", "conceito", "Em SQL, para que serve o GROUP BY?",
  "Agrupar linhas para calcular totais por grupo",
  ["Criar grupos no WhatsApp", "Ordenar por nome", "Apagar duplicados"],
  "Ex.: SELECT cidade, COUNT(*) FROM clientes GROUP BY cidade.")
q(A, "junior", "conceito", "O que é um dashboard?",
  "Um painel com indicadores e gráficos para acompanhar números",
  ["O painel do carro do chefe", "Um quadro de tarefas", "Um tipo de planilha proibida"],
  "Bom dashboard responde perguntas. Ruim, só enfeita a TV da sala.")
q(A, "junior", "fluxo", "O relatório de vendas mostra o dobro do esperado. Primeira suspeita?",
  "Linhas duplicadas por algum JOIN mal feito",
  ["O time vendeu muito, comemora", "O gráfico está otimista", "O banco gosta de exagerar"],
  "JOIN com relação de um para muitos multiplica linhas sem ninguém perceber.")
q(A, "pleno", "conceito", "O que é ETL?",
  "Extrair dados das fontes, transformar e carregar no destino",
  ["Equipe de testes local", "Um tipo de banco", "Erro técnico leve"],
  "É o caminho dos dados do sistema de origem até o data lake ou o dashboard.")
q(A, "pleno", "conceito", "Em aprendizado de máquina, o que é overfitting?",
  "O modelo decora os dados de treino e vai mal com dados novos",
  ["O modelo fica grande demais para o servidor", "Treinar o modelo na academia", "Usar dados demais"],
  "Por isso se separa treino e validação.")
q(A, "pleno", "fluxo", "O dashboard financeiro demora 40 segundos para abrir. O que você tenta?",
  "Pré-calcular os agregados e colocar cache nas consultas pesadas",
  ["Pedir paciência ao diretor", "Tirar os gráficos", "Abrir o dashboard só de manhã"],
  "Agregar antes e guardar em cache troca 40 segundos por 2.")
q(A, "senior", "conceito", "Num sistema com IA respondendo clientes, o que é RAG?",
  "Buscar documentos relevantes e passar ao modelo para ele responder com base neles",
  ["Um pano para limpar o servidor", "Treinar o modelo do zero toda noite", "Resposta automática genérica"],
  "RAG ancora a resposta em fontes da empresa e reduz invenção.")
q(A, "senior", "fluxo", "O agente de IA do atendimento está gastando o dobro do orçamento de tokens. O que faz?",
  "Mede o custo por agente e por modelo, usa modelo menor onde dá e cache do que se repete",
  ["Desliga a IA e contrata 50 pessoas", "Deixa o cliente esperando para gastar menos", "Pede desconto no boleto"],
  "Medir por agente mostra onde está o gasto. Nem toda pergunta precisa do maior modelo.")
q(A, "senior", "conceito", "Por que mascarar CPF e dados pessoais antes de mandar para um modelo de IA?",
  "Proteger dados sensíveis e cumprir a LGPD",
  ["O modelo não entende números", "Fica mais rápido", "CPF ocupa muito espaço"],
  "Dado pessoal só deve ir para onde for realmente necessário.")
q(A, "senior", "fluxo", "O modelo de recomendação piorou do nada em produção. Primeira hipótese?",
  "Os dados mudaram (drift) e o modelo ficou desatualizado",
  ["O modelo ficou triste", "Foi o front-end", "Alguém mudou a cor do botão"],
  "Monitorar a distribuição dos dados de entrada avisa antes do estrago.")

for i, p in enumerate(Q):
    p["id"] = "%s_%s_%02d" % (p["stack"], p["nivel"], i)

out = sys.argv[1] if len(sys.argv) > 1 else "perguntas.json"
json.dump({"versao": 1, "perguntas": Q}, open(out, "w"), ensure_ascii=False, indent=1)
from collections import Counter
print(len(Q), Counter((p["stack"], p["nivel"]) for p in Q))
