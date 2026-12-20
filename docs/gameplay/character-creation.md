# Criação de personagem

`scenes/novo_jogo` tem cinco etapas: personagem, pet, origem, região e confirmação. Em seguida, `mudanca` mostra a quitinete e segue para a casa.

A etapa de personagem grava sexo, corpo, altura, cabelo, barba, óculos, pele e roupa em `escolhas["personagem"]`. O novo jogo força cabelo `curto`, peça `camiseta`, barba `nenhuma` e `cores_personalizadas` vazio. `Catalogo.personagem_padrao()` ainda nasce `baguncado` com moletom para saves e testes do `BonecoDev` não quebrarem. Esse padrão antigo não é um paper doll completo.

A vitrine da criação usa `FiguraPersonagem` quando a combinação tem PNG. Caso contrário, `RetratoDev` e o aviso de pintura antiga.

Origens em `Catalogo.ORIGENS`: faculdade, bootcamp, autodidata. Regiões em grupos brasil, latam, eua e europa. Aluguel, salário de referência, custo e moeda vêm da região. A Paraíba é o lugar inicial do script de estado; a partida nova usa a escolha do jogador.

Pets: nenhum, peixe, gato, cachorro, com raças em `Catalogo.RACAS`. Pet vazio significa sem pet. A prévia usa `FiguraPersonagem` e `CompositorPet`. O peixe continua com id `peixe`. A partida nova inicializa os déficits do pet. O nome do dev é obrigatório. O nome do pet é obrigatório quando há animal, inclusive o peixe. Sem pet não pede nome. `ValidacaoNovoJogo` bloqueia avanço e confirmação. Os cartões mostram bônus e ônus só como proposta do ADR 0011, sem conceder ponto. A pose de contato do pacote V2 está no disco e ainda não entra no palco: o alinhamento não foi aprovado, então a figura frontal permanece e o pet anima sozinho.
