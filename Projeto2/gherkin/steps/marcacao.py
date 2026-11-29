from datetime import datetime
from unittest.mock import patch
from uuid import uuid4
from zoneinfo import ZoneInfo

from apps.contacts.models import Contact
from apps.integrations.calendar import EventDraft
from apps.integrations.errors import ProviderUnavailable
from apps.journey.models import ClinicService, JourneyCard
from apps.scheduling.models import Appointment, Calendar
from behave import given, then, when


def linked_events(context):
    return context.calendar_provider.events.get(context.calendar.google_calendar_id, {})


def request_appointments(context):
    return Appointment.objects.filter(client_request_key=context.request_key)


def post_booking(context):
    context.response = context.client.post(
        "/api/v1/appointments",
        {
            "contact": str(context.contact.pk),
            "calendar": str(context.calendar.pk),
            "service": str(context.service.pk),
            "starts_at": context.starts_at.isoformat(),
            "ends_at": context.ends_at.isoformat(),
            "client_request_key": str(context.request_key),
        },
        content_type="application/json",
    )


@given('que Ana tem cartão em "Acompanhamento" e nenhuma consulta anterior')
def new_contact(context):
    context.contact = Contact.objects.create(display_name="Ana", source="MANUAL")
    context.card = JourneyCard.objects.create(
        contact=context.contact, stage="ACOMPANHAMENTO"
    )
    assert not context.contact.appointments.exists()


@given("que o calendário Google da clínica está ligado")
def clinic_calendar(context):
    context.calendar = Calendar.objects.create(
        google_calendar_id="bdd-clinica", label="Clínica BDD"
    )


@given("que o pedido {reference} é para {day} das {start} às {end} em {zone}")
def appointment_interval(context, reference, day, start, end, zone):
    context.reference = reference
    context.request_key = uuid4()
    context.starts_at = datetime.strptime(f"{day} {start}", "%d/%m/%Y %H:%M").replace(
        tzinfo=ZoneInfo(zone)
    )
    context.ends_at = datetime.strptime(f"{day} {end}", "%d/%m/%Y %H:%M").replace(
        tzinfo=ZoneInfo(zone)
    )


@given('que o serviço escolhido no pedido {reference} é "{service}"')
def selected_service(context, reference, service):
    assert reference == context.reference
    context.service = ClinicService.objects.create(code="avaliacao", label=service)


@given("que o intervalo de {reference} está livre")
def slot_free(context, reference):
    assert reference == context.reference
    assert not linked_events(context)


@given("que o intervalo de {reference} ficou ocupado antes da confirmação")
def slot_occupied(context, reference):
    assert reference == context.reference
    context.calendar_provider.create_event(
        calendar_id=context.calendar.google_calendar_id,
        request_key=uuid4(),
        draft=EventDraft("Ocupado", context.starts_at, context.ends_at),
    )


@given("que o Google cria o evento mas a resposta de criação é interrompida")
def interrupted_creation(context):
    context.interrupted = True


@when("confirma o pedido {reference} para Ana")
def confirm_request(context, reference):
    assert reference == context.reference
    if not getattr(context, "interrupted", False):
        post_booking(context)
        return

    create_event = context.calendar_provider.create_event

    def create_then_interrupt(**kwargs):
        event = create_event(**kwargs)
        context.original_event_id = event.event_id
        raise ProviderUnavailable("Interrupção simulada depois da criação")

    with patch.object(
        context.calendar_provider, "create_event", side_effect=create_then_interrupt
    ):
        post_booking(context)


@when("repete a confirmação do mesmo pedido {reference}")
def repeat_request(context, reference):
    assert reference == context.reference
    post_booking(context)


def confirmed_appointment(context):
    assert context.response.status_code in {200, 201}, context.response.content
    return request_appointments(context).get(state="CONFIRMED", sync_state="SYNCED")


@then('existe uma consulta em "Confirmado" na ficha de Ana nesse intervalo')
def confirmed_for_contact(context):
    row = confirmed_appointment(context)
    assert (row.contact_id, row.service_id) == (context.contact.pk, context.service.pk)
    assert (row.starts_at, row.ends_at) == (context.starts_at, context.ends_at)
    assert row.is_first_consultation


@then("a consulta está ligada a um único evento Google no mesmo intervalo")
def unique_linked_event(context):
    row = confirmed_appointment(context)
    assert set(linked_events(context)) == {row.google_event_id}
    event = linked_events(context)[row.google_event_id]
    assert (event.starts_at, event.ends_at, event.title) == (
        context.starts_at,
        context.ends_at,
        context.service.label,
    )


@then('o cartão de Ana está em "1.ª consulta marcada"')
def first_consultation_stage(context):
    context.card.refresh_from_db()
    assert context.card.stage == "PRIMEIRA_CONSULTA_MARCADA"


@then("o histórico identifica a marcação e a funcionária que a realizou")
def booking_history(context):
    row = confirmed_appointment(context)
    assert row.history.get(event_type="CREATED").actor_id == context.staff.pk
    assert context.card.history.get(appointment=row).actor_id == context.staff.pk


@then("o CRM indica que o horário está ocupado")
def occupied_rejection(context):
    assert context.response.status_code == 409
    assert "ocupado" in context.response.json()["error"]["message"]


@then("não existe consulta confirmada nem evento referentes ao pedido {reference}")
def no_request_artifacts(context, reference):
    assert reference == context.reference
    assert (
        not request_appointments(context)
        .filter(state="CONFIRMED", sync_state="SYNCED")
        .exists()
    )
    assert (
        context.calendar_provider.find_event(
            calendar_id=context.calendar.google_calendar_id,
            request_key=context.request_key,
        )
        is None
    )


@then('o cartão de Ana permanece em "Acompanhamento"')
def still_following(context):
    context.card.refresh_from_db()
    assert context.card.stage == "ACOMPANHAMENTO"


@then("o CRM informa que a sincronização não foi confirmada")
def sync_failed(context):
    assert context.response.status_code >= 400
    assert context.response.json()["error"]["code"] == "provider_unavailable"
    assert "Não foi possível confirmar" in context.response.json()["error"]["message"]
    assert request_appointments(context).get().sync_state == "FAILED"


@then("existe uma única consulta confirmada para {reference}")
def recovered_once(context, reference):
    assert reference == context.reference
    row = confirmed_appointment(context)
    assert Appointment.objects.count() == len(linked_events(context)) == 1
    assert row.history.filter(event_type="CREATED").count() == 1


@then("está ligada ao evento Google já criado para {reference}")
def recovered_original_event(context, reference):
    assert reference == context.reference
    assert confirmed_appointment(context).google_event_id == context.original_event_id
