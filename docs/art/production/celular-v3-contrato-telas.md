# Contrato visual — aplicativos do celular

Viewport base 844×390. Nearest. Controles Godot reais, camadas, fontes e paleta já aprovadas. O aparelho paisagem não altera a orientação do jogo. O conteúdo de cada app real fica em 548×204, com cabeçalho e navegação exteriores à área.

## Início (vertical)

Hora, bateria conforme fonte atual do jogo, atalhos reais e indicadores apenas quando há dados reais. Grade 3×3; página 1 com Linkadão, Contratos, Banco, Mensagens, Agenda, Saúde, Expediente, Garagem e Imóveis (bloqueado). Página 2: Casa, Mochila, AbreFácil, Estudos e Evolução (indisponíveis). Página 2 não cria novas rotas. Use ícone, rótulo, foco, seleção e indicação de bloqueio. Páginas por setas e, opcionalmente, swipe sem conflitar com clique; botão fechar sempre acessível. Sem fundo rosa, sem mãos antigas gigantes.

## Aplicativos (paisagem)

| Rótulo | Rota | Conteúdo indispensável | Interação |
|---|---|---|---|
| Linkadão | vagas | Marca já integrada; cargos, empresas fictícias, requisitos, remuneração, pontos positivos/negativos e status, conforme catálogo vigente | Filtros, detalhes, candidatar, voltar |
| Contratos | empregos | Propostas e contratos existentes, dados e estado reais | Ações já disponíveis, sem duplicar Linkadão |
| Expediente | trabalho | Trabalho e estado atual, mensagens satíricas do catálogo | Iniciar/continuar trabalho conforme fluxo real |
| Banco | banco | Saldo, contas, transações e valores do save | Ações financeiras existentes |
| Mensagens | mensagens | Mensagens existentes, não lidas e remetentes | Abrir conversa; ações existentes |
| Agenda | agenda | Compromissos, eventos, datas do relógio real | Seleção/navegação existente |
| Saúde | saude | Energia, humor, estresse e cuidados atuais, incluindo pet quando aplicável | Ações existentes; não inventar novas |
| Garagem | transporte | Transportes e custos vindos do catálogo/save | Ações existentes |

Os rótulos podem ajustar-se ao espaço, sem alterar a rota ou as regras. Nenhum dado fixo apresentado como real. Nomes satíricos não devem usar logos reais. Mostrar popup com contraste, bloqueio de interação de fundo, ação clara e foco, respeitando os modais existentes. Contagem real de vagas e notificações; humor em mensagens do catálogo, por exemplo “A vaga pede 5 anos de uma tecnologia que nasceu ontem” — apenas se contextualizado com os dados, nunca como promessa de nova mecânica.

## Animações

Abrir: personagem consulta smartphone quando existe pose aprovada da aparência, overlay escurece a casa, aparelho entra sem deslocar a raiz do personagem. Consulta: pose existente alterna discretamente. Toque e guarda: usar as poses somente se aprovadas; fallback mantém paper doll personalizado. Trocar home/app: transição curta por crossfade, sem deformar o aparelho e sem reinicializar dados. Fechar: fechar overlay e retornar à casa com mesma posição e aparência. Reduzir movimento: transições instantâneas, sem brilho/respiração visual extra. Pausa e relógio conforme contrato atual do jogo.

## Ordem de camadas

Mundo (estrutura/móveis/porta/personagem/pet), HUD da moradia, escurecimento e bloqueador, celular (carcaça e controles), popups do celular. Nenhum sprite do mundo pode atravessar a tela do app. O HUD não pode ficar acima do telefone. Não mover móveis para resolver um erro de z-order.
