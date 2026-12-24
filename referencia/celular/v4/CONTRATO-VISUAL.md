# Contrato visual V4

O telefone é sempre retrato, na direita. Ao abrir o celular inicialmente, só aparece o telefone. Ao clicar em app disponível, montar **um único painel** à esquerda; trocar de ícone substitui o conteúdo, não acumula painéis e não move o telefone. Fechar painel volta para a home do celular; fechar celular remove tudo. ESC respeita modal → estado interno → painel → telefone. Paginação e ícones continuam interativos durante consulta. Modais acima do conjunto, sem cliques atrás; controlar foco por teclado, mouse e toque.

## Linkadão — Vagas
- Header em ouro logo/marca fictícia, contador real de vagas novas; abas Vagas e Candidaturas.
- Busca e filtro acima da área de scroll. Cards com ícone real do catálogo, cargo, empresa, local/modalidade, stack, remuneração, status/condição real do jogo e CTA Ver vaga. Não sobrepor nem truncar dados essenciais; detalhes podem ficar na ficha.
- Lista scrollável horizontalmente desabilitada. Conteúdo pode crescer verticalmente; cabeçalho, tabs, busca e rodapé não se movem.
- Voltar/Fechar painel no rodapé; Fechar celular no telefone.

## Linkadão — Detalhe da vaga
- Painel, telefone e seleção mantidos. Cargo, empresa, remuneração, modalidade, tipo de contrato, stack, requisitos, positivos, negativos, texto satírico da vaga com seções. Positivos verde, negativos coral; não inventar dados.
- Conteúdo rolável; Voltar às vagas e Candidatar-se fixos. Estado já candidatado/indisponível claro; confirmação usa validação real e impede duplicata.
- Ao confirmar com sucesso, atualizar números e exibir candidatura na aba correspondente; se a ação falhar, não mostrar confirmação positiva.

## Linkadão — Candidaturas
- Header apresenta quantidade real de candidaturas, não confundir com o badge de vagas novas no celular.
- Busca por empresa/cargo/stack quando disponível; filtro de status reais agrupados para apresentação. Scroll vertical com cards de altura mínima, permitindo quebra de linha/altura dinâmica.
- Cada card tem empresa, cargo, status objetivo + ícone e frase irônica, data da última atualização se existir (ou data da candidatura rotulada se esse for o único campo), acesso a detalhes. As cores são redundância visual, nunca único meio de informação.
- Aguardando análise (amarelo/ampulheta): “Esperando o recrutador analisar com IA.”
- Não selecionado (coral/X): “Analisado, mas tem gente melhor.”
- Próxima etapa (azul/setas): “Você desbloqueou mais uma entrevista.”
- Contratado (verde/check): “Seus boletos têm um patrocinador!”
- Copy não é máquina de estados. Não inventar motivo de rejeição, histórico, fase, contratação, tempo de resposta ou balanceamento; distinguir proposta não aceita de contratação. Se existente estado não mapear a quatro grupos, mostrar rótulo real com fallback neutro, e documentar.
- Detalhe ao clicar no card: status/empresa/cargo e histórico/ações reais disponíveis, sem janela adicional. Se não houver histórico, mostrar somente dados e status disponíveis.
- Título da lista: contagem real; estado vazio com texto curto e CTA para Vagas. Opções de filtro e datas do calendário real do jogo.

## Outros apps
Utilizar o MESMO painel lateral e preservação das APIs e áreas úteis. As oito rotas são existentes; nenhum app novo, nenhuma alteração de economia ou minigames. O resto das telas merece aprovação específica em futuras tarefas.
