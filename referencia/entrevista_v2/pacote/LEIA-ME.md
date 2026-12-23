# Vida de Dev — Entrevista V2 (MVP V1)

Pacote para integração, não substitui a cena ou o projeto existente. Conceitos aprovados pelo proprietário: introdução, diálogo ramificado e encerramento. A arte produzida é candidata a aceite após integração. A parcela de interface foi reconstruída como arte modular em resolução lógica; não é recorte exato dos mockups.

## Conteúdo

- `assets/art/ui/entrevista_v2/ui/`: 24 PNGs RGBA, incluindo notebook com abertura transparente, molduras, 9-patches de botões e foco, barras e glifos separados. Elementos geométricos autorais gerados em pixel art por coordenadas inteiras.
- `assets/art/ui/entrevista_v2/cenarios/`: dois fundos opacos 1536×1024 (escritório e quitinete), gerados separadamente, sem pessoas, sem letras fixas. Use cobertura proporcional com recorte dentro do tile; não deforme.
- `catalogo_ui.json` e `layout.json`: dimensões reais, margens 9-patch e retângulos base 844×390. Coordenadas são referências de layout, não garantia após aplicação de temas/resolução.
- `dados/entrevistas-piloto.json`: 6 árvores, 18 nós, 72 opções com pontuação oculta, reação e destino; catálogo inicial e não exaustivo. IDs de nó/opção são únicos dentro da árvore; chave global: id da árvore + id do nó/opção.
- `docs/ADR-entrevista-v2-rpg-dialogos.md`: decisão de produto e proposta técnica a renumerar e incluir no local já existente do MVP.
- `referencias/`: duas telas conceituais aprovadas (conversa e encerramento), exclusivas para revisão visual. **Não importar como texturas em runtime.** A imagem do encerramento tem um numeral ilustrativo inconsistente com a barra; use valor real único.
- `tools/`: validação da geometria declarada, integridade do catálogo e importação de texturas por Godot. Gerador de arte original das texturas geométricas em `gerar_ui.py`; Pillow requerido somente para reproduzir/validar asset, não no jogo.

## Integração

1. Compare arquivos locais e ADRs atuais. Copie somente a pasta de arte do pacote para o caminho equivalente. Preserve PNGs de referência fora de runtime.
2. Utilize a fonte VT323 existente. Use `StyleBoxTexture` com margens 9-patch do catálogo, `TextureProgressBar`/ProgressBar real, botões reais e `TextureRect` Nearest.
3. Áreas de webcam: cenário, avatar modular, nome e moldura. O nome da empresa deve vir do estado; a placa vazia pode receber um texto pequeno se ocupar o retângulo visível depois do cover. Não renderize personagens ilustrados no mockup como avatares.
4. Nos demais períodos/moradias, fallback para o fundo de webcam genérico aprovado só se adequado; manter a composição do jogador. A arte de perfil/busto modular continua a responsabilidade do sistema existente.
5. Adapte catálogo ao serviço existente sem duplicar resultados/regras. Escolha um ramo pelo ID, não pelo índice visual. Embaralhe uma única vez por nó/tentativa.
6. Valide em janela real, incluindo o fluxo aberto pelo Linkadão. Não fazer commit/push automaticamente.

## Reproduzir verificação estática

```sh
python3 tools/validar_entrevista_v2.py
```

A importação foi executada em projeto Godot 4.8 temporário isolado. Para repetir, crie um projeto temporário contendo cópias de `assets/` e `tools/`, configure gl_compatibility, execute `godot --headless --import` e `godot --headless -s tools/verificar_importacao.gd`. Este ZIP não inclui nem substitui project.godot. Não confundir importação e validação declarada com uma prova de gameplay.
