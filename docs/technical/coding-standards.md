# Padrões de código

- Nomes de domínio em português. API do Godot em inglês.
- Indentação com tab. Tipagem estática sempre que o GDScript permitir.
- `:=` não infere `Variant`. Declare o tipo. Ternários com `:=` precisam dos dois ramos do mesmo tipo.
- Divisão inteira avisa no editor. Use `>> 1`, `int(x / 60.0)` ou `@warning_ignore("integer_division")`.
- Dinheiro em centavos inteiros. Formatação só na interface.
- Número vindo de JSON é `float`. Converta com `int()`.
- Em autoload, `load()` em vez de `preload()`.
- Aspas dentro de dicionário `const` precisam de escape.
- Cores só pela `Paleta`. Variações de tema: Janela, Chip, ItemMenu, Titulo, Sub, Terminal, Primario, Cartao, Dica.
- Cena nova: raiz em tela cheia, fundo e `Palco` 844×390.
- App do celular: área 548×204. Texto que cresce vai para `ScrollContainer`. Botões ficam numa barra fixa.
- Regra nova em `core/` ganha `tests/test_*.gd`.
- Script com `class_name` não enxerga o identificador de autoload na compilação. Leia `Settings` com `get_node_or_null("/root/Settings")` e só dentro da árvore.
- Figura criada em teste precisa de `free()`, senão o Godot reporta vazamento de objeto.
