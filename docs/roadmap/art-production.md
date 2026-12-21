# Roadmap artístico

## Prioridade atual

A prioridade do projeto, em 2026-12-19, é a evolução da direção artística, das interfaces, dos cenários e da experiência visual. Novas funcionalidades dos pets ficam adiadas. O ADR 0011 permanece PROPOSTO. O Novo Jogo V2.1 está integrado como candidato. Balões não estão aprovados. O contato no palco é piloto experimental, ainda sem aceite.

O trabalho visual atual cobre identidade, interfaces, cenários, mobília, objetos interativos, padronização de pixel art, consistência entre personagens, pets e ambientes, animações, transições e a leitura em Android e iOS.

## Implementado e validado por teste

A coleção aprovada está integrada: dois sexos, quatro corpos, três alturas, camiseta, moletom e camisa social, quatro cabelos, barba curta e longa, bigode, óculos e recoloração por máscara. São 72 conjuntos. Longo e cacheado em uso saem de `cabelos_frontais_v2/`, aprovados pelo proprietário em 2026-12-19. O rollback fica em `colecao_aprovada/cabelos/`.

Expressões, piscar, fala e respiração estão integrados e cobertos por `tests/test_expressoes.gd`, `tests/test_animacao_rosto.gd` e `tests/test_respiracao.gd`. A aprovação visual formal de cada piloto não está registrada como concluída no repositório. Capturas do Godot são o passo seguinte de revisão, não um carimbo automático.

## Assets no disco, fora do jogo

- `assets/art/personagem/paper/v1/`.
- `quitinete.png` e `quitinete_noite.png`.
- Ids sem PNG modular: cavanhaque, polo, blazer, cabelos antigos (`baguncado`, `chanel`, `rabo` e outros).
- Olhos, sobrancelhas e bocas listados em `prova.json` como preparados.

## Posto e cabelos aprovados

Posto de trabalho V1: dois presets de costas, três quadros de digitação e seis peças de mobília. Validação de arquivo em `tools/validar_posto_v1.py` (66 PNGs). Testes em `tests/test_posto_v1.gd`. Capturas do Godot em `/tmp/posto-v1-*.png`.

Posto de trabalho V2A: oito presets novos de camiseta, altura média, quatro físicos. 240 PNGs em `posto_v2a/`. Mobília reusada do V1. Validação em `tools/validar_posto_v2a.py`. Testes em `tests/test_posto_v2a.gd`. Capturas em `/tmp/posto-v2a-prancha.png`, `/tmp/posto-v2a-prancha-cores.png` e `/tmp/posto-v2a-digitando.gif`. A prancha artística foi aprovada em 18/12/2026. Os oito defaults continuam nos sprites aprovados.

Posto de trabalho V2: 2328 PNGs em `posto_v2/`, 72 geometrias, cabelos e acessórios modulares. Validação em `tools/validar_posto_v2.py`. Testes em `tests/test_posto_v2.gd`. Capturas em `/tmp/posto-v2-*.png`, GIF `/tmp/posto-v2-digitando.gif` e cópias em `_arquivo_local/relatorios_validacao/`. Pacote de revisão: `_arquivo_local/vida-de-dev-aceite-visual-v2.zip`. O proprietário aprovou o V2 em 2026-12-19.

Cabelos frontais V2: 16 PNGs em `cabelos_frontais_v2/`. Longo e cacheado, masculino e feminino. Cabeças originais preservadas. Validação em `tools/validar_cabelos_frontais_v2.py`. Testes em `tests/test_cabelos_frontais_v2.gd`. O proprietário aprovou esses cortes em 2026-12-19. `prova.json` aponta os oito obrigatórios para esse diretório.

## Aguardando arte

- Pose de costas para `baguncado`, `cavanhaque` e barba feminina.
- Pose modular de caminhada e abertura de porta para as 72 geometrias. O piloto V3A cobre só duas aparências exatas e ainda espera aceite visual.
- Aquário da moradia, plantas internas e demais regiões.
- Escritórios por tipo de empresa.
- Sprites de veículos.
- Objetos interativos além do celular e do desktop de interface.
- Trilha e efeitos além do clique de digitação da abertura e da saída.

## Planejado junto com o software

Pets novos, interface de startup e freela, e os cenários de banco, consultoria e big tech fictícia. Hoje esses lugares existem como texto de vaga.

## Reprovado ou substituído

Pose frontal de programar. Geração geométrica de corpo. Camisa xadrez como peça modular: permanece referência fundida, não um slot.

## Candidato visual

Menu inicial V2: 30 PNGs em `assets/art/menu/inicial_v2/`. Integrado em `scenes/menu/tela_inicial.tscn` com `MenuInicialArte`. Validação em `tools/validar_menu_inicial_v2.py`. Testes em `tests/test_menu_inicial_v2.gd` e `tests/verificar_menu_inicial_v2.gd`. Capturas em `/tmp/menu-inicial-v2-*.png`. O aceite visual do proprietário ainda não está registrado.

Pets V2: 18 PNGs em `assets/art/pets/v2/`. Sprite 128×112 e ícone 80×80. Resolvedor em `core/catalogo_pets.gd`. Validação em `tools/validar_pets_v2.py`. Testes em `tests/test_pets_v2.gd` e `tests/verificar_pets_v2.gd`. Capturas em `/tmp/pets-v2-*.png`. Os PNG antigos ficam em `assets/art/pets/` para rollback. O aceite visual do proprietário ainda não está registrado.

Animações de pets V2: 183 PNGs em `assets/art/pets/v2_anim/`, inclusive sono. Compositor em `ui/compositor_pet.gd`. Validação em `tools/validar_pets_v2_completo.py`. Testes em `tests/test_pets_v2_completo.gd` e `tests/verificar_pets_v2_completo.gd`. Capturas em `/tmp/pets-v2-completo-*.png`. O V2 estático permanece para rollback e para a prévia de Novo Jogo. O aceite visual do proprietário ainda não está registrado.

## Em produção

O V2 e os cabelos frontais foram aprovados. `andar` e `sentar` no manifesto frontal continuam nomes reservados, sem quadro da coleção em pé. O menu inicial V2, os pets V2, as animações e os comportamentos autônomos aguardam revisão visual e de gameplay. A revisão visual desses candidatos entra na prioridade atual. A implementação de cuidados novos dos pets não entra.

Popup de validação do Novo Jogo: ícones 32×32 em `assets/art/ui/popup/`. Integrado como candidato em `ui/popup_notificacao.gd`. Capturas em `/tmp/popup-notificacao-*.png`. GIF em `_arquivo_local/relatorios_validacao/popup_notificacao/popup-abrir-fechar.gif`. O aceite visual do proprietário ainda não está registrado.

Moradias V1: 3 estruturas, 12 paisagens e 32 objetos em `assets/art/moradias/v1/`. Quitinete candidata em `scenes/casa`. Laboratório em `scenes/dev/laboratorio_moradias.tscn`. Validação em `tools/validar_moradias_v1.py`. Testes em `tests/test_moradias_v1.gd`, `tests/test_moradias_v11.gd`, `tests/verificar_moradias_v1.gd` e `tests/verificar_moradias_v11.gd`. Capturas em `/tmp/moradias-v1-*.png` e GIFs em `_arquivo_local/relatorios_validacao/moradias_v1/`. A correção V1.1, ainda candidata, está em `_arquivo_local/relatorios_validacao/moradias_v11/`. O aceite visual do proprietário ainda não está registrado.

Caminhada V3A: piloto candidato em `assets/art/personagem/paper/caminhada_v3a/`. Dois presets. Character Lab. Validação em `tools/validar_caminhada_v3a.py`. Testes em `tests/test_caminhada_v3a.gd` e `tests/verificar_caminhada_v3a.gd`. Capturas e GIFs em `_arquivo_local/relatorios_validacao/personagem_v3a/` e `referencia/personagem/v3a/`. A casa jogável não usa essa pose. O aceite visual do proprietário ainda não está registrado.
