// Elpes Clinic — Entrega 3 — revisão de 08/12/2026.
// Current submission model. Verification result and file hash are recorded in README.txt.
// One centralized state; no distributed proof. All time values are abstract absolute minutes.
// Original BDD and refined BDD are reproduced in the header below.
/*
ORIGINAL BDD (Entrega 2, p. 14):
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
REFINED BDD (Entrega 3; preserves original steps and adds derived scenarios):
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

STEP-TO-ELEMENT TABLE (all Given/When/Then/And steps):

Contexto:
BDD step | Dafny element
Dado que uma funcionária administrativa tem sessão iniciada | Hipótese: autenticação e autorização, fora do estado modelado.
E que Ana tem cartão em "Acompanhamento" e nenhuma consulta anterior | Fixture()[1], Initial; ausência de appointment e stage Following.
E que o calendário Google da clínica está ligado | Hipótese: calendário ligado.
E que o pedido M01 é para 01/12/2026 das 10:00 às 10:30 em Europe/Lisbon | Fixture()[1].start/end; minutos absolutos, data/fuso abstratos.
E que o serviço escolhido no pedido M01 é "Avaliação" | Fixture()[1].service = 1 (Avaliação).

Cenário: Confirmar a primeira consulta num intervalo livre
BDD step | Dafny element
Dado que o intervalo de M01 está livre | Available(state,1,requests[1],false).
Quando confirma o pedido M01 para Ana | Confirm(1,false,Delivered); ScenarioSuccess.
Então existe uma consulta em "Confirmado" na ficha de Ana nesse intervalo | appointments[1] = ExpectedAppointment(1,r); ScenarioSuccess.
E a consulta está ligada a um único evento Google no mesmo intervalo | events[1] = ExpectedEvent(1,r); Coherent; chave única do mapa.
E o cartão de Ana está em "1.ª consulta marcada" | cards[1] = FirstBooked; Coherent; Complete.
E o histórico identifica a marcação e a funcionária que a realizou | history[1] = ExpectedHistory(r); autoria e transição; ScenarioSuccess.

Cenário: Recusar um intervalo que entretanto ficou ocupado
BDD step | Dafny element
Dado que o intervalo de M01 ficou ocupado antes da confirmação | blocked=true; !Available; ScenarioOccupied.
Quando confirma o pedido M01 para Ana | Confirm(1,true,Delivered).
Então o CRM indica que o horário está ocupado | Result.Occupied; pós-condição de recusa.
E não existe consulta confirmada nem evento referentes ao pedido M01 | state == old(state); Initial; ScenarioOccupied.
E o cartão de Ana permanece em "Acompanhamento" | state == old(state); cards[1] = Following.

Cenário: Recuperar uma marcação cujo evento foi criado sem resposta
BDD step | Dafny element
Dado que o intervalo de M01 está livre | Available(...,false); ScenarioRecovery.
E que o Google cria o evento mas a resposta de criação é interrompida | Response.LostAfter; Fail cria evento e marca pending.
Quando confirma o pedido M01 para Ana | Confirm(1,false,LostAfter).
Então o CRM informa que a sincronização não foi confirmada | Result.Unconfirmed; pending contém 1.
E o cartão de Ana permanece em "Acompanhamento" | cards[1] = Following; preservação de cards.
Quando repete a confirmação do mesmo pedido M01 | Recover(1,false,Delivered).
Então existe uma única consulta confirmada para M01 | appointments[1]; cardinalidade 1 no cenário; mapa único.
E está ligada ao evento Google já criado para M01 | events[1] igual ao evento guardado; eventId correspondente.
E o cartão de Ana está em "1.ª consulta marcada" | cards[1] = FirstBooked; ScenarioRecovery.

Cenário: Consultar disponibilidade sem alterar dados
BDD step | Dafny element
Dado que o pedido M01 é elegível e não tem evento próprio | Initial; Coherent; ScenarioAvailability.
Quando consulta a disponibilidade de M01 num intervalo livre | CheckAvailability(1,false).
Então o resultado é disponível e o estado mantém-se | free e state == before; pós-condição.
Quando consulta a disponibilidade de M01 num intervalo ocupado por terceiros | CheckAvailability(1,true).
Então o resultado é indisponível e o estado mantém-se | !busy e state == before; pós-condição.

Cenário: Recuperar quando o evento não existe
BDD step | Dafny element
Dado que a primeira tentativa de M01 falhou antes de criar o evento | Confirm(1,false,LostBefore); pending sem evento; ScenarioMissingEvent.
Quando recupera M01 num intervalo livre | Recover(1,false,Delivered).
Então existe uma única consulta confirmada e um evento correspondente | events[1] e appointments[1]; Complete; Coherent.
E o cartão e histórico de M01 são atualizados e a falha deixa de estar pendente | cards[1] = FirstBooked; history[1]; 1 !in pending.

Cenário: Recusar recuperação sem evento num intervalo ocupado
BDD step | Dafny element
Dado que a primeira tentativa de M01 falhou antes de criar o evento | Confirm(1,false,LostBefore); ScenarioMissingOccupied.
Quando recupera M01 num intervalo entretanto ocupado | Recover(1,true,Delivered).
Então o resultado é ocupado e o estado anterior é preservado | Occupied; state == before; pending preservado.

Cenário: Repetir uma confirmação
BDD step | Dafny element
Dado que M01 já foi confirmado | Confirm(1,false,Delivered); ScenarioRepeat.
Quando repete a confirmação e a recuperação de M01 | Confirm(1,false,Delivered) e Recover(1,false,Delivered).
Então as coleções mantêm-se exatamente iguais | state == before; contrato de idempotência.

Esquema do Cenário: Impedir sobreposição entre pedidos distintos
BDD step | Dafny element
Dado que M01 e M02 são pedidos elegíveis para intervalos sobrepostos na mesma agenda | Fixture(): pedidos 1 e 2; Overlap; ScenarioInteraction.
E que ambos estão inicialmente livres | Initial(Fixture()); ausência de eventos.
Quando consulta a disponibilidade de <segundo> | CheckAvailability(second,false); free.
E confirma <primeiro> | Confirm(first,false,Delivered).
E volta a consultar a disponibilidade de <segundo> | CheckAvailability(second,false); !busy.
E tenta confirmar <segundo> | Confirm(second,false,Delivered).
Então apenas <primeiro> fica confirmado | first in appointments; second !in appointments.
E o cartão de <segundo> mantém-se na etapa inicial | cards[second] = requests[second].initialStage.
E a tentativa de confirmar <segundo> não altera as coleções | Occupied; state == before.
*/

// Stages allowed by UC-02; no clinical or attendance state is modeled.
datatype Stage = NewContact | PendingContact | Following | FirstBooked
// Observable result of the operation, not a notification to the patient.
datatype Result = Confirmed | Occupied | Unconfirmed
// Abstraction of Google response; LostBefore derives from extension 4a.
datatype Response = Delivered | LostBefore | LostAfter
// The request ID is its map key; contact IDs must be unique in this first-booking slice.
datatype Request = Request(contact: nat, service: nat, actor: nat, start: nat, end: nat, initialStage: Stage)
// An event has a stable key equal to the request ID; store independent interval fields.
datatype Event = Event(eventId: nat, start: nat, end: nat)
// A confirmed consultation refers to both the contact and the event.
datatype Appointment = Appointment(contact: nat, service: nat, eventId: nat, start: nat, end: nat)
// Abstract booking-history record per request, including the responsible employee.
// It does not represent the backend's separate AppointmentHistory and StageHistory rows.
datatype History = History(actor: nat, previousStage: Stage, nextStage: Stage)
// Separate collections in one centralized model. Maps enforce at most one row per key.
// appointments contains only confirmed bookings; pending abstracts a failed or uncertain
// attempt, whereas the backend stores an Appointment row before calling Google Calendar.
datatype State = State(events: map<nat, Event>, appointments: map<nat, Appointment>,
                       cards: map<nat, Stage>, history: map<nat, History>, pending: set<nat>)

// A valid first-booking request has a nonempty interval and an eligible initial stage.
predicate Eligible(r: Request) { r.start < r.end && r.initialStage != FirstBooked }
// Half-open intervals: adjacent consultations do not overlap.
predicate Overlap(a: nat, b: nat, c: nat, d: nat) { a < d && c < b }
// Check the external occupancy observation and all other known events in the agenda.
predicate Available(s: State, k: nat, r: Request, blocked: bool) {
  !blocked && (forall j | j in s.events :: (j == k ||
    !Overlap(r.start, r.end, s.events[j].start, s.events[j].end)))
}
// Canonical expected rows: shared business rules used by spec and implementation.
function ExpectedEvent(k: nat, r: Request): Event { Event(k, r.start, r.end) }
function ExpectedAppointment(k: nat, r: Request): Appointment {
  Appointment(r.contact, r.service, k, r.start, r.end)
}
function ExpectedHistory(r: Request): History { History(r.actor, r.initialStage, FirstBooked) }

// Per-request consistency: explicit relational properties across separate collections.
ghost predicate Coherent(s: State, k: nat, r: Request) {
  k in s.cards && // every request has a card
  (k in s.events ==> s.events[k] == ExpectedEvent(k,r)) && // correct independent interval
  (k in s.appointments ==>
    k in s.events && s.appointments[k] == ExpectedAppointment(k,r) &&
    s.cards[k] == FirstBooked && k in s.history &&
    s.history[k] == ExpectedHistory(r) && k !in s.pending) && // complete confirmed state
  (k !in s.appointments ==>
    s.cards[k] == r.initialStage && k !in s.history &&
    (k in s.events ==> k in s.pending)) // incomplete event may exist only during recovery
}
// Initialization keeps one card per request/contact and no consultation or event.
function Initial(rs: map<nat, Request>): State {
  State(map[], map[], map k | k in rs :: k := rs[k].initialStage, map[], {})
}
// "E o cartão de Ana está em "1.ª consulta marcada"".
// The only successful write: insert consultation and event, update existing card,
// insert history and remove pending marker in the SAME central state transition.
function Complete(s: State, k: nat, r: Request): State {
  State(s.events[k := ExpectedEvent(k,r)], s.appointments[k := ExpectedAppointment(k,r)],
        s.cards[k := FirstBooked], s.history[k := ExpectedHistory(r)], s.pending - {k})
}
// Record an ambiguous response, with or without a created event; preserve card/history.
function Fail(s: State, k: nat, r: Request, response: Response): State {
  State(if response == LostAfter then s.events[k := ExpectedEvent(k,r)] else s.events,
        s.appointments, s.cards, s.history, s.pending + {k})
}
// Result and state of a single attempt. Existing event is looked up BEFORE any new creation.
// Repeating an already confirmed request is an exact no-op.
function Step(s: State, k: nat, r: Request, blocked: bool, response: Response): (Result, State) {
  if k in s.appointments then (Confirmed, s)
  else if k in s.events then (Confirmed, Complete(s,k,r))
  else if !Available(s,k,r,blocked) then (Occupied,s)
  else if response != Delivered then (Unconfirmed,Fail(s,k,r,response))
  else (Confirmed,Complete(s,k,r))
}

class Clinic {
  // Immutable input: one eligible request per contact, same clinic calendar.
  const requests: map<nat, Request>
  // The single mutable state containing all modeled collections.
  var state: State

  // System-wide invariant: no orphan rows, correct links, and no overlapping own events.
  ghost predicate Valid() reads this {
    state.cards.Keys == requests.Keys &&
    state.events.Keys <= requests.Keys && state.appointments.Keys <= requests.Keys &&
    state.history.Keys <= requests.Keys && state.pending <= requests.Keys &&
    (forall i,j | i in requests && j in requests && i != j :: requests[i].contact != requests[j].contact) &&
    (forall k | k in requests :: Eligible(requests[k]) && Coherent(state,k,requests[k])) &&
    (forall i,j | i in state.events && j in state.events && i != j ::
      !Overlap(state.events[i].start,state.events[i].end,state.events[j].start,state.events[j].end))
  }
  // Given: eligible contacts and their previous card stages.
  constructor(rs: map<nat, Request>)
    requires forall k | k in rs :: Eligible(rs[k])
    requires forall i,j | i in rs && j in rs && i != j :: rs[i].contact != rs[j].contact
    ensures requests == rs && state == Initial(rs) && Valid()
  {
    requests := rs;
    state := Initial(rs);
    new;
    assert state.cards.Keys == requests.Keys;
    forall k | k in requests
      ensures Eligible(requests[k]) && Coherent(state,k,requests[k])
    {
      assert state.cards[k] == requests[k].initialStage;
    }
  }

  // F01: "Quando consulta a disponibilidade de M01 num intervalo livre".
  // Read-only availability query; it does not reserve anything.
  method CheckAvailability(k: nat, blocked: bool) returns (free: bool)
    requires Valid() && k in requests
    ensures Valid() && state == old(state)
    ensures free == Available(state,k,requests[k],blocked)
  { free := Available(state,k,requests[k],blocked); }

  // F02: "Quando confirma o pedido M01 para Ana".
  // Confirmation checks availability again; the response is an observed input.
  method Confirm(k: nat, blocked: bool, response: Response) returns (result: Result)
    requires Valid() && k in requests
    modifies this
    ensures Valid() && (result,state) == Step(old(state),k,requests[k],blocked,response)
    // Independent requirements: exact collection changes, not merely equality to Step.
    ensures k in old(state.appointments) ==> result == Confirmed && state == old(state)
    ensures (k !in old(state.appointments) && k !in old(state.events) &&
      !Available(old(state),k,requests[k],blocked)) ==> result == Occupied && state == old(state)
    ensures (k !in old(state.appointments) && k !in old(state.events) &&
      Available(old(state),k,requests[k],blocked) && response != Delivered) ==>
      result == Unconfirmed && k in state.pending && k !in state.appointments &&
      state.cards == old(state.cards) && state.history == old(state.history) &&
      (k in state.events <==> response == LostAfter)
    ensures (k !in old(state.appointments) && k !in old(state.events) &&
      Available(old(state),k,requests[k],blocked) && response == Delivered) ==> result == Confirmed
    ensures result == Confirmed && k !in old(state.appointments) ==>
      state.appointments == old(state.appointments)[k := ExpectedAppointment(k,requests[k])] &&
      state.events == old(state.events)[k := ExpectedEvent(k,requests[k])] &&
      state.cards == old(state.cards)[k := FirstBooked] &&
      state.history == old(state.history)[k := ExpectedHistory(requests[k])] &&
      state.pending == old(state.pending) - {k}
    ensures result == Confirmed ==> (k in state.appointments && k in state.events &&
      state.appointments[k] == ExpectedAppointment(k,requests[k]) &&
      state.events[k] == ExpectedEvent(k,requests[k]) && state.cards[k] == FirstBooked &&
      k in state.history && state.history[k] == ExpectedHistory(requests[k]) && k !in state.pending)
    ensures k in old(state.events) ==> result == Confirmed && state.events == old(state.events)
    ensures forall j | j in requests && j != k :: state.cards[j] == old(state.cards[j])
    ensures forall j | j != k :: ((j in state.events <==> j in old(state.events)) &&
      (j in state.appointments <==> j in old(state.appointments)) &&
      (j in state.history <==> j in old(state.history)) &&
      (j in state.pending <==> j in old(state.pending)))
    ensures forall j | j != k && j in old(state.events) :: j in state.events && state.events[j] == old(state.events[j])
    ensures forall j | j != k && j in old(state.appointments) :: j in state.appointments && state.appointments[j] == old(state.appointments[j])
    ensures forall j | j != k && j in old(state.history) :: j in state.history && state.history[j] == old(state.history[j])
  { result := Attempt(k,blocked,response); }

  // F03: "Quando repete a confirmação do mesmo pedido M01".
  // Retry is permitted after a failure or after an already confirmed request.
  // Successful recovery reuses an existing event or creates the missing one if free.
  method Recover(k: nat, blocked: bool, response: Response) returns (result: Result)
    requires Valid() && k in requests
    requires k in state.pending || k in state.appointments
    modifies this
    ensures Valid() && (result,state) == Step(old(state),k,requests[k],blocked,response)
    // Independent requirements: exact collection changes, not merely equality to Step.
    ensures k in old(state.appointments) ==> result == Confirmed && state == old(state)
    ensures (k !in old(state.appointments) && k !in old(state.events) &&
      !Available(old(state),k,requests[k],blocked)) ==> result == Occupied && state == old(state)
    ensures (k !in old(state.appointments) && k !in old(state.events) &&
      Available(old(state),k,requests[k],blocked) && response != Delivered) ==>
      result == Unconfirmed && k in state.pending && k !in state.appointments &&
      state.cards == old(state.cards) && state.history == old(state.history) &&
      (k in state.events <==> response == LostAfter)
    ensures (k !in old(state.appointments) && k !in old(state.events) &&
      Available(old(state),k,requests[k],blocked) && response == Delivered) ==> result == Confirmed
    ensures result == Confirmed && k !in old(state.appointments) ==>
      state.appointments == old(state.appointments)[k := ExpectedAppointment(k,requests[k])] &&
      state.events == old(state.events)[k := ExpectedEvent(k,requests[k])] &&
      state.cards == old(state.cards)[k := FirstBooked] &&
      state.history == old(state.history)[k := ExpectedHistory(requests[k])] &&
      state.pending == old(state.pending) - {k}
    ensures result == Confirmed ==> (k in state.appointments && k in state.events &&
      state.appointments[k] == ExpectedAppointment(k,requests[k]) &&
      state.events[k] == ExpectedEvent(k,requests[k]) && state.cards[k] == FirstBooked &&
      k in state.history && state.history[k] == ExpectedHistory(requests[k]) && k !in state.pending)
    ensures k in old(state.events) ==> result == Confirmed && state.events == old(state.events)
    ensures forall j | j in requests && j != k :: state.cards[j] == old(state.cards[j])
    ensures forall j | j != k :: ((j in state.events <==> j in old(state.events)) &&
      (j in state.appointments <==> j in old(state.appointments)) &&
      (j in state.history <==> j in old(state.history)) &&
      (j in state.pending <==> j in old(state.pending)))
    ensures forall j | j != k && j in old(state.events) :: j in state.events && state.events[j] == old(state.events[j])
    ensures forall j | j != k && j in old(state.appointments) :: j in state.appointments && state.appointments[j] == old(state.appointments[j])
    ensures forall j | j != k && j in old(state.history) :: j in state.history && state.history[j] == old(state.history[j])
  { result := Attempt(k,blocked,response); }

  // Shared implementation. State equality to Step is the exact frame for ALL collections.
  // In addition to the abstract transition, prove that all other rows are unchanged.
  method Attempt(k: nat, blocked: bool, response: Response) returns (result: Result)
    requires Valid() && k in requests
    modifies this
    ensures Valid() && (result,state) == Step(old(state),k,requests[k],blocked,response)
    // Independent requirements: exact collection changes, not merely equality to Step.
    ensures k in old(state.appointments) ==> result == Confirmed && state == old(state)
    ensures (k !in old(state.appointments) && k !in old(state.events) &&
      !Available(old(state),k,requests[k],blocked)) ==> result == Occupied && state == old(state)
    ensures (k !in old(state.appointments) && k !in old(state.events) &&
      Available(old(state),k,requests[k],blocked) && response != Delivered) ==>
      result == Unconfirmed && k in state.pending && k !in state.appointments &&
      state.cards == old(state.cards) && state.history == old(state.history) &&
      (k in state.events <==> response == LostAfter)
    ensures (k !in old(state.appointments) && k !in old(state.events) &&
      Available(old(state),k,requests[k],blocked) && response == Delivered) ==> result == Confirmed
    ensures result == Confirmed && k !in old(state.appointments) ==>
      state.appointments == old(state.appointments)[k := ExpectedAppointment(k,requests[k])] &&
      state.events == old(state.events)[k := ExpectedEvent(k,requests[k])] &&
      state.cards == old(state.cards)[k := FirstBooked] &&
      state.history == old(state.history)[k := ExpectedHistory(requests[k])] &&
      state.pending == old(state.pending) - {k}
    ensures result == Confirmed ==> (k in state.appointments && k in state.events &&
      state.appointments[k] == ExpectedAppointment(k,requests[k]) &&
      state.events[k] == ExpectedEvent(k,requests[k]) && state.cards[k] == FirstBooked &&
      k in state.history && state.history[k] == ExpectedHistory(requests[k]) && k !in state.pending)
    ensures k in old(state.events) ==> result == Confirmed && state.events == old(state.events)
    ensures forall j | j in requests && j != k :: state.cards[j] == old(state.cards[j])
    ensures forall j | j != k :: ((j in state.events <==> j in old(state.events)) &&
      (j in state.appointments <==> j in old(state.appointments)) &&
      (j in state.history <==> j in old(state.history)) &&
      (j in state.pending <==> j in old(state.pending)))
    ensures forall j | j != k && j in old(state.events) :: j in state.events && state.events[j] == old(state.events[j])
    ensures forall j | j != k && j in old(state.appointments) :: j in state.appointments && state.appointments[j] == old(state.appointments[j])
    ensures forall j | j != k && j in old(state.history) :: j in state.history && state.history[j] == old(state.history[j])
  {
    var prior := state;
    var r := requests[k];
    assert Coherent(prior,k,r);
    assert forall j | j in requests :: Eligible(requests[j]) && Coherent(prior,j,requests[j]);
    assert forall i,j | i in prior.events && j in prior.events && i != j ::
      !Overlap(prior.events[i].start,prior.events[i].end,prior.events[j].start,prior.events[j].end);
    var next := Step(prior,k,r,blocked,response);
    result := next.0;
    state := next.1;
    // These are proof obligations, not assumptions. Map update only affects key k.
    assert state.cards.Keys == requests.Keys;
    assert state.events.Keys <= requests.Keys && state.appointments.Keys <= requests.Keys;
    assert state.history.Keys <= requests.Keys && state.pending <= requests.Keys;
    forall j | j in requests
      ensures Eligible(requests[j]) && Coherent(state,j,requests[j])
    {
      assert Coherent(prior,j,requests[j]);
      if j != k {
        assert state.cards[j] == prior.cards[j];
        assert (j in state.events <==> j in prior.events);
        assert (j in state.appointments <==> j in prior.appointments);
        assert (j in state.history <==> j in prior.history);
        assert (j in state.pending <==> j in prior.pending);
        if j in prior.events { assert state.events[j] == prior.events[j]; }
        if j in prior.appointments { assert state.appointments[j] == prior.appointments[j]; }
        if j in prior.history { assert state.history[j] == prior.history[j]; }
      } else {
        assert Coherent(state,k,r);
      }
    }
    // If a new event was added, Available checked every other event. Reuse preserves interval.
    forall i,j | i in state.events && j in state.events && i != j
      ensures !Overlap(state.events[i].start,state.events[i].end,state.events[j].start,state.events[j].end)
    {
      if i != k && j != k {
        assert i in prior.events && j in prior.events;
        assert state.events[i] == prior.events[i] && state.events[j] == prior.events[j];
      } else if k in prior.events {
        assert i in prior.events && j in prior.events;
        assert prior.events[k] == ExpectedEvent(k,r);
        assert state.events[i] == prior.events[i] && state.events[j] == prior.events[j];
      } else {
        assert Available(prior,k,r,blocked);
        assert state.events[k] == ExpectedEvent(k,r);
        if i == k {
          assert j in prior.events && state.events[j] == prior.events[j];
          assert !Overlap(r.start,r.end,prior.events[j].start,prior.events[j].end);
        } else {
          assert i in prior.events && state.events[i] == prior.events[i];
          assert !Overlap(r.start,r.end,prior.events[i].start,prior.events[i].end);
          assert Overlap(state.events[i].start,state.events[i].end,r.start,r.end) ==
                 Overlap(r.start,r.end,state.events[i].start,state.events[i].end);
        }
      }
    }
    assert Valid();
    // Explicit frame proof, including keys outside the set of requests.
    forall j | j != k
      ensures (j in state.events <==> j in prior.events) &&
        (j in state.appointments <==> j in prior.appointments) &&
        (j in state.history <==> j in prior.history) &&
        (j in state.pending <==> j in prior.pending)
      ensures j in prior.events ==> j in state.events && state.events[j] == prior.events[j]
      ensures j in prior.appointments ==> j in state.appointments && state.appointments[j] == prior.appointments[j]
      ensures j in prior.history ==> j in state.history && state.history[j] == prior.history[j]
    {
      if j in prior.events { assert state.events[j] == prior.events[j]; }
      if j in prior.appointments { assert state.appointments[j] == prior.appointments[j]; }
      if j in prior.history { assert state.history[j] == prior.history[j]; }
    }
  }
}

// Fixtures are examples, not restrictions on the model: two different contacts, overlapping times.
function Fixture(): map<nat, Request> {
  map[1 := Request(10,1,7,600,630,Following), 2 := Request(20,1,8,615,645,NewContact)]
}
// Concrete fixture preconditions for each scenario; these are proved, not assumed.
lemma FixtureValid()
  ensures forall k | k in Fixture() :: Eligible(Fixture()[k])
  ensures forall i,j | i in Fixture() && j in Fixture() && i != j :: Fixture()[i].contact != Fixture()[j].contact
{
  forall k | k in Fixture() ensures Eligible(Fixture()[k]) {
    assert k == 1 || k == 2;
  }
  forall i,j | i in Fixture() && j in Fixture() && i != j
    ensures Fixture()[i].contact != Fixture()[j].contact
  {
    assert (i == 1 && j == 2) || (i == 2 && j == 1);
  }
}
// F01: Given free/occupied, When check, Then read-only result and exact frame.
method ScenarioAvailability() returns (free: bool, busy: bool, finalState: State)
  ensures free && !busy && finalState == Initial(Fixture())
{
  FixtureValid();
  var c := new Clinic(Fixture());
  var before := c.state;
  free := c.CheckAvailability(1,false);
  assert free && c.state == before;
  busy := c.CheckAvailability(1,true);
  assert !busy && c.state == before;
  finalState := c.state;
}
// UC02_P: Given free, When confirm, Then independent rows and changed card/history.
method ScenarioSuccess() returns (finalState: State)
  ensures 1 in finalState.appointments && finalState.appointments[1] == Appointment(10,1,1,600,630)
  ensures 1 in finalState.events && finalState.events[1] == Event(1,600,630)
  ensures 1 in finalState.cards && finalState.cards[1] == FirstBooked
  ensures 1 in finalState.history && finalState.history[1] == History(7,Following,FirstBooked)
  ensures 2 in finalState.cards && finalState.cards[2] == NewContact && 2 !in finalState.appointments
{
  FixtureValid();
  var c := new Clinic(Fixture());
  var r := c.Confirm(1,false,Delivered);
  assert r == Confirmed;
  assert 1 in c.state.appointments && c.state.appointments[1] == Appointment(10,1,1,600,630);
  assert 1 in c.state.events && c.state.events[1] == Event(1,600,630);
  assert 1 in c.state.cards && 1 in c.state.history && c.state.cards[1] == FirstBooked && c.state.history[1] == History(7,Following,FirstBooked);
  assert c.state.cards[2] == NewContact && 2 !in c.state.appointments;
  finalState := c.state;
}
// UC02_E1: Given occupied, When confirm, Then no write at all.
method ScenarioOccupied() returns (result: Result, finalState: State)
  ensures result == Occupied && finalState == Initial(Fixture())
{
  FixtureValid();
  var c := new Clinic(Fixture());
  var before := c.state;
  result := c.Confirm(1,true,Delivered);
  assert result == Occupied && c.state == before;
  finalState := c.state;
}
// UC02_E2: Given lost response after creation, When retry, Then reuse exact event.
method ScenarioRecovery() returns (finalState: State)
  ensures 1 in finalState.appointments && 1 in finalState.events && 1 in finalState.cards
  ensures finalState.appointments[1].eventId == finalState.events[1].eventId && finalState.cards[1] == FirstBooked
  ensures |finalState.events| == 1 && |finalState.appointments| == 1 && |finalState.history| == 1
{
  FixtureValid();
  var c := new Clinic(Fixture());
  var r := c.Confirm(1,false,LostAfter);
  assert r == Unconfirmed && 1 in c.state.events && 1 !in c.state.appointments;
  assert c.state.cards[1] == Following && 1 in c.state.pending;
  var event := c.state.events[1];
  var r2 := c.Recover(1,false,Delivered);
  assert r2 == Confirmed && c.state.events[1] == event;
  assert c.state.appointments[1].eventId == event.eventId && c.state.cards[1] == FirstBooked;
  assert |c.state.events| == 1 && |c.state.appointments| == 1 && |c.state.history| == 1;
  finalState := c.state;
}
// Extension 4a: missing event, another availability check succeeds.
method ScenarioMissingEvent() returns (finalState: State)
  ensures 1 in finalState.events && 1 in finalState.appointments && 1 in finalState.cards && 1 in finalState.history
  ensures finalState.cards[1] == FirstBooked && 1 !in finalState.pending
{
  FixtureValid();
  var c := new Clinic(Fixture());
  var r := c.Confirm(1,false,LostBefore);
  assert r == Unconfirmed && 1 in c.state.pending && 1 !in c.state.events;
  var r2 := c.Recover(1,false,Delivered);
  assert r2 == Confirmed && 1 in c.state.events && 1 in c.state.appointments;
  assert c.state.cards[1] == FirstBooked && 1 in c.state.history && 1 !in c.state.pending;
  finalState := c.state;
}
// Negative counterpart: missing event and now occupied; leave pending and card intact.
method ScenarioMissingOccupied() returns (result: Result, before: State, finalState: State)
  ensures result == Occupied && finalState == before
  ensures 1 in finalState.pending && 1 !in finalState.appointments && 1 !in finalState.events
{
  FixtureValid();
  var c := new Clinic(Fixture());
  var r := c.Confirm(1,false,LostBefore);
  assert r == Unconfirmed && 1 in c.state.pending && 1 !in c.state.events && 1 !in c.state.appointments;
  before := c.state;
  result := c.Recover(1,true,Delivered);
  assert result == Occupied && c.state == before;
  finalState := c.state;
}
// Minimum guarantee: both entry points are idempotent on a confirmed request.
method ScenarioRepeat() returns (before: State, finalState: State)
  ensures before == finalState && 1 in finalState.appointments
{
  FixtureValid();
  var c := new Clinic(Fixture());
  var r := c.Confirm(1,false,Delivered);
  assert r == Confirmed && 1 in c.state.appointments;
  before := c.state;
  var r2 := c.Confirm(1,false,Delivered);
  var r3 := c.Recover(1,false,Delivered);
  assert r2 == Confirmed && r3 == Confirmed && c.state == before;
  finalState := c.state;
}
// Interaction: availability is not a reservation. Both orders must preserve the other card.
method ScenarioInteraction(first: nat, second: nat) returns (finalState: State)
  requires (first == 1 && second == 2) || (first == 2 && second == 1)
  ensures first in finalState.appointments && second !in finalState.appointments
  ensures second in finalState.cards && second in Fixture() && finalState.cards[second] == Fixture()[second].initialStage
{
  FixtureValid();
  var c := new Clinic(Fixture());
  var free := c.CheckAvailability(second,false);
  assert free;
  var r := c.Confirm(first,false,Delivered);
  assert r == Confirmed && first in c.state.events;
  assert Overlap(c.requests[first].start,c.requests[first].end,c.requests[second].start,c.requests[second].end);
  var busy := c.CheckAvailability(second,false);
  assert !busy;
  var before := c.state;
  var r2 := c.Confirm(second,false,Delivered);
  assert r2 == Occupied && c.state == before;
  assert first in c.state.appointments;
  assert second !in c.state.appointments && c.state.cards[second] == c.requests[second].initialStage;
  finalState := c.state;
}
// Executable scenarios (compilation optional per tutorial).
method Main()
{
  var free, busy, availabilityState := ScenarioAvailability();
  var successState := ScenarioSuccess();
  var occupiedResult, occupiedState := ScenarioOccupied();
  var recoveryState := ScenarioRecovery();
  var missingState := ScenarioMissingEvent();
  var missingResult, missingBefore, missingAfter := ScenarioMissingOccupied();
  var repeatBefore, repeatAfter := ScenarioRepeat();
  var firstOrder := ScenarioInteraction(1,2);
  var secondOrder := ScenarioInteraction(2,1);
}
// Assumptions: authenticated/authorized employee, connected calendar, eligible requests,
// one first-booking request per contact, stable request/event correlation and atomic central transition.
// Ambiguities: exact API idempotency key and retry policy; external availability is an observation.
// Omissions: real API, network, concurrency/distributed atomicity, rescheduling, attendance,
// notifications (US-07), time zone conversion, and the rest of the CRM.
