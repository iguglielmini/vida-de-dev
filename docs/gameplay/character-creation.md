# Criação de personagem

`scenes/novo_jogo` tem cinco etapas: personagem, pet, origem, região e confirmação. Em seguida, a introdução roda na própria quitinete jogável (`scenes/casa`, ver [moradias](../art/moradias.md#introdução-de-partida-nova)). `scenes/mudanca` ficou só como rollback.

A etapa de personagem grava sexo, corpo, altura, cabelo, barba, óculos, pele e roupa em `escolhas["personagem"]`. O novo jogo força cabelo `curto`, peça `camiseta`, barba `nenhuma` e `cores_personalizadas` vazio. `Catalogo.personagem_padrao()` ainda nasce `baguncado` com moletom para saves e testes do `BonecoDev` não quebrarem. Esse padrão antigo não é um paper doll completo.

A vitrine da criação usa `FiguraPersonagem` quando a combinação tem PNG. Caso contrário, `RetratoDev` e o aviso de pintura antiga. `AncorasPalcoNovoJogo` posiciona o estúdio, o personagem, o pet e a fumaça a partir das âncoras da arte. Sem pet, o dev fica no centro do palco, com os pés em `chao_palco`. Com pet terrestre, o par fica centralizado e o animal permanece no mesmo chão, perto do personagem. A fumaça sobe da caneca e não acompanha a figura. Na etapa de personagem, o nome do dev fica no cabeçalho. Na etapa de pet, o palco fica só com a apresentação; o nome do animal fica no painel, abaixo da descrição da raça. Sortear e Resetar mudam só a aparência e preservam o nome.

Origens em `Catalogo.ORIGENS`: faculdade, bootcamp, autodidata. Regiões em grupos brasil, latam, eua e europa. Aluguel, salário de referência, custo e moeda vêm da região. A Paraíba é o lugar inicial do script de estado; a partida nova usa a escolha do jogador.

Pets: nenhum, peixe, gato, cachorro, com raças em `Catalogo.RACAS`. Pet vazio significa sem pet. A prévia usa `FiguraPersonagem` e `CompositorPet`. O peixe continua com id `peixe`. A partida nova inicializa os déficits do pet. O nome do dev é obrigatório. O nome do pet é obrigatório quando há animal, inclusive o peixe. Sem pet não pede nome. Origem e região também precisam de escolha válida. `ValidacaoNovoJogo` bloqueia avanço e confirmação. O fluxo já abre com bootcamp e Paraíba selecionados.

Quando a validação falha, `PopupNotificacao` mostra o erro no centro da tela, escurece o fundo e impede o avanço. O popup só apresenta título e mensagem. As regras continuam em `ValidacaoNovoJogo`. Ao fechar, o foco volta ao campo inválido e o campo fica destacado. Os dados preenchidos permanecem. Sem pet, o popup do nome do animal não aparece.

Mensagens atuais:

- Nome do dev: título `Opa, Dev!` e texto `Todo dev precisa de um nome, até no Slack.`
- Nome do pet: título `Seu companheiro precisa de um nome!` e texto `Nem seu pet merece uma variável sem nome.`
- Origem: título `Toda carreira tem um começo!` e texto `Escolha como você entrou nesse universo de bugs e reuniões.`
- Região: título `Onde vamos fazer deploy?` e texto `Escolha onde sua carreira vai começar.`

Os cartões mostram bônus e ônus só como proposta do ADR 0011, sem conceder ponto. A pose de contato entra só no piloto `m_musculoso_alto_moletom` com Pug, Laranja ou peixe. Fora dessa combinação, a figura frontal permanece. Sem pose compatível, o aquário fica no cartão e não no chão do palco. As 69 geometrias sem pose de contato continuam pendentes. O popup de validação e a composição do palco são candidatos e ainda não têm aceite visual.

## Depois da criação: distribuição inicial

A criação não ganhou etapa nova. Os pontos da origem são distribuídos na própria quitinete, logo depois da chegada (ou de Pular), em "Defina suas habilidades". Detalhes em [career-progression.md](career-progression.md#nível-xp-e-atributos-evolução-v1-candidato).
