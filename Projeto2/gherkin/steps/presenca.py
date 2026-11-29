from datetime import UTC, datetime, timedelta
from uuid import uuid4

from apps.contacts.models import Contact
from apps.journey.models import JourneyCard, JourneyStage
from apps.scheduling.models import AppointmentState, Calendar
from apps.scheduling.services import book_appointment, record_attendance
from behave import given, then, when

APPOINTMENT_STATES = {label: state for state, label in AppointmentState.choices}
CARD_STAGES = {label: stage for stage, label in JourneyStage.choices}
CARD_STAGES["1.ª consulta marcada"] = JourneyStage.PRIMEIRA_CONSULTA_MARCADA


def book(context, start):
    return book_appointment(
        contact_id=context.contact.pk,
        calendar_id=context.calendar.pk,
        starts_at=start,
        ends_at=start + timedelta(minutes=30),
        client_request_key=uuid4(),
        actor=context.staff,
    )


@given('que a consulta selecionada de Ana está em "Confirmado"')
def booked_consultation(context):
    context.contact = Contact.objects.create(display_name="Ana", source="MANUAL")
    context.card = JourneyCard.objects.create(
        contact=context.contact, stage="ACOMPANHAMENTO"
    )
    context.calendar = Calendar.objects.create(
        google_calendar_id="bdd-presenca", label="Clínica BDD"
    )
    context.appointment = book(context, datetime(2026, 12, 1, 10, tzinfo=UTC))
    assert context.appointment.state == AppointmentState.CONFIRMED


def assert_synced_first(context):
    assert context.appointment.is_first_consultation
    assert context.appointment.sync_state == "SYNCED"
    assert context.appointment.pending_change is None


@given("que é a primeira consulta e está terminada e sincronizada")
@given("que a primeira consulta terminou e está sincronizada")
def ended_first(context):
    assert_synced_first(context)
    context.now = context.appointment.ends_at + timedelta(minutes=1)


@given("que é uma consulta de seguimento terminada e sincronizada")
def ended_follow_up(context):
    ended_first(context)
    first = context.appointment
    record_attendance(
        appointment=first,
        attended=True,
        expected_version=first.version,
        actor=context.staff,
    )
    context.appointment = book(context, context.now + timedelta(days=1))
    context.now = context.appointment.ends_at + timedelta(minutes=1)
    assert not context.appointment.is_first_consultation
    assert context.appointment.state == AppointmentState.CONFIRMED
    assert context.appointment.sync_state == "SYNCED"
    assert context.appointment.pending_change is None


@given("que a primeira consulta está sincronizada e ainda decorre")
def in_progress(context):
    assert_synced_first(context)
    context.now = context.appointment.starts_at + timedelta(minutes=1)


@given("que a funcionária abriu a versão {old:d} e a versão atual é {current:d}")
def stale_version(context, old, current):
    assert context.appointment.version == old
    context.appointment.version = current
    context.appointment.save(update_fields=["version"])


@given("que a primeira consulta terminou e há uma remarcação por sincronizar")
def pending_reschedule(context):
    ended_first(context)
    context.appointment.pending_change = {"action": "RESCHEDULED"}
    context.appointment.save(update_fields=["pending_change"])


@given('que o cartão está em "{stage}"')
def check_initial_stage(context, stage):
    context.card.refresh_from_db()
    assert context.card.stage == CARD_STAGES[stage]


def submit_result(context, result, version=None):
    context.card.refresh_from_db()
    context.previous_stage = context.card.stage
    context.previous_changes = list(context.card.history.values_list("pk", flat=True))
    context.response = context.client.post(
        f"/api/v1/appointments/{context.appointment.pk}/attendance",
        {
            "attended": APPOINTMENT_STATES[result] == AppointmentState.ATTENDED,
            "version": context.appointment.version if version is None else version,
        },
        content_type="application/json",
    )
    context.appointment.refresh_from_db()
    context.card.refresh_from_db()


@when('regista "{result}"')
@when('tenta registar "{result}"')
def register_result(context, result):
    submit_result(context, result)


@when('tenta registar "{result}" a partir da versão {version:d}')
def register_stale_result(context, result, version):
    submit_result(context, result, version)


@then('a consulta fica em "{state}" e o cartão em "{stage}"')
def state_and_stage(context, state, stage):
    assert context.response.status_code == 200, context.response.content
    assert context.appointment.state == APPOINTMENT_STATES[state]
    assert context.card.stage == CARD_STAGES[stage], (context.card.stage, stage)


@then("o histórico liga a mudança de etapa à consulta e à funcionária")
def attendance_history(context):
    change = context.card.history.get(source="ATTENDANCE")
    assert (change.appointment_id, change.actor_id) == (
        context.appointment.pk,
        context.staff.pk,
    )
    logged = context.appointment.history.get(event_type="ATTENDANCE_RECORDED")
    assert (logged.state, logged.actor_id) == (
        context.appointment.state,
        context.staff.pk,
    )


@then("o histórico de etapas permanece igual")
def no_new_stage_history(context):
    assert set(context.card.history.values_list("pk", flat=True)) == set(
        context.previous_changes
    )


def error_message(context, status):
    assert context.response.status_code == status, context.response.content
    return context.response.json()["error"]["message"]


@then("o CRM indica que o registo só é permitido após o fim da consulta")
def reject_too_early(context):
    assert "depois do fim da consulta" in error_message(context, 400)


@then("o CRM pede que consulte a versão atual")
def reject_version_conflict(context):
    assert "Atualize" in error_message(context, 409)
    assert context.response.json()["error"]["code"] == "conflict"


@then("o CRM indica que é preciso regularizar a situação no calendário")
def reject_pending_change(context):
    assert "Confirme primeiro o estado desta consulta no calendário" in error_message(
        context, 400
    )


@then('a consulta mantém-se em "{state}" e o cartão na mesma etapa')
def no_state_or_stage_change(context, state):
    assert context.appointment.state == APPOINTMENT_STATES[state]
    same_stage(context)


@then('a consulta continua em "{state}", na versão {version:d}')
def same_state_and_version(context, state, version):
    assert (context.appointment.state, context.appointment.version) == (
        APPOINTMENT_STATES[state],
        version,
    )


@then("o cartão permanece na mesma etapa")
def same_stage(context):
    assert context.card.stage == context.previous_stage
    no_new_stage_history(context)
