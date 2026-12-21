# Moradias V1

Candidato visual. O aceite do proprietário ainda não está registrado.

## O que está no jogo

A quitinete jogável em `scenes/casa` usa `CompositorMoradia`. A arte antiga `assets/art/casa/quitinete_vazia.png` permanece no disco para rollback. `quitinete.png` e `quitinete_noite.png` continuam sem uso.

Camadas:

1. Paisagem da janela.
2. Estrutura (`quitinete`, `apartamento`, `casa`).
3. Mobília modular.
4. Personagem e pet em `Moradores`.
5. Iluminação por período.
6. HUD da casa.

O canvas fonte é 1024×474. A conversão para o palco 844×390 é uniforme, com arredondamento para pixel inteiro. `FiguraPersonagem` e `CompositorPet` continuam no tamanho nativo.

## Catálogo

`core/catalogo_moradias_v1.gd` lê `assets/art/moradias/v1/manifesto.json`.

Regiões com paisagem: Paraíba, São Paulo e Amazonas. Qualquer outro lugar usa vista neutra. A integração não troca a região escolhida por outra.

Períodos, pelo `Game.state.minuto`:

- Manhã: 07:00–08:59
- Dia: 09:00–16:59
- Tarde: 17:00–18:59
- Noite: 19:00–23:00

A paisagem usa a arte do período. Estrutura, móveis, personagem e pet recebem o mesmo tom. Não há segundo relógio.

A casa jogável mostra a quitinete inicial. No candidato V1.2, a cama é horizontal com cabeceira à esquerda, e a estação usa mesa, cadeira, notebook e caneca em 3/4. Os IDs continuam `cama/01_colchao`, `mesa/01_simples`, `cadeira/01_madeira`, `computador/01_notebook` e `decoracao/caneca`. Notebook e caneca são filhos do tampo. Upgrade, apartamento e casa seguem a arte V1. Troca de nível existe no laboratório. Não há compra, preço nem campo novo no save.

Na quitinete candidata, as caixas usam a âncora inferior da pilha e apoiam no piso, à frente da geladeira. O vão da porta permanece livre. Os potes de água e ração ficam lado a lado, com as bases no mesmo plano e folga pela largura visível. Apartamento e casa, no laboratório, usam a mesma regra de potes. Os PNG originais não foram redesenhados.

## Laboratório

`scenes/dev/laboratorio_moradias.tscn` fica fora do fluxo do jogador. Alterna as três moradias, níveis de móveis, regiões, períodos, pet, piloto ilustrado, reduzir movimento, âncoras e circulação preliminar.

O piloto de 20 quadros fica em `referencia/moradias/v1/piloto_dev/`. Não substitui o paper doll. `pronto_paper_doll` continua 0.

## Porta e circulação candidatas

A quitinete usa `quitinete_v3b.png` com o vão aberto. `quitinete.png` permanece para rollback. `CompositorMoradia` desenha o batente fixo e sete quadros da folha. A porta fecha no repouso. O clique na porta aproxima o personagem; a pose de alcance só entra no preset V3B.1.

`NavegacaoPisoMoradia` planeja o piso. `MotorRotaPetV2` desloca. Cama, cadeira, mesa, computador, geladeira, fogão, potes, caixas, paredes, porta fechada e a faixa do HUD bloqueiam. O trecho livre usa 8 amostras por pixel, para o vão da porta não raspar as caixas. Na revisão V1.2 a pegada da cama, da mesa e da cadeira vem do manifesto novo. A chegada espera o personagem no interior e manda o pet a `pe_pet`. Personagem e pet ordenam pelo pé. A cadeira ainda é um PNG inteiro; encosto e assento separados esperam pose de contato.

## O que ainda não entrou

- Poses modulares de andar para as outras 70 geometrias, sentar, deitar, café, geladeira e carinho.
- Passagem da porta para altura alta. A folha livre mede cerca de 234 px; a altura alta ainda não foi liberada.
- `scenes/mudanca` saiu do fluxo; fica como rollback.
- Pose de carregar o aquário na chegada.
- Aquário. O peixe usa `CompositorPet`, sem sprite de aquário neste pacote.
- Apartamento e casa no fluxo jogável.
- Plantas de quarto, banheiro e quintal.
- Revisão em 3/4 dos upgrades, do apartamento e da casa.
- Poses de sentar, deitar, dormir e programar na estação residencial.
- Aceite visual.

Validador: `python3 tools/validar_moradias_v1.py` e `python3 tools/validar_moradias_v12.py`. Testes: `tests/test_moradias_v1.gd`, `tests/test_moradias_v11.gd`, `tests/test_moradias_v12.gd`, `tests/verificar_moradias_v1.gd`, `tests/verificar_moradias_v11.gd` e `tests/verificar_moradias_v12.gd`. Contrato: [production/moradias-v1.md](production/moradias-v1.md) e [production/moradias-v12-mobilia.md](production/moradias-v12-mobilia.md). Capturas da correção V1.1 em `_arquivo_local/relatorios_validacao/moradias_v11/`. Capturas da V1.2 em `_arquivo_local/relatorios_validacao/moradias_v12/`.

## Introdução de partida nova

Candidata a aceite visual desde 2026-12-21. Novo Jogo → Confirmar abre direto `scenes/casa`. A introdução roda na própria quitinete jogável, com a mesma composição que fica no jogo. `scenes/mudanca` e `quitinete_vazia.png` ficam só para rollback, fora do fluxo.

- `Game.chegada_pendente` é consumida no `_ready` da casa, em todos os caminhos (inclusive com caminhada desligada). Carregar save, voltar do trabalho ou fechar o celular não repetem.
- `Moradores` continua dono da chegada: estabelecimento (1,6 s, porta fechada, sem moradores), porta abrindo pelos sete quadros de `CatalogoPortaV3B`, personagem entrando com caminhada real, cão ou gato entrando atrás, porta fechando assim que os dois saem do vão (o pet termina o caminho com a porta fechando), olhar em volta quando há repouso direcional.
- `CinematicaChegada` (`ui/cinematica_chegada.gd`) é só a camada: faixas, legendas, aviso do Linkadão, Pular e Continuar. Não desenha cenário nem moradores.
- Aparência sem caminhada ou sem passagem pela porta (altura alta): corte curto de 0,6 s (`Moradores.DURACAO_CORTE`). A tela escurece, o personagem aparece já dentro num ponto livre, a tela clareia. Não há caminhada falsa nem travessia de parede. O corte não é cobertura de animação.
- Peixe: o aquário já está no lugar (`pe_peixe`); o peixe não anda pela porta. A pose de carregar o aquário não existe e não é usada. Sem pet, a etapa some.
- Legendas: "Enfim, seu primeiro lar. Pequeno, mas o boleto é grande.", a fala do pet e, no fim, saldo, aluguel e prazo reais da partida. O aviso do Linkadão usa `s.vagas.size()`. Não há número fixo.
- Na tela final o personagem fica parado (sem rotina autônoma) até Continuar. Na saída, o HUD aparece depois que o aviso do Linkadão some.
- Relógio parado (`Game.rodando = false`) e HUD escondido do começo até Continuar ou Pular. Toque no mundo e celular não respondem. Esc pula; no fim, Esc continua.
- Pular cancela rotas, põe personagem e pet em pontos livres, fecha a porta, libera o jogo e mostra o aviso do Linkadão no HUD.
- Reduzir movimento: a chegada termina no mesmo quadro e a camada abre direto no fim, sem animação.
- Caminhada desligada nas opções: moradores parados no lugar, só legendas e aviso.

Teste: `godot --headless -s tests/verificar_introducao.gd`. Quadros: `godot -s tests/capturar_introducao.gd`, depois `python3 tools/montar_gif_introducao.py`.

### Cobertura da chegada (auditoria 2026-12-21)

| Aparência | Caminhada | Porta | Como entra na introdução |
|---|---|---|---|
| V3A masculino médio/médio, camiseta, curto, sem óculos e barba | sim | passa | anda pela porta |
| V3A feminino médio/médio, camiseta, curto, sem óculos e barba | sim | passa | anda pela porta |
| V3B.1 masculino médio/médio, camiseta, curto, barba longa, óculos, Pintada | sim | passa | anda pela porta |
| V3B.1 masculino gordo/alto, mesma roupa e acessórios | sim (aprovada) | não passa (241 px > folha de ~234 px) | corte curto |
| Todas as outras combinações (70 geometrias e variações de cabelo, roupa, acessório, cor) | não | não se aplica | corte curto |

O corte preserva a aparência escolhida e não conta como cobertura de animação. Depois da chegada, aparência sem caminhada fica parada: `Moradores.pode_andar()` bloqueia rotina, clique no piso e rota, para a figura nunca deslizar de frente (correção de 2026-12-21, captura do proprietário com barba longa e sem óculos). Pendências de produção: caminhada para as outras geometrias, recoloração na caminhada, passagem de altura alta pela porta e pose de carregar o aquário.
