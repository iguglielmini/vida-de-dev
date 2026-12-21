# Áudio

O primeiro som do jogo é o clique da digitação nos dois terminais: a abertura (`scenes/abertura/abertura.gd`) e a saída (`ui/efeito_desligar.gd`, o `sudo shutdown`). Não há trilha, clique de botão, moeda nem notificação.

## Arquivos

Os WAV ficam em `assets/audio/digitacao/`:

- `tecla_1.wav` a `tecla_4.wav`: clique curto de tecla
- `espaco.wav`: o mesmo tipo de transiente, mais grave

São originais, gerados por `python3 tools/gerar_digitacao.py`. Mono, 22050 Hz, 16 bits. A importação usa PCM (`compress/mode=0`), sem loop.

`python3 tools/validar_digitacao.py` confere existência, formato e duração.

## Reprodução

`SomDigitacao` em `ui/som_digitacao.gd` acompanha o `visible_ratio` de cada `Label` do terminal. Cada caractere novo dispara um clique. Espaço usa `espaco.wav`. Quebra de linha não toca. Seis `AudioStreamPlayer` se revezam no barramento `Efeitos`, cujo volume está em Opções.

Com `reduzir_movimento`, o texto aparece inteiro e não há digitação, então não há clique. Pular a abertura corta o som. Nada disso entra no save.

O restante do jogo continua em silêncio. Os barramentos `Musica` e `Efeitos` já existiam em `Settings`.
