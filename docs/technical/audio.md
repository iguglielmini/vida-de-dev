# Áudio

O jogo toca trilha e efeitos a partir dos arquivos autorizados em `Documents/trilha-sonora`. O autoload `Som` reproduz música e efeitos. `SomDigitacao` continua nos dois terminais. Volumes ficam em Opções, nos barramentos `Musica` e `Efeitos`. Nada disso entra no save.

## Arquivos

Importação: `python3 tools/importar_audio_freesound.py`. Validação: `python3 tools/validar_audio.py` e `python3 tools/validar_digitacao.py`. PCM 16 bits, `compress/mode=0`.

| Uso | Arquivo no jogo | Origem |
|---|---|---|
| Digitação e espaço | `assets/audio/digitacao/` | fatias de [keyboard-typing-yellow-switches](https://freesound.org/people/aalorv/sounds/744993/) |
| Clique de botão | `assets/audio/ui/clique.wav` | outra fatia do mesmo teclado |
| Trilha do título | `assets/audio/musica/titulo.wav` | [Videogame Title Screen Music](https://freesound.org/people/guillermochicasonido/sounds/691654/) |
| Vibração do celular | `assets/audio/celular/vibracao.wav` | primeiro pulso de [Cell phone vibration](https://freesound.org/people/mrauralization/sounds/256160/) |
| Erro e alerta | `assets/audio/ui/erro.wav` | [Error Bleep 5](https://freesound.org/people/original_sound/sounds/372201/) |
| Bug no expediente | `assets/audio/trabalho/bug.wav` | [BUG 04](https://freesound.org/people/sandyrb/sounds/35640/) |
| Ambiente do expediente | `assets/audio/trabalho/escritorio.wav` | [People_Talking_Event_2](https://freesound.org/people/SMKoski02/sounds/876329/), mono 22050 Hz |

O clique [Button Click 1](https://freesound.org/people/Mellau/sounds/506054/) de Mellau é CC BY-NC 3.0. Não entra no jogo. O botão usa a fatia do teclado.

Os WAV gerados por `tools/gerar_digitacao.py` deixaram de ser a fonte da digitação. O gerador permanece no disco.

## Reprodução

`Som` em `autoload/som.gd` entra depois de `Game`.

- Abertura e menu: trilha do título em loop no barramento `Musica`.
- Continuar, Novo jogo e desligar: a trilha para.
- Expediente: ambiente de escritório em loop, 10 dB abaixo da trilha.
- Todo `Button`: clique no barramento `Efeitos`.
- Popup `ERRO` e `ALERTA`: bipe de erro.
- `mensagem_nova` e `vagas_novas`: vibração.
- Mudança, quando o aviso do celular aparece: a mesma vibração.
- Expediente, quando uma tarefa passa a ter bug: o squeak.

`SomDigitacao` acompanha o `visible_ratio` de cada `Label` do terminal. Espaço usa `espaco.wav`. Quebra de linha não toca. Com `reduzir_movimento`, o texto aparece inteiro e não há clique. Pular a abertura corta a digitação e mantém a trilha até o menu.

`class_name` não vê o autoload `Som`. `PopupNotificacao` e `EfeitoDesligar` leem `/root/Som`.

## Créditos

- aalorv — keyboard-typing-yellow-switches — CC BY 4.0
- guillermochicasonido — Videogame Title Screen Music — CC BY 4.0
- MrAuralization — Cell phone vibration - long pulses — CC BY 4.0
- original_sound — Error Bleep 5 — CC BY 3.0
- sandyrb — BUG 04 — CC BY 4.0
- SMKoski02 — People_Talking_Event_2 — CC0
