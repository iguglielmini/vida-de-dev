# Validação

- Python/Pillow, `tools/validar.py`: **350 verificações estáticas, 0 falhas** (arquivos, dimensões, transparência, margens, área útil, retângulos declarados, catálogo, limites e fórmula).
- Godot 4.8.stable, `prova_godot/verificar.gd`: **618 checagens, 0 falhas** no modelo isolado. Origem, base 1, pools, cap, múltiplos níveis, XP excedente e evento duplicado, JSON de estado parcial e idempotência após reabrir. A serialização é uma prova em memória, não migração de save no jogo.
- Godot 4.8.stable em projeto temporário: importação headless saída 0; `verificar_texturas.gd`: **23 texturas conferidas, 0 falhas**.
- Não executei o jogo real, suíte atual, UI funcional, cliques reais ou migração real nesta entrega. Não alterei o repositório. Assets e modelo são candidatos. A prova contém uma política proposta; parâmetros de balanceamento e efeitos nos consumidores legados devem ser reconciliados antes da integração final.
