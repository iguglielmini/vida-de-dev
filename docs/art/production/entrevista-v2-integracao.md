# Entrevista V2: integração

Estado: CANDIDATA A ACEITE VISUAL/FUNCIONAL. Integrada em 2026-12-22 a partir de `vida-de-dev-entrevista-v2-assets.zip` (arquivado em `_arquivo_local/pacotes/importados/`). O proprietário aprova. Decisão e regras: [ADR 0023](../../decisions/v1/0023-entrevista-v2-dialogos.md). Jogabilidade: [interviews.md](../../gameplay/interviews.md).

## O que entrou e o que não entrou

| Pacote | Destino |
|---|---|
| `assets/art/ui/entrevista_v2/` (24 PNG de UI, 2 cenários, `layout.json`, `catalogo_ui.json`) | `assets/art/ui/entrevista_v2/`, importado com filtro Nearest e `fix_alpha_border=false` |
| Mockups (`02-dialogo.png`, `03-encerramento.png`) | `referencia/entrevista_v2/`, só referência, nunca fundo de runtime |
| `LEIA-ME.md`, `docs/`, `dados/`, `tools/` (ADR sem número, piloto de diálogos, validador) | `referencia/entrevista_v2/pacote/`. O ADR virou o [0023](../../decisions/v1/0023-entrevista-v2-dialogos.md) |
| Piloto de diálogos (6 árvores, 72 respostas) | Incorporado em `data/entrevista_v2/dialogos.json` com 11 árvores novas: 17 árvores, 188 alternativas |
| Cena antiga | `referencia/entrevista_v2/rollback_v1/` (`entrevista.gd` e `.tscn`) |

O pacote foi extraído fora do projeto e o validador dele rodou com `python3 -I`: 603 verificações, 24 PNG de UI, 2 cenários, 6 árvores e 72 respostas, saída 0.

## Composição

Viewport 844×390, VT323, Nearest. O notebook (`ui/notebook.png`) cobre a tela; o conteúdo fica na tela interna `TemaEntrevistaV2.TELA` = (30,20,784,346). Todos os retângulos por fase vêm de `layout.json` via `TemaEntrevistaV2.rect(fase, nome)`, sem número solto na cena.

- **Cabeçalho**: ícone e "ENTREVISTA REMOTA", indicador "AO VIVO"/"ENCERRANDO" e etiqueta da empresa centralizada (fonte 18 → 16 → 14 conforme a largura livre).
- **Câmeras**: quem entrevista em quadro grande, você em quadro menor. Cenário recortado em cover (Lanczos uma vez, depois Nearest, com cache por tamanho): escritório para quem entrevista, quitinete para você. A placa da empresa só aparece quando o recorte a mostra inteira.
- **Bustos**: `FiguraPersonagem` do Paper Doll real, escala inteira `max(1, int(altura/80))`, olhos posicionados por `FiguraPersonagem.posicao_do_rosto` e base encostada no fim do quadro. Câmera desligada mostra o ícone, microfone mudo mostra o selo, ambos simulados.
- **Indicadores**: barras de impressão e nervoso (NinePatch + `TextureProgressBar`), número, meta do nível e desconto por nervoso alto no fim.
- **Diálogo**: legenda digitada (60 letras por segundo, inteira com reduzir movimento), alternativas em `ScrollContainer`, resposta dada com efeito, status final e tradução satírica.
- **Rodapé**: microfone, câmera, Encerrar (com confirmação), progresso e o botão de ação da fase.
- Textos longos: a fonte da caixa principal desce de 16 para 14 e 13 antes de crescer; a caixa nunca passa da região do layout.

### Variações do tema (`ui/tema_entrevista_v2.gd`)

`TituloV2`, `TextoV2`, `RotuloV2`, `DestaqueV2` (Label); `RespostaV2` (alternativa), `AcaoV2` (ação da fase), `SecundarioV2`, `PerigoV2` (Desligar), `IconeV2`, `EncerrarV2` (Button); `PainelV2`, `CaixaV2`, `EtiquetaV2` (PanelContainer). Cores sempre de `Paleta`.

## Entrada

Clique, toque, Enter no foco e teclas 1–9 pela posição exibida (que resolve para o id da alternativa). Esc fecha a confirmação ou pede para desligar; no encerramento, volta. Pausa do app completa a legenda. Foco e hover não revelam impacto.

## Verificação

| Comando | Resultado em 2026-12-22 |
|---|---|
| `godot --headless -s tests/rodar_testes.gd` | 357 testes, 0 falharam |
| `godot --headless -s tests/verificar_entrevista_v2.gd` | 1393 checagens, 0 falhas |
| `godot -s tests/verificar_entrevista_v2.gd -- --escala=1 --capturas` | 1393 checagens, 0 falhas, capturas em `1x/` |
| `godot -s tests/verificar_entrevista_v2.gd -- --escala=2 --capturas --gif` | 1393 checagens, 0 falhas, capturas e 700 quadros em `2x/` |
| `python3 tools/montar_gif_celular_v4.py --entrada entrevista_v2/2x/quadros --saida entrevista_v2/fluxo_entrevista_v2.gif --ms 33 --reduzir 2` | GIF real do fluxo |
| `verificar_regressoes`, `verificar_celular`, `verificar_celular_v4_interacao`, `verificar_novo_jogo_v2`, `verificar_desktop`, `verificar_posto_v2` | 0 falhas |
| `verificar_linkadao` | integração OK |

Pasta: `_arquivo_local/relatorios_validacao/entrevista_v2/`. O verificador usa eventos reais de mouse, toque e teclado: casa → celular → Linkadão → Candidaturas → card → "Entrar na chamada" → 7 respostas → resultado → volta ao Linkadão. Confere regiões do `layout.json` por fase, sobreposição, texto dentro da tela, botões reais com 42 px ou mais, bustos, toque duplo, pausa, redimensionamento (só com janela), reduzir movimento, desligar no meio, três personalizações, texto longo e a chamada de treino sem registro.

Capturas: apresentação, confirmar desligar, câmera e microfone desligados, pergunta, duas respostas de ramos diferentes, encerramento, retorno às Candidaturas, desligou antes, texto longo e duas personalizações.

## Limites conhecidos

- Aceite visual e funcional humano pendente.
- O redimensionamento só é testado com janela.
- O catálogo cobre toda combinação stack × nível do MVP, mas não todos os temas de cada stack. IA e QA ficam no catálogo sem vaga.
- Conteúdo técnico ainda sem revisão de especialista por stack.

## Rollback

Copiar `referencia/entrevista_v2/rollback_v1/entrevista.gd` e `.tscn` para `scenes/entrevista/`, voltar `ProcessoSeletivo.PERGUNTAS_ENTREVISTA` para 5 e o cabelo de Davi e Caio para `baguncado`. `data/entrevista.json`, `BancoPerguntas.sortear_entrevista` e `assets/art/entrevista/chamada.png` continuam no repositório. O save não muda.
