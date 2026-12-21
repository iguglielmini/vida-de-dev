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

A casa jogável mostra a quitinete inicial: colchão, mesa simples, notebook, cadeira de madeira, geladeira antiga e caixas. Troca de nível existe no laboratório. Não há compra, preço nem campo novo no save.

Na quitinete candidata, as caixas usam a âncora inferior da pilha e apoiam no piso, à frente da geladeira. O vão da porta permanece livre. Os potes de água e ração ficam lado a lado, com as bases no mesmo plano e folga pela largura visível. Apartamento e casa, no laboratório, usam a mesma regra de potes. Os PNG originais não foram redesenhados.

## Laboratório

`scenes/dev/laboratorio_moradias.tscn` fica fora do fluxo do jogador. Alterna as três moradias, níveis de móveis, regiões, períodos, pet, piloto ilustrado, reduzir movimento, âncoras e circulação preliminar.

O piloto de 20 quadros fica em `referencia/moradias/v1/piloto_dev/`. Não substitui o paper doll. `pronto_paper_doll` continua 0.

## O que ainda não entrou

- Fluxo de porta, caminhada e chegada na casa jogável. `scenes/mudanca` permanece com legendas. O piloto V3A anda só no Character Lab.
- Poses modulares de andar para as 72 geometrias, sentar, deitar, café, geladeira e carinho.
- Colisão e rota que desviam da mobília. A faixa `area_passeio` continua preliminar.
- Aquário. O peixe usa `CompositorPet`, sem sprite de aquário neste pacote.
- Apartamento e casa no fluxo jogável.
- Plantas de quarto, banheiro e quintal.
- Aceite visual.

Validador: `python3 tools/validar_moradias_v1.py`. Testes: `tests/test_moradias_v1.gd`, `tests/test_moradias_v11.gd`, `tests/verificar_moradias_v1.gd` e `tests/verificar_moradias_v11.gd`. Contrato: [production/moradias-v1.md](production/moradias-v1.md). Capturas da correção V1.1 em `_arquivo_local/relatorios_validacao/moradias_v11/`.
