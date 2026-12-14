# Vida de Dev

Simulador satírico de carreira dev em pixel art. Godot 4 com GDScript, para Android e iOS, na horizontal.

## Como abrir

1. Instale o Godot 4.8 (edição padrão, sem .NET): `brew install --cask godot`
2. No Godot, **Importar** e escolha o `project.godot` desta pasta.
3. Aperte **F5**. O jogo abre na Abertura.

Na primeira abertura o Godot importa as imagens e cria a pasta `.godot/` (ela fica fora do Git).

## Rodar no celular Android

1. **Editor > Manage Export Templates**: baixe os modelos da sua versão.
2. **Godot > Editor Settings > Export > Android**: preencha o caminho do Java 17 e do Android SDK.
3. **Projeto > Exportar > Adicionar > Android**.
4. Ative a depuração USB no celular, conecte o cabo e use o ícone do Android no topo do editor.

## Testes

O núcleo da simulação (tempo, dinheiro, save) tem testes que rodam sem abrir janela:

```bash
godot --headless --import          # só na primeira vez
godot --headless -s tests/rodar_testes.gd
```

Cada arquivo `tests/test_*.gd` estende `caso_de_teste.gd`, e cada método `test_*` vira um teste.

## Estrutura

```
core/        Regras do jogo, sem cenas. Testável e independente da engine.
  game_state.gd    Dados da partida e formato do save (com versão e migração)
  game_clock.gd    1 dia = 5 min reais, dias da semana, dias úteis
  finance.gd       INSS, salário CLT, formatação em reais
  simulation.gd    Nova partida, avançar o tempo, dormir, contas do mês
  catalogo.gd      Dados fixos: aparência, pets, origens, regiões, aluguel e vagas
  processo_seletivo.gd  Candidatura, mensagem com teste, nota mínima por nível, refazer em 30 dias
  banco_perguntas.gd    Lê e sorteia as perguntas de data/perguntas.json
autoload/    Serviços globais (Projeto > Autoload)
  game.gd          Estado em andamento, relógio, sinais para as cenas
  save_system.gd   Save local em user://save.json
  settings.gd      Preferências (reduzir movimento, volumes)
  ui_theme.gd      Tema pixel art aplicado no jogo todo
  transicao.gd     Troca de cena com fade
ui/          Peças reutilizáveis: paleta, parallax, desligar, boneco do dev, vitrine, moradores
scenes/      Telas: abertura, menu, opções, novo jogo (5 etapas), mudança, casa e celular (com apps)
assets/      Arte e fontes (Press Start 2P e VT323, licença OFL)
tests/       Testes do núcleo
data/        perguntas.json (gerado por tools/gerar_perguntas.py; edite o .py e rode de novo)
```

## Decisões

- **Resolução base 844×390**, a mesma dos protótipos do canvas, com esticar `canvas_items` e aspecto `expand`. Em telas mais largas ou mais altas, o fundo continua e o conteúdo fica centralizado no "Palco".
- **Filtro Nearest** em todas as texturas e fontes sem suavização, para manter o pixel art nítido.
- **Dinheiro em centavos** (int) para não ter erro de arredondamento.
- **Núcleo separado das cenas**: as cenas só leem `Game.state` e reagem aos sinais `tempo_mudou` e `evento`.
- **Reduzir movimento**: toda animação de enfeite checa `Settings.reduzir_movimento` e tem versão parada.
- **Renderer GL Compatibility**, que roda no maior número de celulares.

## Protótipo das telas

O design de todas as telas está no canvas "Vida de Dev, telas do dia" no Claude.
