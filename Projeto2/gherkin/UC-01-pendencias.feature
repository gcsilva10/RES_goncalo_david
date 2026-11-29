# language: pt
@US03 @UC01
Funcionalidade: Consultar conversas a aguardar resposta da clínica

  Contexto:
    Dado que uma funcionária administrativa tem sessão iniciada

  @UC01_P
  Cenário: Mostrar as conversas abertas que exigem uma resposta
    Dado que existem as seguintes conversas:
      | id  | contacto | canal     | situação  | quem deve responder | não lidas |
      | C01 | Ana      | WhatsApp  | Aberta    | Clínica            | 0         |
      | C02 | Bruno    | WhatsApp  | Aberta    | Contacto           | 1         |
      | C03 | Clara    | Instagram | Aberta    | Ninguém            | 0         |
      | C04 | Ana      | Instagram | Aberta    | Clínica            | 2         |
      | C05 | Dora     | WhatsApp  | Arquivada | Clínica            | 1         |
    Quando consulta as conversas a aguardar resposta da clínica
    Então a lista contém exatamente as conversas "C01" e "C04"
    E apresenta o nome do contacto e o canal de cada conversa

  @UC01_A1
  Cenário: Mostrar a lista vazia de trabalho
    Dado que a única conversa aberta aguarda resposta do contacto
    Quando consulta as conversas a aguardar resposta da clínica
    Então a lista contém zero conversas
    E é indicada a ausência de conversas a aguardar resposta da clínica

  @UC01_E1
  Cenário: Distinguir falha de carregamento de uma lista vazia
    Dado que a caixa de entrada está indisponível
    Quando consulta as conversas a aguardar resposta da clínica
    Então o CRM indica que não conseguiu carregar a lista
    E permite voltar a tentar
