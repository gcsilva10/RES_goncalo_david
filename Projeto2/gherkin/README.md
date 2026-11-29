# Testes de aceitação da Elpes Clinic

A suite corre os 12 cenários do anexo da Entrega 2. Precisa de Python 3.13, de `uv` e de uma cópia do repositório ElpesClinic com o backend na revisão `7a0eb28`.

A partir da pasta `Projeto2`, indicar o caminho local do repositório e criar um ambiente para os testes.

```sh
export ELPESCLINIC_REPO="/caminho/para/ElpesClinic"
uv venv --python 3.13 .venv-bdd
source .venv-bdd/bin/activate
uv pip install -r "$ELPESCLINIC_REPO/backend/pyproject.toml" "behave==1.3.3"
python -m behave gherkin
```

Na revisão indicada passaram **3 funcionalidades, 12 cenários e 93 passos**.

| Caso de uso | Comportamento executado |
| --- | --- |
| UC-01 · Pendências | Leitura na API Django do CRM. Uma vista de referência aplica o filtro «A aguardar resposta da clínica» e representa os estados de lista vazia, erro e repetição. A indisponibilidade é simulada com uma resposta HTTP 503. |
| UC-02 · Marcação | API e lógica de marcação do CRM. O `FakeCalendar` do repositório permite criar um evento, ocupar o horário e interromper a resposta após a criação. A suite verifica os registos persistidos e o vínculo ao evento. |
| UC-03 · Presença | API e lógica de presença do CRM, verificando a marcação, a etapa do cartão e o histórico. O relógio é controlado para reproduzir consultas terminadas e em curso. |

O ambiente usa dados fictícios, SQLite em memória e os fornecedores simulados do projeto. O adaptador de testes desativa a operação de bloqueio concorrente e as proteções de histórico específicas de PostgreSQL. Os cenários cobrem a lógica funcional em execução sequencial, sem validar a interface gráfica, a concorrência em PostgreSQL ou os serviços externos reais.

O comando seguinte corre apenas o cenário que verifica o resultado da consulta de seguimento.

```sh
python -m behave gherkin --tags=@UC03_A2
```

Numa cópia temporária do backend, foi retirada a condição que protege a etapa do cartão em consultas de seguimento. O cenário `UC03_A2` falhou ao verificar o estado «Realizada». O backend original passou na execução integral.
