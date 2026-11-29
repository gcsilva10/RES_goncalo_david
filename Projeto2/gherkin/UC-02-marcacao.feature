# language: pt
@US06 @UC02
Funcionalidade: Marcar a primeira consulta

  Contexto:
    Dado que uma funcionária administrativa tem sessão iniciada
    E que Ana tem cartão em "Acompanhamento" e nenhuma consulta anterior
    E que o calendário Google da clínica está ligado
    E que o pedido M01 é para 01/12/2026 das 10:00 às 10:30 em Europe/Lisbon
    E que o serviço escolhido no pedido M01 é "Avaliação"

  @UC02_P
  Cenário: Confirmar a primeira consulta num intervalo livre
    Dado que o intervalo de M01 está livre
    Quando confirma o pedido M01 para Ana
    Então existe uma consulta em "Confirmado" na ficha de Ana nesse intervalo
    E a consulta está ligada a um único evento Google no mesmo intervalo
    E o cartão de Ana está em "1.ª consulta marcada"
    E o histórico identifica a marcação e a funcionária que a realizou

  @UC02_E1
  Cenário: Recusar um intervalo que entretanto ficou ocupado
    Dado que o intervalo de M01 ficou ocupado antes da confirmação
    Quando confirma o pedido M01 para Ana
    Então o CRM indica que o horário está ocupado
    E não existe consulta confirmada nem evento referentes ao pedido M01
    E o cartão de Ana permanece em "Acompanhamento"

  @UC02_E2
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
