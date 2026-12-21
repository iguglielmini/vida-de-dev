# ADR proposto — Catálogo de empresas fictícias e contrapartidas das vagas
Status: proposta para revisão do proprietário. Número a atribuir depois de inspecionar ADRs do repositório. Não implementar bônus, penalidade ou migração nesta etapa.

## Contexto
Vida de Dev é RPG de sátira da vida profissional. O LINKADÃO deve ajudar o jogador a escolher oportunidades, não apenas maximizar salário. Cada vaga tem vantagens e ônus reconhecíveis, incluindo piadas sobre experiências genéricas de desenvolvimento, sem atribuir conduta real à marca que inspirou o nome.

## Decisão proposta
- Manter catálogo de empresas e vagas existentes como fonte de verdade. Este lote contém 60 candidatos fictícios em nove mercados; 37 distribuídos pelas quatro regiões hoje disponíveis no design, 23 de expansão futura.
- Cada empresa candidata tem ID proposto estável, nome fictício, setor, região, dois pontos positivos, dois ônus, frase satírica e perfis profissionais sugeridos. Cada vaga real continuará tendo ID próprio e seus próprios dados (cargo, senioridade, requisitos, modalidade, CLT/PJ conforme regras locais e do jogo, salário calculado pelo catálogo atual). Não criar salários ou regimes de contratação com regras inventadas.
- Full UI dentro do app vertical: cards roláveis de vagas, detalhes com vantagens em verde, ônus em coral, frase satírica e CTA de candidatura; candidatura, teste técnico, entrevista e contrato reutilizam o motor atual.
- As descrições de contrapartidas inicialmente são propostas narrativas: marcar explicitamente, não conceder efeito que não existe. Em fase futura, propriedade de vaga/empresa previamente aprovada pode transformar um traço em modificador balanceado de energia, estresse, humor, progressão, remuneração/horas ou networking, sempre com decisão visível ao usuário. Não duplicar consequências existentes em expediente, daily e save.
- Nomes das empresas reais são só inspiração interna, não dados de runtime. Não utilizar logos, layouts, slogans ou identidade gráfica de marcas reais. Revisar disponibilidade e possíveis coincidências de nomes antes da publicação comercial. Os textos de vantagens/ônus são situações fictícias de RPG e não afirmam nada sobre condições de trabalho de empresas existentes.
- Região fora do catálogo atual fica desabilitada até plano de expansão e decisão explícita. Não alterar o catálogo geográfico, save, economia, contrato, minigames ou perfil do jogador para encaixar este lote.

## Consequências
Positivo: decisões mais variadas, humor contextual, possibilidade de expandir catálogo sem alterar interface.
Custo: nome/arte de cada empresa, revisão narrativa e depois balanceamento; nenhum efeito mecânico é entregue agora.
Risco: expor referências reais como se fossem fatos, confundir vantagem narrativa com bônus real, criar atalhos duplicados ou gerar vagas em mercados não suportados. Mitigar com separação de arquivos de referência, gates e testes.

## Critérios de aceite futuro
Proprietário revisa nomes e sátira, depois telas reais do LINKADÃO; o jogo preserva catálogo/IDs/save e todas as ações existentes. Validar referências de arte, cards, scroll, filtro, candidatura e acessibilidade. Efeitos de RPG somente em ADR e lote posterior com balanceamento aprovado.
