# Pendências conhecidas

- Altura dos entrevistadores atrás da mesa e opções longas da entrevista ainda pedem olho no editor. O cálculo da posição não foi revisto nesta auditoria.
- Cartões do Linkadão: textos precisam quebrar na largura do app. Há teste de regressão para o limite.
- `cavanhaque`, polo e blazer estão nos ids e não têm arte modular.
- Não há cena de cliente.
- Não há áudio.
- Não há preset de exportação.
- `baguncado`, `cavanhaque` e barba feminina continuam sem pose de costas. No quadro e no desafio o desktop continua no lugar da sala.
- Aprovação visual dos pilotos de expressão, piscar, fala e respiração não está registrada fora dos testes automáticos.
- O menu inicial V2 está integrado como candidato. Falta a revisão visual do proprietário. Sem save, Continuar some e o painel fica com o vão da primeira linha.
- Os pets V2 estáticos estão integrados como candidato. Falta a revisão visual do proprietário.
- As animações de pets V2 estão integradas como candidato. Falta a revisão visual do proprietário. Os quadros são desenhos candidatos, não interpolação.
- Os comportamentos autônomos dos pets V2 estão integrados como candidato. Falta a revisão de gameplay do proprietário. A casa não tem estoque de comida nem de água; o consumo autônomo espera essa decisão. A faixa de passeio ainda não desvia da mobília. Não há NavigationAgent na quitinete.
- O ADR 0011 está PROPOSTO. Compra de ração, estoque, potes, passeio com cão, limpeza do aquário, cama, brinquedo, indicadores, balões, painel de decisão, bônus de RPG, humor gradual e persistência de recursos não estão implementados e não estão aprovados.
- Os bônus propostos Networking, Resiliência, Comunicação, Foco, Criatividade, Lógica, Negociação, Organização e Paciência não existem no catálogo real. As habilidades atuais são `front`, `back`, `mobile`, `devops` e `dados`, de 0 a 5. Falta decidir o mapeamento ou a criação aprovada de atributo.
- Passeio, brincadeira, higiene, escovação e manutenção do aquário ainda não estão em `NecessidadesPet`. Falta decidir o que persiste e o que deriva.
- O Novo Jogo V2.1 está integrado como candidato. Falta a revisão visual do proprietário. O piloto de contato cobre só `m_musculoso_alto_moletom` com Pug, Laranja e peixe. As duas poses legadas V2 continuam no disco e fora do palco. As outras 69 geometrias continuam pendentes. O ZIP de correção visual V2.1A não estava no disco; o layout seguiu os mockups já aprovados. Máscaras de recoloração e transições de aproximação/retorno do piloto continuam pendentes.
- O popup de validação do Novo Jogo está integrado como candidato. Falta a revisão visual do proprietário. Origem e região já nascem selecionadas; o popup dessas etapas aparece quando a escolha fica vazia ou inválida.
- A composição do palco do Novo Jogo está integrada como candidato. Falta a revisão visual do proprietário. Contato continua só no piloto com Pug, Laranja e peixe. As outras 69 geometrias e as raças fora do piloto permanecem no fallback frontal, sem pose de carinho simulada.
- As moradias V1 estão integradas como candidato. A correção V1.1 da quitinete também é candidata. Falta a revisão visual do proprietário. A quitinete jogável usa a composição nova. Apartamento e casa ficam no laboratório. Região sem paisagem mostra vista neutra. O peixe ainda não tem aquário neste pacote. A faixa de passeio não desvia da mobília. Porta e poses de atividade esperam arte modular. O personagem nativo cobre parte da cadeira na quitinete.
- O piloto de caminhada V3A está no Character Lab como candidato a aceite visual. Cobre só dois presets exatos. A casa jogável não anda. A faixa do laboratório atravessa mobília. Frente e costas têm pouco deslocamento vertical na faixa atual. As outras 70 geometrias, recoloração, cabelos e acessórios ainda não têm pose. Perfil e costas não são Paper Doll modular.
- A implementação das novas funcionalidades dos pets está temporariamente adiada. A prioridade atual é visual: identidade, interfaces, cenários, mobília, pixel art, consistência, animação, transição e experiência em Android e iOS.
- O validador lista caminhos preparados ausentes. Isso é esperado.

Estes itens continuam abertos.
