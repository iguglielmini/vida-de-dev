# Vida de Dev: contexto para agentes de código (Codex, Claude e outros)

Leia este arquivo inteiro antes de mexer no projeto. Ele resume o jogo, as decisões já tomadas, as regras do código e o que falta fazer. O `README.md` tem como abrir e rodar; o `CLAUDE.md` tem as mesmas regras em versão curta.

## O jogo

Simulador satírico da carreira de dev, em pixel art, para celular (Android e iOS), só na horizontal. O jogador cria o personagem, escolhe pet, origem e região, se muda para uma quitinete e usa o celular do personagem como menu central para procurar vaga, fazer teste técnico, entrevista, trabalhar, pagar contas, fazer freela e abrir startup. A graça é a sátira da vida de dev (vagas absurdas, RH que some, chefe chato, reunião que podia ser e-mail).

Fins de jogo previstos: aposentadoria, burnout, AVC por estresse ou falência.

## Stack e ambiente

- Godot 4.8 estável com GDScript (sem C#). Renderer `gl_compatibility`.
- Resolução base 844×390, `canvas_items` + aspecto `expand`, orientação paisagem (sensor). Filtro Nearest, fontes sem antialiasing.
- Fontes: VT323 (texto) e Press Start 2P (títulos), carregadas com `load()` no `UiTheme`.
- O dono do projeto desenvolve num MacBook (Apple Silicon) com VS Code + godot-tools, e tem também um Windows.

## Como rodar os testes (obrigatório antes de terminar qualquer tarefa)

```bash
godot --headless --import          # na primeira vez ou depois de adicionar arquivos/assets
godot --headless -s tests/rodar_testes.gd
```

Cada `tests/test_*.gd` estende `"res://tests/caso_de_teste.gd"` e cada método `test_*` é um teste. Helpers: `igual(a, b, msg)` e `verdadeiro(cond, msg)`. A saída termina com "N testes, M falharam".

## Arquitetura

```
core/       Regras puras. Funções estáticas que recebem GameState e devolvem eventos (Array[String]).
            Não usam nós, cenas nem autoloads. Tudo testado em tests/.
autoload/   Game (estado + relógio + sinais), SaveSystem, Settings, UiTheme, Transicao
ui/         Peças reutilizáveis: Paleta, BonecoDev (desenha personagens), Vitrine, Moradores, efeitos
scenes/     Telas. Só leem Game.state e reagem aos sinais Game.tempo_mudou e Game.evento
data/       JSON gerados por scripts em tools/ (edite o .py e rode de novo, não edite o JSON à mão)
tools/      Scripts Python de geração de dados (pasta ignorada pelo Godot via .gdignore)
```

### Fluxo de eventos

1. Uma regra em `core/` muda o `GameState` e devolve eventos, por exemplo `["mensagem_nova", "fim_do_dia"]`.
2. `Game` (autoload) repassa cada evento pelo sinal `evento(nome)`.
3. As cenas escutam e reagem (toast, vibrar, atualizar HUD).

Eventos existentes: `fim_do_dia`, `dia_novo`, `acordou_cansado`, `aluguel_cobrado`, `mensagem_nova`, `candidatura_enviada`, `teste_aprovado`, `teste_reprovado`, `entrevista_aprovada`, `entrevista_reprovada`, `lembrete`, `vagas_novas`, `contratado`, `proposta_recusada`, `proposta_expirada`.

### Arquivos principais de core/

| Arquivo | O que faz |
|---|---|
| `game_state.gd` | Todos os dados da partida, `to_dict`/`from_dict` e `migrar` (SCHEMA_VERSION atual: 10) |
| `game_clock.gd` | Dia começa 07:00 (`INICIO_DIA` 420) e acaba 23:00 (`FIM_DIA` 1380). 1 dia = 300 s reais. Dia 1 é segunda |
| `simulation.gd` | `nova_partida`, `avancar_tempo`, `dormir` (energia, contas do mês, processo seletivo, vagas novas, lembretes) |
| `finance.gd` | INSS 2026, CLT líquido, adiantamento dia 15, formatação de moeda |
| `catalogo.gd` | Dados fixos: aparência, pets, origens, regiões (com salário, custo, vagas, remoto), vagas fixas antigas, `RECRUTADORES` |
| `processo_seletivo.gd` | Candidatura → resposta do RH (tempo por empresa, ghosting) → teste (prazo de 3 dias, nota mínima) → convite → entrevista → proposta. Refazer só após 30 dias. Mensagens do celular |
| `contratacao.gd` | Condições congeladas na candidatura, proposta com prazo, aceitar/recusar, emprego atual, chefe e calendário previsto de pagamentos |
| `banco_perguntas.gd` | Lê `data/perguntas.json` (teste técnico, 69 perguntas) e `data/entrevista.json` (entrevista, 15 perguntas) |
| `gerador_vagas.gd` | Feed do Linkadão: vagas novas todo dia, determinísticas pela `semente` do save |

### Cenas

- `abertura` (intro terminal) → `menu/tela_inicial` (Continuar, Novo jogo, Opções, Sair com efeito de desligar)
- `novo_jogo` (5 etapas: personagem, pet, origem, região, confirmar) → `mudanca` → `casa`
- `casa`: quitinete com personagem e pet andando, HUD, noite progressiva, pausa, fim do dia, botão do celular que vibra com notificação
- `celular`: aparelho na mão do personagem, apps em `scenes/celular/app_*.gd` (base `AppCelular`, área 548×204)
  - `app_inicio` (grade de apps, dormir), `app_vagas` (Linkadão), `app_mensagens` (caixa de entrada, link do teste/chamada, remarcar, apagar com confirmação)
    - Mensagens: abas Não lidas/Lidas com contadores. Só abrir a mensagem marca como lida; o conteúdo continua visível ao sair da lista de Não lidas. Mensagens novas preservam a aba e a leitura atual.
  - `app_empregos` (contrato atual, chefe animado, calendário previsto e propostas; apagar a mensagem não remove a proposta)
- `teste/teste_tecnico`: perguntas com cronômetro, stack elimina alternativas, cansaço reduz o tempo
- `entrevista/entrevista`: chamada de vídeo animada com entrevistador sorteado, barras de impressão e nervoso

## Regras do código

- Nomes do domínio em português (dia, saldo, aluguel, vaga), API do Godot em inglês.
- Indentação com tab. Tipagem estática sempre que possível. Atenção: `:=` não infere tipo de valor `Variant` (ex. `event.pressed`); declare o tipo.
- Dinheiro sempre em centavos (`int`). Formate só na interface (`Finance.formatar_moeda`, `formatar_curto`).
- O JSON do save devolve números como `float`: use `int()` ao ler.
- Campo novo no save: adicione em `to_dict`, `from_dict` e escreva um passo em `migrar` subindo `SCHEMA_VERSION`. Saves antigos nunca podem quebrar (já aconteceu: candidatura sem `convite_em`). Use `.get(campo, padrão)` em dados que vêm do save.
- Toda regra nova em `core/` ganha teste.
- Divisão inteira gera aviso no editor: use `>> 1`, `int(x / 60.0)` ou `@warning_ignore("integer_division")` na função.
- Em autoloads, use `load()` e não `preload()` para assets (o preload falha na primeira importação).
- Strings com aspas dentro de dicionários `const` precisam de escape (`\"fixe\"`).
- Cores só pela `Paleta`. Estilos pelo tema (`theme_type_variation`: Janela, Chip, ItemMenu, Titulo, Sub, Terminal, Primario, Cartao, Dica).
- Cenas novas seguem o padrão: raiz em tela cheia, `Fundo` (ColorRect), e um `Palco` de 844×390 centralizado (offsets −422, −195, 422, 195) com o conteúdo.
- Dentro dos apps do celular, nada pode passar de 548×204: use `ScrollContainer` para texto que pode crescer e deixe botões numa barra fixa (já houve botão sobreposto ao Sair).

## Regras de design (pedidas pelo dono do projeto)

- **Toda cena nasce animada** (personagens respirando, falando, reagindo, transições), e toda animação tem a versão parada quando `Settings.reduzir_movimento` estiver ligado.
- **Nada de NPC fixo repetido**: entrevistadores, chefes, colegas e clientes vêm de listas com modelos diferentes (aparência, jeito de falar, efeito no jogo) e se revezam. Exemplo pronto: `Catalogo.RECRUTADORES` com rodízio em `ProcessoSeletivo.sortear_recrutador`.
- Personagens são desenhados pelo `BonecoDev` a partir de um dicionário de aparência (mesmo formato de `Catalogo.personagem_padrao()`), então um modelo novo é só dado.
- **Sátira em tudo**, no estilo das redes de vagas e da vida corporativa, sem citar empresas reais (nomes inventados).
- Celular é o menu central. O relógio continua andando com o celular aberto.
- Textos em português do Brasil, com humor, curtos (tela pequena).
- No Linkadão, a linha vermelha "Na prática" mostra o lado negativo do trabalho com sátira. Requisitos e descrição ficam em texto neutro, sem duplicação nas vagas de saves antigos.

## Decisões de jogo já tomadas

- Economia: aluguel a cada 30 dias (R$ 650 na quitinete inicial, varia por região). CLT paga dia 15 (40%) e 30. PJ no 5º dia útil ou dia 10. Freela 50% ao fechar e 50% na entrega.
- Processo seletivo:
  - Tempo de resposta e chance de ghosting variam por empresa (`resposta` [min, max] em minutos, `ghosting` 0 a 1). Ghosting vira "sem resposta" após 10 dias, e aí pode se candidatar de novo na hora.
  - Teste: júnior 5 perguntas (60%), pleno 8 (75%), sênior 10 (90%). Prazo até 23:00 do 3º dia. Reprovou ou perdeu o prazo: 30 dias para tentar a mesma vaga.
  - Passou: convite às 8h do dia seguinte, entrevista no próximo dia útil às 10h. Link abre 15 min antes e fecha 1 h depois. Faltou = reprovado. Remarcar uma vez, com −10 de impressão.
  - Entrevista: impressão inicial 50 (+5 faculdade, −10 se remarcou), nervoso 25 (50 se cansado) mais o efeito do entrevistador. Nervoso ≥ 80 tira 10 no fim. Mínimo: júnior 55, pleno 65, sênior 75. Aprovado recebe mensagem de proposta (etapa `proposta`).
  - Proposta: vence às 23h do terceiro dia, contando o recebimento. Início no primeiro dia da escala após o prazo. Aceitar mantém os outros processos abertos (decisão do dono); aceitar outra encerra o emprego anterior imediatamente. Recusa ou expiração: 30 dias para tentar a mesma vaga. Chefe sorteado sem repetir o anterior, com efeito inicial no estresse.
  - Pagamentos: calendário previsto em meses de 30 dias. CLT dias 15/30; PJ e freela fixo no dia 10 ou quinto dia de segunda a sexta do mês seguinte. Banco credita salários e preserva recebíveis na troca de emprego; primeiro mês é proporcional aos dias de vínculo. Demonstrativo mostra salário contratado, período e cálculo. Datas de pagamento aparecem como dia do mês + número do mês, sem alterar os dias absolutos do save. Plantões condicionais não mudam os dias regulares da escala.
- Linkadão: 6 vagas no dia 1, 1 a 3 novas por dia, duram 5 a 12 dias, máximo 12 abertas, vaga com processo ativo não some. Tipos de empresa (startup, banco, consultoria, bigtech, agencia, agro) definem contrato, salário, resposta e ghosting. Selo "Contratação urgente" responde mais rápido; "Somos uma família" aumenta o ghosting.

## Plano de desenvolvimento

1. Novo jogo ✅
2. Celular como menu central ✅
3. Primeiro emprego: vagas ✅ → teste ✅ → entrevista ✅ → proposta e contratação ✅
4. Dia de trabalho ✅ (home office/presencial/híbrido, deslocamento, onboarding, daily, sprints, minigames, pausas e retorno)
5. Economia e casa (salário entrando, banco, upgrades de PC/setup/casa, mudança de moradia)
6. Freela, startup (pode contratar) e finais

### Proposta e contratação implementadas

- Ação `{tipo: "proposta", candidatura}` nas mensagens, salário revelado, aceitar/recusar e acesso pelo app Empregos.
- `s.emprego` guarda empresa, cargo, contrato, salário em centavos, escala, dias de trabalho, início, chefe e próximos pagamentos previstos. As condições ficam congeladas na candidatura.
- Save v6 recupera propostas antigas e renova seu prazo. Termos vêm do feed/catalogo; anúncio ausente usa padrão do nível e região. Negociação fica para depois.
- `tests/test_contratacao.gd` cobre regras e migração. `godot --headless -s tests/verificar_celular.gd` verifica ações, limites e acessibilidade sem escrever no save do jogador.

## Pendências conhecidas

- Testes de feed, entrevista, migrações e contratação verificados no Godot 4.8. Rode a suíte após cada alteração.
- Conferir no editor: altura dos entrevistadores atrás da mesa na cena da entrevista (posição calculada sem ver: `PESSOA` em `entrevista.gd`), altura dos cartões do Linkadão, opções da entrevista longas por cima da câmera.
- `quitinete.png` e `quitinete_noite.png` em `assets/art/casa` não são mais usadas.
- Banco: contas só são pagas manualmente, com confirmação e saldo suficiente. Save v7 preserva saldo antigo e começa a folha no dia seguinte à migração, sem crédito retroativo.

## Assets

- Arte gerada por código/pixel art em `assets/art/` (abertura, casa, novo_jogo, pets, celular, entrevista). `entrevista/chamada.png` tem a placa da empresa e a câmera do jogador vazias, preenchidas em tempo de execução, e não tem pessoa desenhada (o entrevistador é um `BonecoDev` ×4).
- Não usar imagens de terceiros nem personagens conhecidos.

## Regressões de interface

- `godot --headless -s tests/verificar_regressoes.gd` verifica escolha de corpo/altura, aparência após save e casa, limites do Linkadão, perguntas do teste técnico e demonstrativo PJ. Com janela, `-- --capturas` gera imagens em `/tmp/regressao-*.png`.
- No Linkadão, textos quebram dentro da largura disponível; não somar mínimos de colunas maiores que o app. No teste técnico, título e progresso ficam em linhas separadas, perguntas/opções rolam e Próxima fica no rodapé.

## Expediente e transporte implementados (save v8)

- `core/trabalho.gd`: jornada persistente, onboarding (pode pular), daily, tarefas em duas etapas (solução/revisão), interrupções, pausas, almoço, encerramento e review de sprint de 7–15 dias úteis. Colegas se revezam e têm ajuda/aparência/falas diferentes.
- `core/transporte.gd`: ônibus 120 min, carro por app 60 min, carro próprio 45 min, moto 35 min, bicicleta 90 min. App: 25% de cancelamento na primeira tentativa de cada trecho; perde 20 min sem cobrança; segunda tentativa garantida. Resultado determinístico por save/dia/trecho.
- Garagem: bicicleta, moto e carro comprados à vista com confirmação e extrato. Combustível de ida/volta reservado na saída; bicicleta perde 25 de energia por trecho. Retorno a pé (180 min, −35 energia) resolve falta de saldo para quem veio de ônibus/app. Valores são balanceamento do jogo e variam com a região.
- Acesso: botão Trabalhar na casa, app Expediente na grade e atalho em Empregos. Garagem na grade. Em trânsito/escritório não pode dormir nem aceitar outro emprego; deve voltar para casa. Fechar e continuar retoma o local e a etapa.
- Escalas explícitas 7h–16h, 8h–17h e 9h–18h são respeitadas. Texto flexível/sem horas usa 9h–18h. Híbrido usa escritório seg/qua/sex e remoto ter/qui, sempre respeitando os dias contratuais. O despertar antecipa até 2h antes da entrada presencial.
- Atrasos, faltas, saída antecipada e entregas afetam confiança. Confiança não altera salário nem dispara demissão nesta versão; Banco mantém o calendário contratado. Sprint transfere pendências dentro da capacidade da próxima.
- Sem hora extra: expediente encerra no horário e novos blocos exigem 90 min disponíveis. Retornos tardios terminam, no máximo, às 23h (limite do relógio do jogo).
- Save v8 guarda `trabalho` e `veiculos`; migração conserva saldo/contrato e inicia obrigações no dia seguinte, sem faltas retroativas. Todo número da jornada volta do JSON como int.
- Eventos: `hora_trabalho`, `trabalho_atualizado`, `motorista_cancelou`, `veiculo_comprado`, `banco_atualizado`.
- `tests/test_trabalho.gd` cobre regras/migração; `godot --headless -s tests/verificar_trabalho.gd` percorre UI com save isolado. Com janela, `-- --capturas` gera `/tmp/trabalho-*.png`.

## Daily agendada e home office (save v9)

- `AgendaTrabalho`: daily 45 min após a entrada, duração de 15 min, janela de entrada de 30 min. Notifica globalmente na casa, no celular ou no expediente. **Adiar usa 5 minutos do jogo**, persiste o horário e chama novamente como convocação do chefe; não estende o limite de entrada.
- App Agenda habilitado no dock. Mostra horário, status e próxima convocação. O quadro mantém as atividades/minigames e permite aguardar a daily. Não inicia blocos de 90 min que atravessem a reunião pendente.
- Falta à daily: −6 confiança uma vez e justificativa obrigatória ao entrar/retomar o expediente (inclusive no dia seguinte). Atraso na entrada também abre conversa. Transparência dá +2; cancelamento comprovado +4; desculpa de cancelamento sem evidência −3; culpar colega −4. Bônus não se repete. Depois continua onboarding/reunião/tarefa pendente.
- `ui/convite_daily.gd` é CanvasLayer instalado por Game com o tema pixelado. Respeita pausa/reduzir movimento e usa os sinais do jogo, sem relógio separado.
- `BonecoDev.sentado` mantém a aparência e desenha pernas dobradas; ambiente tem cadeira, monitor com base, teclado, mouse e gabinete. Colega/chefe remoto aparece como retrato dentro do monitor durante chamada/conversa.
- v9 preserva o expediente antigo e dispensa a daily do dia de migração, sem penalidade retroativa; a agenda passa a valer no próximo dia de trabalho.
- Testes: `tests/test_agenda_trabalho.gd` e `godot --headless -s tests/verificar_daily.gd`. Capturas: `godot -s tests/verificar_daily.gd -- --capturas` → `/tmp/daily-*.png`.

## Desktop e minigames por especialidade (save v10)

- Ao iniciar o expediente, a tela passa ao computador: `ui/computador_trabalho.gd`, quadro Tralha e chat Zlack com notificações ascendentes. Na daily/onboarding/justificativa, a conversa usa a área disponível. Antes da entrada e no trajeto, permanece o ambiente.
- `core/desafios_trabalho.gd`: três atividades por especialidade (front/mobile/back/devops/dados), quatro alternativas embaralhadas: uma correta, uma parcial com bug e duas erradas. Front/Mobile mostram botão/login/dashboard; Back/Dados mostram comando; DevOps monta três nós de pipeline/cloud/credenciais, acumulando os erros das etapas.
- Ticket vai para andamento ao pegar, revisão após solução correta/parcial, concluído só depois de revisão correta. Parcial marca BUG e não conta entrega; revisão remove o bug. A variante acompanha o ticket quando ele atravessa sprints.
- Cronômetro: 60 minutos do jogo por desafio, +30 com poder. Expira também fora da tela; pausa do jogo pausa o cronômetro. O tempo de decisão conta dentro do bloco de 90 min. Seleção, prazo, poderes, pipeline montada e bugs persistem.
- Habilidades de 0 a 5: N1 elimina um erro; N2 dá +30 min; N3 elimina um erro e a alternativa com bug; N5 de Dados/IA libera Claudete, que responde corretamente. Cada poder é usado uma vez por desafio. Três entregas revisadas aumentam um ponto na especialidade, até 5.
- Contratação congela também a stack. v10 recupera a especialidade da candidatura/cargo antigo e atualiza títulos pendentes; desafio legado em andamento mantém as alternativas antigas até ser respondido. Sem perda de saldo ou progresso.
- Animação de execução, cursor e pipeline respeitam `Settings.reduzir_movimento`. Notificações não capturam cliques e desaparecem ao abrir minigame.
- Testes: `tests/test_desafios_trabalho.gd`, `godot --headless -s tests/verificar_desktop.gd`; capturas com `godot -s tests/verificar_desktop.gd -- --capturas` em `/tmp/desktop-*.png`.
