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

Para validar os apps do celular, os botões de proposta, a rolagem e reduzir movimento, sem gravar no save do jogador:

```bash
godot --headless -s tests/verificar_celular.gd
# Com janela e capturas em /tmp/vida-de-dev-*.png:
godot -s tests/verificar_celular.gd -- --capturas
```

## Estrutura

```
core/        Regras do jogo, sem cenas. Testável e independente da engine.
  game_state.gd    Dados da partida e formato do save (com versão e migração)
  game_clock.gd    1 dia = 5 min reais, dias da semana, dias úteis
  finance.gd       INSS, salário CLT, formatação em reais
  simulation.gd    Nova partida, avançar o tempo, dormir, contas do mês
  catalogo.gd      Dados fixos: aparência, pets, origens, regiões, aluguel e vagas
  processo_seletivo.gd  Candidatura, mensagem com teste, nota mínima por nível, refazer em 30 dias
  contratacao.gd       Proposta, contratação, troca de emprego e calendário previsto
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

## Proposta e contratação

Após passar na entrevista, a proposta aparece em Mensagens e no app Empregos do dock. Revela o salário da vaga, contrato, escala, início e pagamento. Vale até 23h do terceiro dia, contando o recebimento; o início fica no primeiro dia da escala após esse prazo.

Aceitar cria o emprego e apresenta um chefe de um catálogo com quatro personalidades. Os outros processos continuam abertos. Aceitar outra proposta encerra o vínculo anterior imediatamente; a tela avisa sobre a troca. Recusar ou deixar expirar libera nova candidatura à mesma vaga após 30 dias. Apagar a mensagem não apaga a proposta: ela continua acessível em Empregos.

O calendário usa meses de 30 dias: CLT nos dias 15 (40%) e 30; PJ e freela fixo no dia 10 ou no quinto dia de segunda a sexta do mês seguinte à prestação. Escalas especiais podem definir dias regulares; menções a plantões e entregas no fim de semana não alteram a semana regular de segunda a sexta. O Banco credita o salário proporcional, preserva recebíveis na troca de emprego e mantém contas com pagamento manual.

Save v6 preserva o emprego e as condições de cada candidatura. Propostas antigas ganham ação e um novo prazo ao migrar. Os termos vêm do feed salvo ou do catálogo; se o anúncio não existir mais, usam os valores padrão do nível e da região.

## Protótipo das telas

O design de todas as telas está no canvas "Vida de Dev, telas do dia" no Claude.

## Trabalhar e se deslocar

Após aceitar uma proposta, abra **Trabalhar** na casa ou **Celular → Expediente**. O app mostra modalidade, horário e dias de trabalho. No home office, entre no horário; no presencial, escolha o transporte antes da entrada.

| Transporte | Tempo por trecho | Condição |
|---|---:|---|
| Ônibus | 2 horas | Tarifa por trecho |
| Carro por aplicativo | 1 hora | Pode cancelar: perde 20 min, sem cobrança; pode pedir outro ou trocar |
| Carro próprio | 45 minutos | Comprar na Garagem; combustível reservado para ida e volta |
| Moto própria | 35 minutos | Comprar na Garagem; combustível reservado para ida e volta |
| Bicicleta | 90 minutos | Comprar na Garagem; consome 25 de energia por trecho |

No primeiro dia há onboarding com opção de pular. Depois vêm daily, quadro da sprint, minigames de solução/revisão, interrupções, pausas e almoço. Sprints duram 7–15 dias úteis. O resumo registra entregas, atraso e confiança; pendências seguem para a próxima sprint. O horário encerra automaticamente o expediente, e também é possível sair mais cedo com perda de confiança.

No presencial, escolha o retorno após o expediente. Quem veio de ônibus/app e ficou sem saldo pode voltar a pé. Dormir só é possível em casa. O app **Garagem** permite comprar veículos com confirmação; tudo aparece no extrato. Custos são valores de jogo ajustados à região.

O save v8 permite continuar no meio da viagem, onboarding ou tarefa. Saves antigos mantêm dinheiro e emprego, sem faltas retroativas. Desempenho afeta confiança e estresse; salários continuam seguindo o contrato, sem descontos automáticos por falta ou demissão nesta versão.

```bash
godot --headless -s tests/verificar_trabalho.gd
# Conferência visual com save isolado:
godot -s tests/verificar_trabalho.gd -- --capturas
```

## Daily e agenda

A daily acontece 45 minutos após a entrada (às 9h45 em um expediente das 9h às 18h). O app **Agenda**, no dock, mostra o compromisso. No horário, um popup permite **Entrar** ou **Adiar por 5 minutos do jogo**. O chefe volta a chamar após o adiamento; o relógio continua andando e a janela para entrar termina 30 minutos após o início marcado.

Perder a chamada gera uma conversa com o chefe ao entrar ou retomar o trabalho. As respostas afetam confiança e estresse; explicar um cancelamento de corrida só ajuda se ele realmente ocorreu. A conversa não apaga as atividades pendentes. No home office, o personagem trabalha sentado e a chamada aparece no monitor do computador.

Save v9 preserva tarefas, aparência e saldo. Na migração, a daily do dia fica dispensada para não criar faltas retroativas. Para conferir notificações, adiamento e diálogos sem usar o save do jogador:

```bash
godot --headless -s tests/verificar_daily.gd
```

### Computador do expediente

Ao iniciar o trabalho, o **Tralha** mostra os tickets em A fazer, Em andamento/Revisão e Concluído. Clique num ticket, escolha uma solução na prévia e execute. No **Zlack** ficam a agenda e as cobranças do time; a daily continua notificando no horário.

- Front/Mobile: botão, login e dashboard com prévia visual.
- Back: comandos de API, autorização e consulta.
- DevOps: monte a pipeline em três etapas; também há cloud e credenciais.
- Dados e IA: proteção de agentes, avaliação e uso de ferramentas.

Há duas alternativas erradas, uma parcial que deixa bug e uma correta. Só a revisão correta conclui o ticket. Três entregas revisadas dão um ponto de habilidade, até 5. Os poderes desbloqueiam nos níveis 1 (eliminar erro), 2 (+30 minutos), 3 (eliminar erro e bug) e 5 de Dados/IA (**Claudete responde por você**). Cada poder tem um uso por desafio.

O cronômetro usa tempo do jogo e persiste ao salvar. Saves antigos continuam compatíveis (v10), inclusive desafios já abertos. A opção Reduzir movimento desliga as animações sem impedir as ações.

Verificação do desktop: `godot --headless -s tests/verificar_desktop.gd`.
