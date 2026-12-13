ELPES CLINIC — ENTREGA 3 — PROVA FORMAL (12/12/2026)

Esta pasta integra o repositório Git RES_goncalo_david. O relatório indica
o respetivo endereço: https://github.com/gcsilva10/RES_goncalo_david
O ZIP contém a pasta entrega3 com os ficheiros finais e o histórico .git.
A versão original do BDD está no repositório, em Projeto2/gherkin/.

Ficheiros principais
- Entrega3_Especificacao_Formal.pdf: relatório final, 5 páginas físicas
  (capa sem número e quatro páginas numeradas).
- Entrega3_Especificacao_Formal.html: fonte editável do relatório.
- UC02_Marcacao.dfy: especificação, implementação e cenários verificados
  para F01 Consultar disponibilidade, F02 Confirmar e F03 Recuperar.
- UC02_Entrega3.feature: BDD refinado, preservando os três cenários originais.
- Verificacao_Dafny_Atual.txt: comando e resultado executados nesta pasta.

Evidência complementar
- Prompt_Dafny_Tutorial.txt: adaptação do prompt do tutorial para reprodução;
  não é apresentado como transcrição histórica.
- Evidencia_IA/: logs reais de uma reconstrução controlada da falha de
  contrato e da correção. Os ficheiros de teste usados nessa experiência
  não integram a entrega; o único código Dafny entregue é UC02_Marcacao.dfy.

Reprodução a partir desta pasta
  dafny --version
  dafny verify UC02_Marcacao.dfy
  shasum -a 256 UC02_Marcacao.dfy

Resultado em 12/12/2026 com Dafny 4.11.0: 30 verified, 0 errors.
SHA-256 UC02_Marcacao.dfy:
  a6ce9ad41735f2551547ed52a59bb4b59045e4a7fb46782efabd516a60c1bb06

O relatório segue o enunciado «Formal Proof — third deliverable v1.0»:
pedido, escolha e risco, dois aspetos críticos, especificação, implementação,
rastreabilidade inversa, reflexão sobre IA e conclusão. O modelo Dafny é uma
abstração centralizada; a verificação não prova o backend ou a API Google.

