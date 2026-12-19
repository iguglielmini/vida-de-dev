# Prompt — Integração das animações de Pets V2 no Vida de Dev

Você atua como desenvolvedor Godot 4.8/GDScript no jogo Vida de Dev. Integre o pacote de animações sem substituir os assets estáticos Pets V2 e sem resetar alterações de gameplay. Leia AGENTS.md, CLAUDE.md, README, ADRs e docs existentes; localize a implementação real de pet e todas as cenas que a utilizam. Execute baseline da suíte e registre regressões preexistentes.

## Organização
- Encontre o ZIP na pasta de recebidos ou na raiz, relate o local real. Extraia em `_arquivo_local/temporarios/pets_v2_anim/` e copie fielmente `assets/art/pets/v2_anim/`, docs, referências e ferramentas em seus destinos.
- Não altere IDs de pet, save, nomes, seleção, custos, humor, necessidades, regras de passeio, casa, economia ou personagens. Preserve a tela inicial e posto de trabalho e mantenha o rollback estático V2. Os IDs do manifesto são chaves de arte; associe aos IDs reais usados no jogo.

## Animação e compositor
- Use o manifesto e os recursos `SpriteFrames` de cada pet. Não recorte GIFs. Use um compositor/controlador único por instância de pet, um AnimatedSprite2D (ou equivalente existente) e cache de recursos. Não crie Timer por frame, não execute I/O no _process e não crie nós persistentes ao sair de cena.
- Canvas 128×112, origem top-left e âncora de solo (64,104). Se Sprite2D/AnimatedSprite2D for não centralizado, a posição da textura é chão − Vector2(64,104). Filtro Nearest. Não deformar os sprites; andador usa ciclo no lugar, deslocamento vem de posição/world movement e delta do controlador existente. Espelhe quando necessário; o manifesto declara o lado de desenho, não confunda direção do jogo.
- Mapeie as ações já presentes ou eventos autorizados: parado, andar, latir (cães), miar (gatos), comer, beber, carinho. Peixe: parado, nadar, comer e observar (reação visual à interação com aquário; sem toque físico). Não atribua beber, andar, latir, miar ou carinho físico ao peixe; não force gato a latir ou cão a miar. Sem pet não instancia compositor.
- `andar` é loop enquanto o pet se desloca; as patas têm fases de passada reais. `latir` e `miar` são one-shots, apoiados por evento de áudio somente se o projeto já tiver áudio correspondente (não há áudio novo no pacote). `comer`/ `beber` loop durante ação, ao terminar volta a `parado`. `carinho` é reação de expressão/postura, sem mão desenhada; acionada no evento de carinho do jogador. Peixe `nadar` é loop; `comer`/ `observar` transitam de volta ao nado ao finalizar.
- Se o cenário já tem pote de comida/água, use as animações opcionais `comer_sem_pote` e `beber_sem_pote`, posicionando o pet em frente ao objeto real conforme sua orientação. Quando não houver pote separado, use as versões com pote incorporado. Nunca renderize dois potes.
- `parado` usa o PNG V2 exato; a versão animada não substitui ícone de seleção. A prévia de Novo Jogo pode permanecer estática, como hoje. Ações de interação só em cenas onde forem coerentes.
- Reduzir movimento: respeite configuração existente, usar quadro de pose significativo fixo para própria ação e suspender avanço, sem bloquear o término de uma ação de gameplay; sem movimento de tela por animação. Pause/resume com sistema do jogo.
- Não adicione regras de gameplay novas ou emissão de eventos a cada quadro. Use duração/eventos de ação na lógica de jogo, não em ciclo visual. Se ação ainda não existe, apenas exponha API visual e registre pendência para confirmação do usuário.

## Verificação
- `python3 tools/validar_pets_v2_anim.py`; `godot --headless --import`; `godot --headless -s tools/verificar_assets_pets_v2_anim.gd`.
- Suíte real `godot --headless -s tests/rodar_testes.gd` e verificadores existentes. Acrescentar testes reais de mapa de ações por espécie, transições, one-shot, loop, pause, reduzir movimento, ausência de pet, save antigo, direção/espelhamento, não duplicação de potes, encerramento da cena e fallback estático.
- Capture a execução real de todas as espécies e ações no Godot. Verificar identidade e escala, contato das patas com o chão, locomoção real, boca abrindo, aproximação de potes, peixe dentro do aquário, reação de carinho. A arte tem quadros candidatos desenhados, não interpolação automática; rever eventuais oscilações antes do aceite.
- Reporte resultados reais, diferenças visuais, limitações e mudanças. Não declarar aceite em nome do usuário. Mover ZIP para importados após integração e colocar relatórios/capturas nos diretórios locais previstos. Atualizar docs/roadmap.
