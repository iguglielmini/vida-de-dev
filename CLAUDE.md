# Vida de Dev: guia para sessões de IA

Jogo em Godot 4.8 com GDScript. Leia o README antes de mudar a estrutura.

## Regras do código

- Regras de jogo ficam em `core/`, como funções estáticas que recebem `GameState` e devolvem eventos (`Array[String]`). Nada em `core/` usa nós, cenas ou autoloads.
- Toda regra nova em `core/` ganha teste em `tests/test_*.gd`. Rode `godot --headless -s tests/rodar_testes.gd` antes de terminar.
- Dinheiro sempre em centavos (`int`). Formate só na interface com `Finance.formatar_reais`.
- Campo novo no save: adicione em `to_dict`, `from_dict` e, se mudar o formato, suba `SCHEMA_VERSION` e escreva o passo em `migrar`.
- Nomes do domínio em português (dia, saldo, aluguel), API do Godot em inglês.
- Indentação com tab. Tipagem estática sempre que possível.
- Cores só pela `Paleta`. Estilos de botão e janela pelo tema (`theme_type_variation`: Janela, Chip, ItemMenu, Titulo, Sub, Terminal).
- Toda animação de enfeite precisa respeitar `Settings.reduzir_movimento`.
- Cenas novas usam o padrão: raiz em tela cheia, fundo, e um nó `Palco` de 844×390 centralizado com o conteúdo.
