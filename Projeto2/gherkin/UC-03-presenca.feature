# language: pt
@US08 @UC03
Funcionalidade: Registar a presença numa consulta

  Contexto:
    Dado que uma funcionária administrativa tem sessão iniciada
    E que a consulta selecionada de Ana está em "Confirmado"

  @UC03_P
  Cenário: Registar comparência na primeira consulta
    Dado que é a primeira consulta e está terminada e sincronizada
    E que o cartão está em "1.ª consulta marcada"
    Quando regista "Compareceu"
    Então a consulta fica em "Compareceu" e o cartão em "Realizada"
    E o histórico liga a mudança de etapa à consulta e à funcionária

  @UC03_A1
  Cenário: Registar falta na primeira consulta
    Dado que é a primeira consulta e está terminada e sincronizada
    E que o cartão está em "1.ª consulta marcada"
    Quando regista "Não compareceu"
    Então a consulta fica em "Não compareceu" e o cartão em "Faltou"

  @UC03_A2
  Cenário: Preservar a etapa numa consulta de seguimento
    Dado que é uma consulta de seguimento terminada e sincronizada
    E que o cartão está em "Realizada"
    Quando regista "Não compareceu"
    Então a consulta fica em "Não compareceu" e o cartão em "Realizada"
    E o histórico de etapas permanece igual

  @UC03_E1
  Cenário: Impedir o registo antes do fim da consulta
    Dado que a primeira consulta está sincronizada e ainda decorre
    E que o cartão está em "1.ª consulta marcada"
    Quando tenta registar "Compareceu"
    Então o CRM indica que o registo só é permitido após o fim da consulta
    E a consulta mantém-se em "Confirmado" e o cartão na mesma etapa

  @UC03_E2
  Cenário: Recusar o registo sobre uma versão desatualizada
    Dado que a primeira consulta terminou e está sincronizada
    E que o cartão está em "1.ª consulta marcada"
    E que a funcionária abriu a versão 1 e a versão atual é 2
    Quando tenta registar "Compareceu" a partir da versão 1
    Então o CRM pede que consulte a versão atual
    E a consulta continua em "Confirmado", na versão 2
    E o cartão permanece na mesma etapa

  @UC03_E3
  Cenário: Impedir o registo com uma alteração por sincronizar
    Dado que a primeira consulta terminou e há uma remarcação por sincronizar
    E que o cartão está em "1.ª consulta marcada"
    Quando tenta registar "Compareceu"
    Então o CRM indica que é preciso regularizar a situação no calendário
    E a consulta mantém-se em "Confirmado" e o cartão na mesma etapa
