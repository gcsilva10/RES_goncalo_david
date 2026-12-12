# language: pt
@US06 @UC02 @Entrega3
Funcionalidade: Marcar a primeira consulta
  # F01: consultar disponibilidade; F02: confirmar; F03: recuperar.
  # Os cenários UC02_P/E1/E2 e o Contexto preservam os passos da Entrega 2.
  # Os restantes cenários são derivados da extensão 4a e da garantia mínima.

  Contexto:
    Dado que uma funcionária administrativa tem sessão iniciada
    E que Ana tem cartão em "Acompanhamento" e nenhuma consulta anterior
    E que o calendário Google da clínica está ligado
    E que o pedido M01 é para 01/12/2026 das 10:00 às 10:30 em Europe/Lisbon
    E que o serviço escolhido no pedido M01 é "Avaliação"

  @F02 @UC02_P
  Cenário: Confirmar a primeira consulta num intervalo livre
    Dado que o intervalo de M01 está livre
    Quando confirma o pedido M01 para Ana
    Então existe uma consulta em "Confirmado" na ficha de Ana nesse intervalo
    E a consulta está ligada a um único evento Google no mesmo intervalo
    E o cartão de Ana está em "1.ª consulta marcada"
    E o histórico identifica a marcação e a funcionária que a realizou

  @F02 @UC02_E1
  Cenário: Recusar um intervalo que entretanto ficou ocupado
    Dado que o intervalo de M01 ficou ocupado antes da confirmação
    Quando confirma o pedido M01 para Ana
    Então o CRM indica que o horário está ocupado
    E não existe consulta confirmada nem evento referentes ao pedido M01
    E o cartão de Ana permanece em "Acompanhamento"

  @F02 @F03 @UC02_E2
  Cenário: Recuperar uma marcação cujo evento foi criado sem resposta
    Dado que o intervalo de M01 está livre
    E que o Google cria o evento mas a resposta de criação é interrompida
    Quando confirma o pedido M01 para Ana
    Então o CRM informa que a sincronização não foi confirmada
    E o cartão de Ana permanece em "Acompanhamento"
    Quando repete a confirmação do mesmo pedido M01
    Então existe uma única consulta confirmada para M01
    E está ligada ao evento Google já criado para M01
    E o cartão de Ana está em "1.ª consulta marcada"

  @F01 @Derivado
  Cenário: Consultar disponibilidade sem alterar dados
    Dado que o pedido M01 é elegível e não tem evento próprio
    Quando consulta a disponibilidade de M01 num intervalo livre
    Então o resultado é disponível e o estado mantém-se
    Quando consulta a disponibilidade de M01 num intervalo ocupado por terceiros
    Então o resultado é indisponível e o estado mantém-se

  @F03 @Extensao4a @Derivado
  Cenário: Recuperar quando o evento não existe
    Dado que a primeira tentativa de M01 falhou antes de criar o evento
    Quando recupera M01 num intervalo livre
    Então existe uma única consulta confirmada e um evento correspondente
    E o cartão e histórico de M01 são atualizados e a falha deixa de estar pendente

  @F03 @Extensao4a @Derivado
  Cenário: Recusar recuperação sem evento num intervalo ocupado
    Dado que a primeira tentativa de M01 falhou antes de criar o evento
    Quando recupera M01 num intervalo entretanto ocupado
    Então o resultado é ocupado e o estado anterior é preservado

  @F03 @GarantiaMinima @Derivado
  Cenário: Repetir uma confirmação
    Dado que M01 já foi confirmado
    Quando repete a confirmação e a recuperação de M01
    Então as coleções mantêm-se exatamente iguais

  @F01 @F02 @Interacao @Derivado
  Esquema do Cenário: Impedir sobreposição entre pedidos distintos
    Dado que M01 e M02 são pedidos elegíveis para intervalos sobrepostos na mesma agenda
    E que ambos estão inicialmente livres
    Quando consulta a disponibilidade de <segundo>
    E confirma <primeiro>
    E volta a consultar a disponibilidade de <segundo>
    E tenta confirmar <segundo>
    Então apenas <primeiro> fica confirmado
    E o cartão de <segundo> mantém-se na etapa inicial
    E a tentativa de confirmar <segundo> não altera as coleções

    Exemplos:
      | primeiro | segundo |
      | M01      | M02     |
      | M02      | M01     |
