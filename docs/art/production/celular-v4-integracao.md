# Celular V4 e Linkadão V4: integração

Estado: CANDIDATO A ACEITE EM JANELA REAL. O proprietário aprova. Integrado em 2026-12-21 a partir de `vida-de-dev-celular-v4-linkadao-assets.zip` (arquivado em `_arquivo_local/pacotes/importados/`). A prova isolada do pacote (`prova_godot/`) e o `project.godot` dela não entraram no projeto.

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

Coordenadas do manifesto, locais à carcaça: cabeçalho (14,39,162,43) com hora e bateria (energia real do dev), grade 3×3 em (14,87) com células 54×65, paginação (14,287,162,24) e Fechar (14,314,162,23). App aberto em ouro, bloqueado em cinza, foco em azul. Selo de vagas novas e mensagens não lidas reais.

Rotas: `vagas` Linkadão, `empregos` Contratos, `banco`, `mensagens`, `agenda`, `saude`, `trabalho` Expediente, `transporte` Garagem. Imóveis, Casa, Mochila e AbreFácil continuam bloqueados. Estudos e Evolução aparecem como planejados, sem rota. A home não tem Dormir; a ação continua no botão da quitinete (`Celular.dormir()` foi mantido na API).

## Apps existentes

Os apps legados usam a área segura (18,64,548,204) do painel, com cabeçalho (título ou marca e subtítulo) e rodapé Voltar / Fechar painel do celular. Cada um mantém o próprio scroll. Não foram redesenhados nesta tarefa.

## Linkadão V4

`app_vagas.gd` declara `painel_cheio()` e ocupa o painel inteiro com o layout do manifesto: cabeçalho (16,12,552,32), abas (16,46,552,26), busca e filtro (16,74,552,28), lista (16,104,552,196), detalhe (16,46,552,254) e rodapé (16,304,552,34). Um scroll vertical por tela, sem scroll horizontal. Cards com altura mínima de 66 (vaga) e 58 (candidatura), crescendo quando o texto quebra.

- Vagas: contador real de vagas novas, busca, filtros existentes (`PainelFiltrosLinkadao`), cards com logo do catálogo, cargo, empresa · modalidade, stack, remuneração, situação real (estado da candidatura ou "Nova" se postada hoje) e "Ver vaga". Sem badge de concorrência ou probabilidade.
- Detalhe: resumo, chips de contrato, stack, nível e jornada, pontos positivos (verde), negativos (coral), requisitos e frase da empresa. Rodapé "Voltar às vagas" e "Candidatar-se". A candidatura passa por confirmação (`Celular.confirmar`); Cancelar não muda nada; Confirmar chama `Linkadao.candidatar` uma vez e o popup vem do resultado real. Duplicada é bloqueada.
- Candidaturas: contador real, busca por cargo, empresa e stack, filtro por grupo (só os grupos atingidos e "Outros"), cards com status objetivo (rótulo real da etapa), glifo e cor do grupo, frase, data rotulada ("Atualizada" com `dia_resultado`, senão "Candidatura" com `dia_envio`) e chevron. O card abre o detalhe no mesmo painel, com histórico montado só dos campos salvos e a ação real (teste, entrevista, proposta) quando existe.
- Voltar do detalhe restaura filtro, busca e rolagem. Eventos do jogo atualizam sem fechar o painel.

### Status e frases

`StatusCandidaturaV4` (`ui/celular_v4/status_candidatura_v4.gd`) só apresenta. Mapeamento: enviada e sem resposta → aguardando; teste, aprovado, entrevista e proposta → próxima etapa; reprovada → não selecionado; contratada → contratado. Proposta não é contratado; ghosting não é rejeição. Expirada, faltou, proposta expirada ou recusada e encerrada ficam neutras com o rótulo real. Frases em `data/linkadao/frases_candidaturas_v4.json` (34 de grupo + 10 contextuais); contextual só quando a etapa comprova o evento. A escolha usa o hash de id + grupo + evento (etapa e dia da mudança), sem o RNG da partida: a frase não muda ao rerenderizar, reabrir ou carregar o save.

Lacuna registrada: o save não guarda log de eventos da candidatura, só o estado atual e algumas datas. O detalhe mostra isso em vez de inventar histórico. Schema 14 intacto.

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
