Registos de uma reconstrução controlada, executada em 09/12/2026 com Dafny 4.11.0.
Não são o log original da primeira falha.

- Falha_Reproduzida.txt: 8 verified, 1 error; a asserção de recuperação
  não era demonstrável sem a pós-condição de contadores e etapa inicial
  no construtor. O verificador também apresentou um erro de parsing do modelo.
- Correcao_Reproduzida.txt: 9 verified, 0 errors após acrescentar essa
  pós-condição ao contrato.

As duas versões de teste usadas na reconstrução foram omitidas deste pacote
para deixar apenas UC02_Marcacao.dfy como código Dafny de entrega. Estes logs
são evidência histórica da experiência, não uma verificação do código final.
A verificação do código final está em ../Verificacao_Dafny_Atual.txt.
As versões de teste podem ser consultadas no histórico Git do repositório,
no commit 05e85573d63e312056f7dd9426d3af344450ad80.
