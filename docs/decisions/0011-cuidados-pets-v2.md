# ADR 0011 — Sistema RPG de Pets: Atributos, Responsabilidades, Necessidades e Interações Contextuais

## Contexto

Os pets V2 estão no jogo como candidato. Há nove variantes: peixe, quatro gatos e quatro cães. O save guarda tipo, raça, nome e necessidades. O id do peixe continua `peixe`. A arte usa `peixinho`. Sem pet, `s.pet` fica vazio.

A integração candidata de 2026-12-19 deixou a suíte em 243 testes, 0 falhas. As animações cobrem, conforme a espécie, caminhada, descanso, alimentação, hidratação, carinho, latido, miado, sono e natação. `CompositorPet` apresenta o animal. `FiguraPersonagem` apresenta o dev. `NecessidadesPet` é a fonte única das necessidades em `s.pet.necessidades`. O schema do save é 14. Saves anteriores recebem os déficits iniciais, sem punição retroativa.

O motor `ComportamentoPetV2` já avalia o candidato autônomo na casa e na mudança. Cães e gatos passeiam na faixa atual. O peixe nada no aquário. Cuidar do pet no app Saúde dispara carinho ou observar. `Consequencias.EFEITOS_PET` já aplica humor, estresse e energia ao acordar, por raça. A alimentação e a hidratação autônomas dependem de uma definição futura de disponibilidade de recursos. Hoje a casa não autoriza comida nem água. O aceite visual e o aceite de gameplay ainda estão pendentes.

O catálogo real de habilidades do jogador é `s.stacks`: `front`, `back`, `mobile`, `devops` e `dados`, de 0 a 5. Energia, humor e estresse são os atributos emocionais. Confiança pertence à jornada. Não existem no código Networking, Resiliência, Comunicação, Foco, Criatividade, Lógica, Negociação, Organização nem Paciência.

A etapa Pet do Novo Jogo V2 pede nome obrigatório quando há animal. A prévia anima o pet com `CompositorPet`. Os bônus exibidos continuam proposta.

A prioridade do projeto continua sendo a direção artística, as interfaces, os cenários e as animações. A implementação das novas regras de pet fica adiada até aprovação específica.

Este arquivo já registrava o sistema de cuidados, recursos e comportamentos autônomos. A proposta de RPG amplia o mesmo ADR. Não há segundo documento para a mesma decisão.

## Problema

O pet ainda pode ser lido como enfeite. A escolha da raça já tem texto satírico e efeito diário, mas não apresenta bônus de habilidade, responsabilidade clara nem pedido contextual durante a carreira. Sem um registro, a próxima entrega pode inventar atributo paralelo, duplicar necessidade, criar compositor novo ou tratar proposta de balanceamento como regra aprovada.

## Decisão

Este ADR fica **PROPOSTO**. Ele não aprova regra nova, preço, penalidade, atributo, inventário, balão, interface nem mudança de save.

O estado atual permanece o candidato já integrado. Nenhuma funcionalidade nova de pet entra enquanto a prioridade visual estiver vigente, salvo tarefa explícita do proprietário.

Quando a implementação for aprovada, o sistema deverá seguir estas diretrizes:

- `NecessidadesPet` continua a fonte única das necessidades.
- `CompositorPet` continua o apresentador do pet.
- `FiguraPersonagem` continua o compositor do dev. Pose nova respeita o Paper Doll aprovado. Não substituir o personagem personalizado por sprite genérico.
- Relógio, economia, persistência e catálogo de habilidades continuam os atuais.
- Não criar inventário, economia, relógio, compositor ou sistema de atributos paralelo.
- Preservar os IDs existentes, inclusive `peixe` no save.
- Bônus, se um dia existirem, aplicam-se de maneira idempotente: carregar save, trocar de cena ou remontar a interface não soma de novo.
- Campo novo sobe `SCHEMA_VERSION`, com `to_dict`, `from_dict` e passo em `migrar`.
- Respeitar pausa e redução de movimento.
- Recusar um pedido não gera punição imediata nem desproporcional. A necessidade permanece e pode ser atendida depois.
- Consequência, se houver, é gradual. O pet não vira experiência punitiva nem repetitiva.
- Registrar decisão ainda não definida como pendência.

## Objetivo proposto

O pet deixa de ser só decoração. Cada animal teria personalidade, vantagem, responsabilidade e comportamento capazes de influenciar a carreira. A escolha seria uma decisão de RPG, com benefício e ônus particulares. Sem pet, não há bônus nem responsabilidade de pet.

## Proposta de bônus e ônus

Todos os valores abaixo são proposta de balanceamento. Não estão no código.

| Raça | Id no save | Bônus proposto | Ônus proposto | Personalidade proposta |
|---|---|---|---|---|
| Caramelo | `caramelo` | +2 Networking | solicita passeios com frequência | sociável e aventureiro |
| Pug | `pug` | +2 Resiliência | solicita atenção e carinho | companheiro nas dificuldades |
| Golden | `golden` | +2 Comunicação | precisa brincar e gastar energia | amigável e colaborativo |
| Salsicha | `salsicha` | +2 Foco | solicita brincadeiras | persistente e curioso |
| Laranja | `laranja` | +2 Criatividade | pode interromper o expediente | imprevisível e brincalhão |
| Frajola | `frajola` | +2 Lógica | solicita brincadeiras | investigador de bugs |
| Siamês | `siames` | +2 Negociação | mia quando deseja atenção | comunicativo e exigente |
| Persa | `persa` | +2 Organização | precisa de escovação | tranquilo e organizado |
| Peixinho | `peixe` | +2 Paciência | alimentação e manutenção do aquário | companheiro silencioso no trabalho |
| Sem pet | vazio | nenhum | nenhuma | — |

Validação contra o catálogo real: nenhum desses nove nomes de bônus existe em `s.stacks` nem nos atributos emocionais. Antes de implementar, o proprietário decide se o bônus mapeia para stack, humor, estresse, energia ou confiança já existentes, ou se o catálogo ganha atributo novo. Mapear ou criar atributo sem essa decisão fica proibido. Não criar sistema paralelo de atributos.

O efeito diário atual de humor, estresse e energia permanece o comportamento vigente até essa revisão.

## Necessidades

Já persistidas no schema 14, em déficit de 0 a 100:

| Necessidade | Cão e gato | Peixe |
|---|---|---|
| Fome | sim | sim |
| Sede | sim | não |
| Atenção | sim | não |
| Cansaço | sim | não |

Propostas ainda não persistidas: passeio, brincadeira, higiene, escovação e manutenção do aquário.

Avaliação, ainda sem aprovação:

- Passeio pode nascer de atenção, cansaço e personalidade do cão, sem medidor novo, ou exigir déficit próprio. Pendente.
- Brincadeira pode nascer de atenção e cansaço. Pendente.
- Escovação do persa pode ser marca diária, no estilo da ação de Saúde, sem déficit contínuo. Pendente.
- Higiene e manutenção do aquário podem ser prazo desde o último cuidado, ou déficit persistido. Pendente.
- Só persiste o que o relógio e o save precisarem lembrar depois de fechar o jogo. O resto deriva de `NecessidadesPet`.

O comportamento proposto segue necessidade, personalidade e espécie. Um único animal não mostra vários balões ao mesmo tempo. A política de prioridade ainda precisa ser fechada; o candidato atual já usa beber, comer, vocal, dormir, passear e descansar.

## Balões de pensamento

Proposta visual, não implementada. Quando o pet desejar algo, um balão em pixel art aparece acima dele.

| Pedido | Ícone proposto |
|---|---|
| Fome | pote de ração |
| Sede | pote de água |
| Carinho | coração |
| Passeio | coleira |
| Brincadeira | bolinha |
| Descanso | ZZZ |
| Escovação | escova |
| Alimentação do peixe | recipiente de ração |
| Limpeza do aquário | bolhas e aquário |

O balão teria animação sutil, âncora no pet, clique e toque, respeito a pausa e a redução de movimento, e sumiria quando a necessidade fosse atendida. Não pode cobrir os controles da casa. Um animal, um balão.

## Interface de decisão

Proposta, não implementada. Tocar no balão abriria um painel contextual com nome do pet, necessidade, texto satírico, tempo, custo, benefício e consequência possível.

Exemplo de tom, não de texto aprovado: "Deploy quer passear!" / "Seu colega de quatro patas está cansado de trabalhar remotamente."

Ações propostas: atender agora; agora não. Recusar não pune na hora. A necessidade continua ativa.

## Integração com a vida do dev

Proposta: o pedido pode surgir no expediente remoto, no estudo, na reunião, no freela, no descanso e na atividade doméstica. O exemplo de desenho é a entrega urgente contra o passeio do cachorro. Freela ainda não é jogável; o pedido nessa fase espera essa mecânica.

## Animações propostas

Não produzidas nesta decisão. Poses do dev, todas no Paper Doll aprovado:

- acariciar cachorro e acariciar gato
- segurar o aquário
- alimentar o pet
- abastecer o pote de água
- escovar o pet
- brincar com o pet
- passear com o cachorro
- limpar o aquário

Reações do animal já parcialmente candidatas: rabo, felicidade, latido, miado, sono, alimentação, hidratação, natação e carinho. Brincadeira ainda não tem ciclo próprio.

Efeitos propostos: corações, balões, partículas pequenas e indicador de satisfação. Tudo respeita reduzir movimento e pausa.

## Novo Jogo

O redesign visual do Novo Jogo V2 já mostra sprite, raça, texto satírico, proposta de bônus e ônus, e prévia com o pet animado. O nome do pet passou a ser obrigatório quando há animal. Os +2 continuam proposta: não entram em `s.stacks`. O contato no palco é piloto experimental de uma geometria, ainda sem aceite.

## Fases futuras

A implementação das novas regras espera aprovação específica. Ordem proposta:

1. Refinamento visual das interfaces.
2. Produção dos assets e animações.
3. Balões interativos.
4. Decisões contextuais.
5. Recursos e cuidados.
6. Bônus de RPG.
7. Balanceamento e testes de gameplay.

As fases 1 e 2 cabem na prioridade visual. As fases 3 a 7 não começam sem aprovação.

## Alternativas

Criar o ADR 0012 para o mesmo sistema. Fica de fora: duplicaria a decisão do 0011.

Implementar agora bônus, balões e cuidados. Fica de fora enquanto a prioridade for visual e o ADR estiver PROPOSTO.

Criar Networking, Foco e os demais nomes como atributos novos sem revisar o catálogo. Fica de fora: o catálogo real só tem as cinco stacks e os atributos emocionais.

Liberar comida e água de graça, sem decisão do proprietário. Fica de fora.

## Consequências

O candidato atual continua jogável como está. A casa continua sem autorizar consumo autônomo. O app Saúde continua com a ação diária já existente. Os textos de raça e `EFEITOS_PET` continuam os do código.

Pendências que este ADR não fecha:

- Aceite visual dos pets V2, das animações e do candidato de comportamento.
- Aceite de gameplay do motor autônomo.
- Disponibilidade de comida e água.
- Mapeamento dos bônus propostos para o catálogo real, ou criação aprovada de atributo novo.
- Quais necessidades novas persistem e quais derivam.
- Política final de prioridade dos balões.
- Preço, tempo, estoque, pote, passeio, aquário, cama, brinquedo e indicadores.
- Se a falta de cuidado altera humor, e com que intensidade.
- Se o schema 14 basta ou se recurso ou necessidade nova exige schema 15.
- Nome obrigatório do pet e prévia animada no Novo Jogo.
- Texto satírico final dos painéis.

## Status

PROPOSTO. Não está em uso como regra nova. O candidato já integrado permanece o comportamento atual até revisão do proprietário.

## Governança

Seção acrescentada em 2026-12-21 para seguir o modelo do [índice](README.md#governança). A decisão acima não mudou.

| Campo | Valor |
|---|---|
| Identificador | ADR-0011 |
| Versão de destino | V1 (MVP), regras novas só após aprovação específica |
| Status da decisão | PROPOSTA |
| Status de execução | Candidato atual integrado; regras novas PLANEJADAS |
| Aceite visual | PENDENTE (visual e gameplay) |
| Dependências | 0003, 0015 (catálogo de atributos), 0020 |
| Critérios de aceite | Os listados na seção Fases futuras |
| Pendências | Revisar bônus contra os oito atributos do ADR 0015 |
| Compatibilidade | Saves do schema 14 mantêm necessidades; sem punição retroativa |

Relação com o roadmap: pets fazem parte do escopo da V1 ([ADR 0014](0014-escopo-e-evolucao-do-jogo.md)). Este ADR continua sendo a única decisão sobre as regras novas de pet, citado pelo [ADR 0020](v1/0020-vida-domestica-e-qualidade-visual.md) sem duplicação. As mecânicas novas seguem pendentes de aprovação.
