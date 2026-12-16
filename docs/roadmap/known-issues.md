# Pendências conhecidas

- `godot --headless -s tests/verificar_regressoes.gd` falha em "data PJ usa dia do mês". Confirmado de novo em 2026-12-16. A suíte de regras passou.
- `tests/verificar_trabalho.gd` não acompanha a tela atual do expediente. Em 2026-12-16 faltaram os botões "Teste do caso corrigido", "Aguardar chamada", "Entrar na daily", "Pedir ajuda" e "A fazer". O script também quebrou ao ler `desafio` numa jornada que não tinha essa chave. `verificar_daily.gd` e `verificar_desktop.gd` passaram.
- Altura dos entrevistadores atrás da mesa e opções longas da entrevista ainda pedem olho no editor. O cálculo da posição não foi revisto nesta auditoria.
- Cartões do Linkadão: textos precisam quebrar na largura do app. Há teste de regressão para o limite.
- `cavanhaque`, polo e blazer estão nos ids e não têm arte modular.
- Não há cena de cliente.
- Não há áudio.
- Não há preset de exportação.
- A pose de trabalho aprovada não está integrada. A sala usa a pose em pé.
- Aprovação visual dos pilotos de expressão, piscar, fala e respiração não está registrada fora dos testes automáticos.
- O validador lista caminhos preparados ausentes. Isso é esperado e não é a falha do demonstrativo.

Não corrigir estes itens faz parte de uma tarefa de documentação. Eles continuam abertos.
