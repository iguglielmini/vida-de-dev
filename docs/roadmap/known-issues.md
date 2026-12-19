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
- Os comportamentos autônomos dos pets V2 estão integrados como candidato. Falta a revisão de gameplay do proprietário. A casa não tem estoque de comida nem de água; o consumo autônomo espera essa decisão. A faixa de passeio ainda pode cruzar a leitura visual das caixas. Não há NavigationAgent na quitinete.
- O ADR 0011 está PROPOSTO. Compra de ração, estoque, potes, passeio com cão, limpeza do aquário, cama, brinquedo, indicadores, humor gradual e persistência de recursos não estão implementados e não estão aprovados.
- A implementação das novas funcionalidades dos pets está temporariamente adiada. A prioridade atual é visual: identidade, interfaces, cenários, mobília, pixel art, consistência, animação, transição e experiência em Android e iOS.
- O validador lista caminhos preparados ausentes. Isso é esperado.

Estes itens continuam abertos.
