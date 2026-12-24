# Celular V4 e Linkadão V4: integração

Estado: CANDIDATA A ACEITE VISUAL. A primeira entrega foi reprovada no aceite visual e funcional (sobreposições, elementos fora das molduras, "Ver vaga" sem resposta); a correção de 2026-12-21 está descrita abaixo e aguarda a aprovação humana. O proprietário aprova. Integrado em 2026-12-21 a partir de `vida-de-dev-celular-v4-linkadao-assets.zip` (arquivado em `_arquivo_local/pacotes/importados/`). A prova isolada do pacote (`prova_godot/`) e o `project.godot` dela não entraram no projeto.

## Composição

Viewport 844×390. O smartphone fica em retrato, fixo em (624,18,190,354), em todos os estados. O painel do app fica à esquerda em (20,18,584,354), com 20 px de distância. Molduras PNG vazias (`assets/art/ui/celular_v4/componentes/`) com controles reais por cima. Nada gira para paisagem.

- Abrir o celular mostra só o telefone. A home fica sempre interativa, inclusive com o painel aberto.
- Tocar num app ativo abre o painel com fade e 8 px de deslize (180 ms). Trocar de app substitui o conteúdo do mesmo painel. Tocar no app já aberto não remonta nada.
- Fechar painel volta à home. Fechar celular remove os dois.
- Esc: modal → navegação interna → painel → celular, uma etapa por tecla. Toque no fundo escurecido segue a mesma ordem a partir do painel.
- Reduzir movimento e execução sem janela: transições instantâneas.
- Tudo em `CanvasLayer` 10, acima do mundo e do HUD. Popups e a confirmação ficam acima do painel e do telefone, com clique bloqueado atrás.
- Na quitinete, HUD (relógio, status, botões) e o aviso somem durante a consulta e voltam no mesmo estado ao fechar, com o foco no botão Celular. O personagem e o pet continuam no mundo, escurecidos, sem mudar de posição ou rota. Em cenas sem `Moradores` (expediente), a cópia do personagem pelo paper doll aparece só sem painel aberto.

## Home

Coordenadas locais à carcaça, medidas no interior real da tela de `carcaca-vertical.png` (x 21..169, y 18..336, notch até y 21, câmera x 90..101 até y 31, cantos arredondados): hora (28,24,58,17) e bateria (116,24,46,17) com a energia real do dev, marca (25,42,140,15), grade 3×3 em (23,60) com botões 46×60 e passo 49×64 (3 px entre colunas, 4 px entre linhas), ícones 38×38, nomes em VT323 12/11/10 px escolhidos pela largura real (≤ 44 px), paginação (25,256,140,22) só com "1 / 2" entre as setas, e Fechar (45,290,100,22), 12 px abaixo da paginação. O manifesto antigo (x 14..176) passava da tela. App aberto em ouro (o botão não é plano, senão o realce não aparece), bloqueado em cinza, foco em azul, todos dentro do botão. Selo de vagas novas e mensagens não lidas reais, dentro do botão.

Rotas: `vagas` Linkadão, `empregos` Contratos, `banco`, `mensagens`, `agenda`, `saude`, `trabalho` Expediente, `transporte` Garagem. Imóveis, Casa, Mochila e AbreFácil continuam bloqueados. Estudos e Evolução aparecem como planejados, sem rota. A home não tem Dormir; a ação continua no botão da quitinete (`Celular.dormir()` foi mantido na API).

## Apps existentes

Os apps legados usam a área segura (24,54,536,204) do painel (antes 548 px, que encostava no chanfro), com cabeçalho (título ou marca e subtítulo) e rodapé Voltar / Fechar painel do celular. Cada um mantém o próprio scroll. Não foram redesenhados nesta tarefa.

## Linkadão V4

`app_vagas.gd` declara `painel_cheio()` e ocupa o painel inteiro com o layout do manifesto: cabeçalho (32,22,516,22), abas (24,50,536,24), busca e filtro (24,80,536,24), lista (24,112,536,180), detalhe (24,50,536,242) e rodapé (24,300,536,24), todos em `TemaCelularV4.PAINEL_*` e dentro do interior real de `painel.png` (x 16..565, y 15..337, chanfros de ~18 px). Botões do rodapé 170×24 (fonte 15) também nos apps legados. Um scroll vertical por tela, sem scroll horizontal. Cards com altura mínima de 58 (vaga) e 54 (candidatura), crescendo quando o texto quebra.

- Vagas: contador real de vagas novas, busca, filtros existentes (`PainelFiltrosLinkadao`), cards com logo do catálogo, cargo, empresa · modalidade, stack, remuneração, situação real (estado da candidatura ou "Nova" se postada hoje) e "Ver vaga". Sem badge de concorrência ou probabilidade.
- Detalhe: resumo (cargo, empresa, modalidade, salário), chips de contrato, stack, nível e jornada, benefícios (verde), pontos negativos (coral), requisitos e alertas satíricos (lilás: "Na prática" e a frase da empresa). Rodapé "Voltar às vagas" e "Candidatar-se". A candidatura passa por confirmação (`Celular.confirmar`); Cancelar não muda nada; Confirmar chama `Linkadao.candidatar` uma vez e o popup vem do resultado real. Duplicada é bloqueada.
- Candidaturas: contador real, busca por cargo, empresa e stack, filtro por grupo (só os grupos atingidos e "Outros"), cards com status objetivo (rótulo real da etapa), glifo e cor do grupo, frase, data rotulada ("Atualizada" com `dia_resultado`, senão "Candidatura" com `dia_envio`) e chevron. O card abre o detalhe no mesmo painel, com histórico montado só dos campos salvos e a ação real (teste, entrevista, proposta) quando existe.
- Voltar do detalhe restaura filtro, busca e rolagem. Eventos do jogo atualizam sem fechar o painel.

### Status e frases

`StatusCandidaturaV4` (`ui/celular_v4/status_candidatura_v4.gd`) só apresenta. Mapeamento: enviada e sem resposta → aguardando; teste, aprovado, entrevista e proposta → próxima etapa; reprovada → não selecionado; contratada → contratado. Proposta não é contratado; ghosting não é rejeição. Expirada, faltou, proposta expirada ou recusada e encerrada ficam neutras com o rótulo real. Frases em `data/linkadao/frases_candidaturas_v4.json` (34 de grupo + 10 contextuais); contextual só quando a etapa comprova o evento. A escolha usa o hash de id + grupo + evento (etapa e dia da mudança), sem o RNG da partida: a frase não muda ao rerenderizar, reabrir ou carregar o save.

Lacuna registrada: o save não guarda log de eventos da candidatura, só o estado atual e algumas datas. O detalhe mostra isso em vez de inventar histórico. Schema 14 intacto.

### Salário "A combinar" (decisão de produto, 2026-12-22)

Sátira intencional: vaga anunciada como "A combinar" segue "A combinar" durante todo o processo (enviada, teste, entrevista, reprovada etc.) e o valor só aparece quando chega a proposta e nas etapas depois dela ("Salário, revelado só na proposta: R$ X/mês"). Vaga com salário no anúncio mostra o valor normalmente. Regra única em `Linkadao.salario_candidatura` / `Linkadao.salario_oculto_na_candidatura`, usada pelo detalhe da candidatura (`SalarioCandidatura`) e por `Linkadao.candidaturas`. `ProcessoSeletivo.candidatar` grava `salario_oculto` na candidatura (campo novo e opcional, sem mudar o schema 14); o valor real continua em `condicoes` para a proposta. Save antigo sem o campo: confere o anúncio no feed e no catálogo; sem anúncio para conferir, não revela.

## Correção pós-reprovação (2026-12-21)

- "Ver vaga" agora é um `Button` real (antes um `Label` dentro do card). Causa raiz do clique perdido: com `emulate_touch_from_mouse`, cada clique chega também como toque emulado; `CartaoV4` misturava a posição global do mouse com a posição local do toque e tratava o clique como arrasto. O card ignora eventos emulados, usa a mesma referência nas duas pontas e só emite `pressed` com soltura dentro do card e deslocamento ≤ 8 px.
- Eventos do jogo durante um clique na lista adiam a remontagem até soltar; `abrir_detalhe` e `abrir_candidatura` são idempotentes.
- Um `Control` nunca fica menor que o tamanho mínimo do momento em que recebeu `size`, e não encolhe depois. Rótulos e botões criados com o tema padrão cresciam (hora 23 px, rodapé 30 px, campo de busca 40 px). A home guarda o retângulo de projeto e reaplica depois de fontes e estilos; o rodapé do painel e a barra de busca recebem posição e tamanho no fim da montagem. O glifo da busca usa 16 px (metade exata, vizinho mais próximo), porque `LineEdit` não limita ícone.
- Sem `clip_contents` para esconder estouro nos apps legados: as abas do Banco dividem a largura real (536 px) em vez de 4×134 + espaços.

## Arquivos

- `assets/art/ui/celular_v4/` (2 molduras, 15 ícones, 12 glifos, manifesto). Importação sem perda, sem mipmap, `fix_alpha_border` falso; filtro Nearest nos nós.
- `ui/celular_v4/tema_celular_v4.gd` (`TemaCelularV4`), `ui/celular_v4/status_candidatura_v4.gd`.
- `scenes/celular/celular.tscn`, `celular.gd`, `app_inicio.gd`, `app_vagas.gd`; `scenes/casa/casa.gd` (HUD oculto durante a consulta).
- `referencia/celular/v4/` (referências aprovadas e contrato visual; nunca usadas como textura).
- Rollback: `referencia/celular/v3_rollback/` (cena, script e home do V3 paisagem, Linkadão V1 e testes V3). A arte V3 continua em `assets/art/ui/celular_v3/`. `referencia/linkadao/v1_rollback/` guarda o verificador V1 e a captura de GIFs V1.

## Validação

- `python3 tools/validar_celular_v4.py`: valida o pacote no repositório.
- `godot --headless -s tests/rodar_testes.gd` (inclui `test_celular_v4.gd`).
- `godot --headless -s tests/verificar_linkadao.gd` (casca V4 e Linkadão V4).
- `godot -s tests/verificar_linkadao.gd -- --capturas` e `godot -s tests/capturar_celular_v4.gd`; GIF com `python3 tools/montar_gif_celular_v4.py`. Saída em `_arquivo_local/relatorios_validacao/celular_v4/`.
- `godot --headless -s tests/verificar_celular_v4_interacao.gd`: entrada real (mouse, toque, roda e teclado por `Input.parse_input_event`, com a emulação toque↔mouse do projeto; nenhum clique chama `abrir_detalhe()` direto) e geometria contra o interior real dos dois PNGs (2 px de folga), sem colisão na home e sem contêiner crescendo além da faixa. Com janela: `godot -s tests/verificar_celular_v4_interacao.gd -- --escala=1 --capturas` e `-- --escala=2 --capturas --gif` (844×390 e 1688×780). A janela de teste deixa o mouse real passar, para o cursor de quem está no computador não cancelar cliques. Saída em `_arquivo_local/relatorios_validacao/celular_v4_correcao/<escala>x/`; GIF com `python3 tools/montar_gif_celular_v4.py --entrada celular_v4_correcao/2x/quadros --saida celular_v4_correcao/fluxo_candidatura.gif --ms 33 --reduzir 2`.
