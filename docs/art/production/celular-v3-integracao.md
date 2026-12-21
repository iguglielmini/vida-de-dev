# Integração — Celular V3

**Estado:** candidato a aceite visual. O proprietário ainda não revisou o modo paisagem, o alinhamento das poses nem a tela.

Pacote: `vida-de-dev-celular-v3-assets.zip`. Extraído em `_arquivo_local/temporarios/celular_v3/`. A prova isolada `prova_godot/` não substitui o `project.godot` do jogo.

## O que entrou

- Carcaças e ícones em `assets/art/ui/celular_v3/`.
- Poses candidatas em `assets/art/personagem/paper/celular_v2/`. `pose_aprovada` continua falso. A cena não aplica essas poses.
- Rollback: `assets/art/celular/{aparelho,maos,dedos,mangas}.png`.
- Home vertical 190×354 em (485, 18). Apps reais em paisagem 720×320 em (62, 35), conteúdo 548×204.
- IDs preservados: `vagas` (Linkadão), `empregos` (Contratos), `banco`, `mensagens`, `agenda`, `saude`, `trabalho` (Expediente), `transporte` (Garagem).
- Página 2: Casa, Mochila e AbreFácil bloqueados. Estudos e Evolução só arte, sem rota.
- Overlay em `CanvasLayer` 10, acima do mundo e do HUD. `ConviteDaily` continua na camada 40.
- Na casa, a figura do mundo permanece. A cópia de `FiguraPersonagem` só entra quando a cena não tem `Moradores`.

## O que não entrou

Feed, posts, networking, Estudos, Evolução, pose de contato, minigames novos, schema novo.

## Validação

Ver `_arquivo_local/relatorios_validacao/celular_v3/`.
