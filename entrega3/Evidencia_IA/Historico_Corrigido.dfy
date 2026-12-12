// Elpes Clinic — Entrega 3. Modelo formal do UC-02 / US-06.
// Estado centralizado de um pedido M01. Tempos em minutos após a meia-noite
// de 01/12/2026, Europe/Lisbon. O evento externo é modelado pelo seu estado
// observável; esta prova não cobre a API real nem concorrência distribuída.

datatype Result = Confirmed | Occupied | Unconfirmed

class Booking {
  var contact: nat
  var service: nat
  var actor: nat
  var startsAt: nat
  var endsAt: nat
  var occupiedByOther: bool
  var eventCount: nat
  var eventId: nat
  var appointmentCount: nat
  var linkedEvent: nat
  var stage: nat // 0 = Acompanhamento; 1 = Primeira consulta marcada
  var historyCount: nat
  var historyActor: nat
  var syncFailed: bool

  // Integridade conjunta do pedido, evento, ficha, cartão e histórico.
  ghost predicate Valid()
    reads this
  {
    contact == 1 && service == 1 && actor == 1 &&
    startsAt == 600 && endsAt == 630 &&
    eventCount <= 1 && appointmentCount <= 1 && historyCount <= 1 && stage <= 1 &&
    (eventCount == 0 ==> eventId == 0) &&
    (eventCount == 1 ==> eventId == 1) &&
    (occupiedByOther ==> eventCount == 0) &&
    (appointmentCount == 0 ==>
      linkedEvent == 0 && stage == 0 && historyCount == 0 && historyActor == 0) &&
    (appointmentCount == 1 ==>
      eventCount == 1 && linkedEvent == eventId && stage == 1 &&
      historyCount == 1 && historyActor == actor && !syncFailed) &&
    (syncFailed ==> eventCount == 1 && appointmentCount == 0)
  }

  // Given: Ana está em Acompanhamento, sem consulta; a agenda está ligada.
  constructor (slotOccupied: bool)
    ensures Valid()
    ensures occupiedByOther == slotOccupied
    ensures eventCount == 0 && appointmentCount == 0 && stage == 0
  {
    contact := 1;
    service := 1;
    actor := 1;
    startsAt := 600;
    endsAt := 630;
    occupiedByOther := slotOccupied;
    eventCount := 0;
    eventId := 0;
    appointmentCount := 0;
    linkedEvent := 0;
    stage := 0;
    historyCount := 0;
    historyActor := 0;
    syncFailed := false;
  }

  // When: confirmar M01. A repetição recupera o evento criado para M01.
  method Confirm(interrupted: bool) returns (result: Result)
    requires Valid()
    modifies this
    ensures Valid()
    ensures contact == old(contact) && service == old(service) &&
            actor == old(actor) && startsAt == old(startsAt) &&
            endsAt == old(endsAt) && occupiedByOther == old(occupiedByOther)
    ensures old(occupiedByOther) ==>
      result == Occupied && eventCount == old(eventCount) &&
      appointmentCount == old(appointmentCount) && stage == old(stage) &&
      historyCount == old(historyCount)
    ensures !old(occupiedByOther) && old(eventCount) == 0 && interrupted ==>
      result == Unconfirmed && eventCount == 1 && appointmentCount == 0 &&
      stage == 0 && syncFailed
    ensures (!old(occupiedByOther) &&
      (old(eventCount) == 1 || !interrupted)) ==>
      result == Confirmed && eventCount == 1 && appointmentCount == 1 &&
      linkedEvent == eventId && stage == 1 && historyCount == 1 &&
      historyActor == actor && !syncFailed
  {
    if occupiedByOther {
      result := Occupied;
      return;
    }
    if eventCount == 0 {
      eventCount := 1;
      eventId := 1;
      if interrupted {
        syncFailed := true;
        result := Unconfirmed;
        return;
      }
    }
    // O evento existente é reutilizado; o pedido tem no máximo uma consulta.
    appointmentCount := 1;
    linkedEvent := eventId;
    stage := 1;
    historyCount := 1;
    historyActor := actor;
    syncFailed := false;
    result := Confirmed;
  }
}

// Then: UC02_P — consulta, evento, etapa e autoria do histórico.
method ScenarioSuccess()
{
  var b := new Booking(false);
  var r := b.Confirm(false);
  assert r == Confirmed;
  assert b.appointmentCount == 1 && b.eventCount == 1;
  assert b.linkedEvent == b.eventId && b.stage == 1;
  assert b.historyCount == 1 && b.historyActor == b.actor;
}

// Then: UC02_E1 — horário ocupado preserva ficha e não cria evento próprio.
method ScenarioOccupied()
{
  var b := new Booking(true);
  var r := b.Confirm(false);
  assert r == Occupied;
  assert b.appointmentCount == 0 && b.eventCount == 0;
  assert b.stage == 0 && b.historyCount == 0;
}

// Then: UC02_E2 — falha após criação e repetição convergem no mesmo evento.
method ScenarioRecovery()
{
  var b := new Booking(false);
  var first := b.Confirm(true);
  assert first == Unconfirmed;
  assert b.eventCount == 1 && b.eventId == 1;
  assert b.appointmentCount == 0 && b.stage == 0 && b.syncFailed;
  var second := b.Confirm(false);
  assert second == Confirmed;
  assert b.eventCount == 1 && b.appointmentCount == 1;
  assert b.linkedEvent == 1 && b.stage == 1;
}

// Caso adicional: repetir uma confirmação não duplica consulta, evento ou histórico.
method ScenarioRepeat()
{
  var b := new Booking(false);
  var first := b.Confirm(false);
  var second := b.Confirm(false);
  assert first == Confirmed && second == Confirmed;
  assert b.eventCount == 1 && b.appointmentCount == 1 && b.historyCount == 1;
}

method Main()
{
  ScenarioSuccess();
  ScenarioOccupied();
  ScenarioRecovery();
  ScenarioRepeat();
}
