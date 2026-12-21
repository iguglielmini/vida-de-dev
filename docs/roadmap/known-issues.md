# Pendências conhecidas

- Altura dos entrevistadores atrás da mesa e opções longas da entrevista ainda pedem olho no editor. O cálculo da posição não foi revisto nesta auditoria.
- Cartões do Linkadão: textos precisam quebrar na largura do app. Há teste de regressão para o limite.
- `cavanhaque`, polo e blazer estão nos ids e não têm arte modular.
- Não há cena de cliente.
- O áudio autorizado está integrado. Latido e miado do pet continuam só visuais. Não há mixagem medida para alto-falante de celular.
- Não há preset de exportação.
- `baguncado`, `cavanhaque` e barba feminina continuam sem pose de costas. No quadro e no desafio o desktop continua no lugar da sala.
- Aprovação visual dos pilotos de expressão, piscar, fala e respiração não está registrada fora dos testes automáticos.
- O menu inicial V2 está integrado como candidato. Falta a revisão visual do proprietário. Sem save, Continuar some e o painel fica com o vão da primeira linha.
- Os pets V2 estáticos estão integrados como candidato. Falta a revisão visual do proprietário.
- As animações de pets V2 estão integradas como candidato. Falta a revisão visual do proprietário. Os quadros são desenhos candidatos, não interpolação.
- Os comportamentos autônomos dos pets V2 estão integrados como candidato. Falta a revisão de gameplay do proprietário. A casa não tem estoque de comida nem de água; o consumo autônomo espera essa decisão. Na casa candidata V3B.1 o pet usa o mesmo planejador de piso do personagem. Fora da circulação candidata, a faixa antiga permanece. Não há NavigationAgent na quitinete.
- O ADR 0011 está PROPOSTO. Compra de ração, estoque, potes, passeio com cão, limpeza do aquário, cama, brinquedo, indicadores, balões, painel de decisão, bônus de RPG, humor gradual e persistência de recursos não estão implementados e não estão aprovados.
- Os bônus propostos Networking, Resiliência, Comunicação, Foco, Criatividade, Lógica, Negociação, Organização e Paciência não existem no catálogo real. As habilidades atuais são `front`, `back`, `mobile`, `devops` e `dados`, de 0 a 5. Falta decidir o mapeamento ou a criação aprovada de atributo.
- Passeio, brincadeira, higiene, escovação e manutenção do aquário ainda não estão em `NecessidadesPet`. Falta decidir o que persiste e o que deriva.
- O Novo Jogo V2.1 está integrado como candidato. Falta a revisão visual do proprietário. O piloto de contato cobre só `m_musculoso_alto_moletom` com Pug, Laranja e peixe. As duas poses legadas V2 continuam no disco e fora do palco. As outras 69 geometrias continuam pendentes. O ZIP de correção visual V2.1A não estava no disco; o layout seguiu os mockups já aprovados. Máscaras de recoloração e transições de aproximação/retorno do piloto continuam pendentes.
- O popup de validação do Novo Jogo está integrado como candidato. Falta a revisão visual do proprietário. Origem e região já nascem selecionadas; o popup dessas etapas aparece quando a escolha fica vazia ou inválida.
- A composição do palco do Novo Jogo está integrada como candidato. Falta a revisão visual do proprietário. Contato continua só no piloto com Pug, Laranja e peixe. As outras 69 geometrias e as raças fora do piloto permanecem no fallback frontal, sem pose de carinho simulada.
- As moradias V1 estão integradas como candidato. A correção V1.1 da quitinete também é candidata. Falta a revisão visual do proprietário. A quitinete jogável usa a composição nova. Apartamento e casa ficam no laboratório. Região sem paisagem mostra vista neutra. O peixe ainda não tem aquário neste pacote. A faixa de passeio não desvia da mobília. Porta e poses de atividade esperam arte modular. O personagem nativo cobre parte da cadeira na quitinete.
- A introdução de partida nova na quitinete é candidata (2026-12-21). Falta o aceite visual. Só quatro aparências entram andando; as demais e a altura alta entram por corte curto. Tabela em [moradias](../art/moradias.md#cobertura-da-chegada-auditoria-2026-12-21).
- A moradia V3B.1 é candidata. A casa jogável anda só nos dois presets V3A e no preset masculino com barba longa e óculos (médio/médio e, desde 2026-12-21, gordo/alto, derivado por ferramenta e aprovado). As outras 70 geometrias, recoloração, cabelos e acessórios ainda não têm pose. Altura alta ainda não atravessa a porta. Perfil e costas não são Paper Doll modular. A pose de alcance da maçaneta espera revisão.
- A mobília V1.2 é candidata. Falta a revisão visual do proprietário. Só a quitinete inicial usa a cama horizontal e a estação em 3/4. Upgrades, apartamento e casa continuam no desenho V1. Sentar, deitar, dormir e programar na casa ainda não têm pose. A cadeira ainda não separa encosto e assento. A chegada da partida real entra, o pet segue e a porta fecha. Sombras de contato, perspectiva mista com a cozinha e a respiração de 1 px ainda pedem olho do proprietário.
- A implementação das novas funcionalidades dos pets está temporariamente adiada. A prioridade atual é visual: identidade, interfaces, cenários, mobília, pixel art, consistência, animação, transição e experiência em Android e iOS.
- O validador lista caminhos preparados ausentes. Isso é esperado.

- O Linkadão V1 está integrado como candidato. A suíte, a verificação de interface e as capturas ainda não rodaram depois da integração. Logos são provisórios, gerados por código. Os nomes das empresas são paródia de marcas reais e precisam de revisão antes de uso comercial. Perfis QA, Suporte, Produto e Consultoria não têm stack no jogo e são ignorados ao sortear a vaga. Com o catálogo, os tipos "agro" e "agencia" não aparecem mais no feed das regiões jogáveis: nenhuma das 37 empresas tem setor ligado a agro, e as duas de agência são de regiões futuras. 23 empresas de regiões futuras não aparecem. As 12 características de RPG não têm efeito nem valores.
- O Celular V4 está integrado como candidato a aceite em janela real. Falta o aceite visual do proprietário. Os apps além do Linkadão só foram encaixados na área segura do painel, sem redesenho. O save não guarda histórico de eventos da candidatura: o detalhe mostra só estado e datas salvas. A pose de contato com o celular continua não aprovada.

Estes itens continuam abertos.
