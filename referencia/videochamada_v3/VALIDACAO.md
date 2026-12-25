# Validação do pacote independente
- Godot 4.8.stable: a importação dos sete PNGs e carregamento do projeto de prova ocorreram sem erros de script.
- Execução headless do demo: sem erros registrados.
- `tests/verificar_videochamada_v3.gd`: 49 verificações e 0 falhas, incluindo geometria no canvas lógico, legendas sem quebra, nomes longos, 2/3 slots, altura mínima, scroll da fala e das alternativas longas, foco, sinal com ID, bloqueio de resposta dupla, simulação de controles e solicitação de encerramento.
- A prova emite sinais de botões para validar contrato; não simula clique/toque real nem substitui testes de integração.
- O repositório atual completo, catálogo de Paper Doll e fonte VT323 vigente não estão no pacote. Não há teste integrado nem captura de janela real. O demo é uma prova de UI sem retratos, com placeholders explícitos de slots. O mockup aprovado é uma referência de design, não resultado da execução do código.
- Não houve commit/push, alteração no save nem integração no repositório real.
- Próximo passo: integração pelo Claude Code, executar os testes e as capturas listadas no prompt, revisão do usuário.
