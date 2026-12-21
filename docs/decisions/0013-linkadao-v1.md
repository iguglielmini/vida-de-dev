# ADR 0013 — Linkadão V1: catálogo de empresas fictícias e app de vagas

## Contexto

O Linkadão já existia como um feed de cartões dentro do celular (`app_vagas.gd`), com empresas de nome sorteado (prefixo e sufixo) e toda a informação no próprio cartão. O pacote `vida-de-dev-linkadao-catalogo-satira-v1.zip` trouxe 60 empresas fictícias e satíricas em nove regiões, com 120 vantagens, 120 desvantagens, 60 frases de recrutamento, um validador e uma proposta de ADR. O pacote original foi guardado em `referencia/linkadao/`.

## Problema

O jogador precisava escolher vagas comparando vantagens e desvantagens, não só salário, e o app não tinha busca, filtros, detalhe, histórico nem identidade visual própria. Ao mesmo tempo, nada disso podia criar uma segunda economia, um segundo sistema de contratação ou efeitos de RPG sem aprovação.

## Decisão arquitetural

Separação em camadas, cada uma com uma responsabilidade:

| Camada | Arquivo | Responsabilidade |
|---|---|---|
| Dados | `data/linkadao/empresas_v1.json` | Catálogo do pacote, sem alteração |
| Dados | `data/linkadao/integracao_v1.json` | Liga setor ao tipo de empresa do `GeradorVagas`, perfil à stack do jogo e região do pacote ao grupo de região do jogo |
| Dados | `data/linkadao/identidade_v1.json` | Cor, iniciais, glifo e logo de cada empresa (gerado) |
| Dados | `data/linkadao/textos_v1.json` | Todo texto de interface e de sátira do app, inclusive popups |
| Catálogo | `core/catalogo_linkadao.gd` | Lê os quatro JSON. Não tem regra |
| Resolução | `core/linkadao.gd` | Monta a "oportunidade" para a tela, filtra, busca, diz o estado do botão e chama o `ProcessoSeletivo` |
| Geração | `core/gerador_vagas.gd` | Passa a sortear a empresa no catálogo, sempre na região do jogador |
| Componentes | `ui/linkadao/*.gd` | Cartão, detalhe, painel de filtros, linha de candidatura e estilo |
| Navegação | `scenes/celular/app_vagas.gd` | Aba, busca, filtros, lista e detalhe |
| Celular | `scenes/celular/celular.gd` | Animação de abrir e guardar, marca do app no cabeçalho, voltar por dentro do app, popup central |

A interface só lê dados. Salário vem de `Catalogo.salario_da_vaga`, candidatura de `ProcessoSeletivo.candidatar`, proposta do app Empregos. Nenhuma regra foi copiada.

## Modelo de dados

Empresa do catálogo (somente leitura): `id_proposto`, `nome_ficticio`, `mercado_proposto`, `regiao_proposta`, `setor`, `estado_regiao`, `vantagens[2]`, `onus[2]`, `frase_recrutamento`, `perfis_propostos`, `efeitos_habilitados` (sempre `false`).

Vaga do save: ganhou só o campo opcional `empresa_id`. Vagas antigas não têm o campo e continuam funcionando: a empresa é procurada pelo nome e, sem achar, a vaga aparece sem as linhas do catálogo. O schema do save continua 14. Não houve migração.

"Oportunidade" (`Linkadao.oportunidade`) é um dicionário calculado na hora para a tela. Não vai para o save.

## Integração com recrutamento

- O cartão abre o detalhe. O botão do detalhe usa `Linkadao.estado`, que lê `ProcessoSeletivo.situacao`, `pode_candidatar`, `janela_entrevista` e `dias_para_refazer`.
- `Linkadao.candidatar` só decide qual popup mostrar: vaga encerrada, candidatura duplicada, bloqueada por 30 dias ou enviada. A candidatura em si é `ProcessoSeletivo.candidatar`.
- Teste, entrevista e proposta seguem as cenas e o app Empregos de antes.
- A aba Candidaturas lista `s.candidaturas` com a etapa e o próximo passo.
- "Requisitos insuficientes" não bloqueia nada, porque essa regra não existe. O detalhe mostra o nível do jogador na stack da vaga e o efeito que já existe no teste técnico (mais tempo e alternativas eliminadas).

## Vantagens e desvantagens

Vantagens da decisão: a sátira fica em dados e pode crescer sem mexer em código; a interface não conhece regra de jogo; o feed continua determinístico pela semente; saves antigos funcionam sem migração.

Desvantagens: o feed de um save existente muda a partir da próxima vaga sorteada (as já abertas ficam iguais); o tipo de empresa vem de uma tabela de setores feita à mão; perfis sem stack no jogo (QA, Suporte, Produto, Consultoria) são ignorados; a área do app continua 548×204, então o cartão mostra pouco e o detalhe rola.

## Sistema internacional

37 empresas entram nas quatro regiões jogáveis (Brasil 10, América Latina 6, EUA 12, Europa 9). As 23 de Canadá, Ásia, Oceania, Oriente Médio e África ficam no catálogo com `estado_regiao = expansao_futura` e nunca aparecem no feed. A criação de personagem não mudou. O salário usa a moeda e o salário de referência do lugar do jogador, como antes. O filtro de região usa o mercado da empresa (por exemplo Argentina, Chile, Alemanha).

## Características futuras de RPG

`textos_v1.json` lista 12 características propostas: remuneração, aprendizado, pressão, estresse, prestígio, networking, qualidade de vida, estabilidade, plano de carreira, burocracia, complexidade técnica e dívida técnica. Elas não aparecem com valores na tela e não têm efeito. Para virar regra precisam de outro ADR com balanceamento, sem duplicar consequências que já existem no expediente, na daily e na saúde.

## Consequências

- O Linkadão passa a ter lista, busca, seis filtros, detalhe, histórico, estados vazios e popups.
- O celular ganhou animação de abrir e guardar, que respeita reduzir movimento.
- Esc dentro do app volta uma tela antes de sair dele.
- Testes novos: `tests/test_linkadao.gd`, `tests/verificar_linkadao.gd`, `tests/capturar_linkadao_gifs.gd` e `tools/validar_linkadao.py`. `verificar_celular.gd` e `verificar_regressoes.gd` foram ajustados ao novo layout.

## Limitações

- Logos gerados por código (32 px, iniciais e glifo do setor). São identidade provisória até a revisão de arte.
- Os nomes são paródia de marcas reais. O pacote avisa que precisam de revisão antes de uso comercial; o mapa de inspiração fica só em `referencia/linkadao/`, fora da importação do Godot.
- Personagem segurando o celular continua sendo mãos e mangas recoloridas, sem pose do Paper Doll.
- Sem aceite visual do proprietário.

## Estratégia de evolução

1. Aceite visual das capturas e GIFs reais.
2. Revisão de nomes e textos pelo proprietário.
3. Arte de logos feita à mão para as empresas mais frequentes.
4. Expansão de regiões, quando houver ADR de região.
5. Características de RPG, em ADR próprio.

## Estratégia de rollback

Reverter `scenes/celular/app_vagas.gd`, `scenes/celular/celular.gd`, `scenes/celular/app_celular.gd` e o trecho de `core/gerador_vagas.gd` que sorteia a empresa do catálogo. As pastas novas (`core/linkadao.gd`, `core/catalogo_linkadao.gd`, `ui/linkadao/`, `data/linkadao/`, `assets/art/linkadao/`) podem ficar ou sair. O campo `empresa_id` nas vagas salvas é ignorado pelo código antigo. Nenhum save precisa de conversão.

## Status

PROPOSTO. Linkadão V1 candidato a aceite visual.
