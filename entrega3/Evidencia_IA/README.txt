Experiência de reprodução, não versão original da falha. O ficheiro Reconstrucao_Falha difere do Histórico apenas pela remoção da pós-condição do construtor. Executar na pasta raiz:
 dafny verify .\Evidencia_IA\Reconstrucao_Falha.dfy 2>&1 | Tee-Object -FilePath .\Evidencia_IA\Falha_Reproduzida.txt
 dafny verify .\Evidencia_IA\Historico_Corrigido.dfy 2>&1 | Tee-Object -FilePath .\Evidencia_IA\Correcao_Reproduzida.txt
Guardar resultados reais; não substituir o log do código final. Não executar a reconstrução como parte da entrega principal.

Reprodução executada em 09/12/2026 pelo aluno com Dafny 4.11.0. Logs reais anexados: falha 8 verified, 1 error (inclui erro de parsing do modelo); correção 9 verified, 0 errors.
