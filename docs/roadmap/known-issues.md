# Pendências conhecidas

- `godot --headless -s tests/verificar_regressoes.gd` falha em "data PJ usa dia do mês". Confirmado de novo em 2026-12-17. A suíte de regras passou.
- `tests/verificar_trabalho.gd` não acompanha a tela atual do expediente. Em 2026-12-17 faltaram os botões "Teste do caso corrigido", "Aguardar chamada", "Entrar na daily", "Pedir ajuda" e "A fazer". O script também quebrou ao ler `desafio` numa jornada que não tinha essa chave, na linha 79. `verificar_daily.gd` e `verificar_desktop.gd` passaram.
- `validar_paper.py` lista 8 cabelos obrigatórios ausentes no caminho antigo e sai 0. A coleção aprovada tem os arquivos que o jogo usa.
- Altura dos entrevistadores atrás da mesa e opções longas da entrevista ainda pedem olho no editor. O cálculo da posição não foi revisto nesta auditoria.
- Cartões do Linkadão: textos precisam quebrar na largura do app. Há teste de regressão para o limite.
- `cavanhaque`, polo e blazer estão nos ids e não têm arte modular.
- Não há cena de cliente.
- Não há áudio.
- Não há preset de exportação.
- A pose de trabalho dos 72 conjuntos não está integrada. A sala usa o posto V1 só quando a aparência é um dos dois presets e a conversa não está na tela. No quadro e no desafio o desktop continua no lugar da sala.
- Aprovação visual dos pilotos de expressão, piscar, fala e respiração não está registrada fora dos testes automáticos.
- O validador lista caminhos preparados ausentes. Isso é esperado e não é a falha do demonstrativo.

Não corrigir estes itens faz parte de uma tarefa de documentação. Eles continuam abertos.
