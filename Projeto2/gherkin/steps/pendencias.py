from unittest.mock import Mock

from apps.contacts.models import Contact
from apps.messaging.models import (
    ChannelAccount,
    ChannelIdentity,
    Conversation,
    Provider,
)
from behave import given, then, when
from django.http import JsonResponse
from inbox_example import open_pending_inbox

CHANNELS = {"WhatsApp": Provider.WHATSAPP, "Instagram": Provider.INSTAGRAM}
STATES = {"Aberta": Conversation.State.OPEN, "Arquivada": Conversation.State.ARCHIVED}
WAITING = {
    "Clínica": Conversation.WaitingOn.CLINIC,
    "Contacto": Conversation.WaitingOn.CONTACT,
    "Ninguém": Conversation.WaitingOn.NONE,
}


def create_conversation(reference, name, channel, state, waiting, unread):
    contact, _ = Contact.objects.get_or_create(
        display_name=name, defaults={"source": "MANUAL"}
    )
    provider = CHANNELS[channel]
    account, _ = ChannelAccount.objects.get_or_create(
        provider=provider, external_account_id=channel
    )
    identity = ChannelIdentity.objects.create(
        channel_account=account,
        external_identity_id=reference,
        contact=contact,
        link_state=ChannelIdentity.LinkState.LINKED,
    )
    return Conversation.objects.create(
        channel_identity=identity,
        state=STATES[state],
        waiting_on=WAITING[waiting],
        unread_count=unread,
    )


@given("que existem as seguintes conversas:")
def conversations_from_table(context):
    context.expected_display = {}
    context.conversation_ids = {}
    for row in context.table:
        reference, name, channel = row["id"], row["contacto"], row["canal"]
        conversation = create_conversation(
            reference,
            name,
            channel,
            row["situação"],
            row["quem deve responder"],
            int(row["não lidas"]),
        )
        context.conversation_ids[reference] = str(conversation.pk)
        context.expected_display[str(conversation.pk)] = (name, CHANNELS[channel])


@given("que a única conversa aberta aguarda resposta do contacto")
def only_contact_waiting(context):
    create_conversation("C01", "Ana", "WhatsApp", "Aberta", "Contacto", 1)


@given("que a caixa de entrada está indisponível")
def inbox_unavailable(context):
    context.fetch = Mock(
        return_value=JsonResponse({"error": "unavailable"}, status=503)
    )


@when("consulta as conversas a aguardar resposta da clínica")
def load_pending(context):
    context.view = open_pending_inbox(getattr(context, "fetch", context.client.get))


@then('a lista contém exatamente as conversas "{first}" e "{second}"')
def exact_conversations(context, first, second):
    assert sorted(row["id"] for row in context.view.rows) == sorted(
        [context.conversation_ids[first], context.conversation_ids[second]]
    )


@then("apresenta o nome do contacto e o canal de cada conversa")
def contact_and_channel(context):
    for row in context.view.rows:
        assert (row["display_name"], row["provider"]) == context.expected_display[
            row["id"]
        ]


@then("a lista contém zero conversas")
def list_is_empty(context):
    assert context.view.rows == []


@then("é indicada a ausência de conversas a aguardar resposta da clínica")
def show_empty_message(context):
    assert (
        context.view.message == "Não existem conversas a aguardar resposta da clínica."
    )


@then("o CRM indica que não conseguiu carregar a lista")
def show_error(context):
    assert context.view.rows is None
    assert context.view.message == "Não foi possível carregar a lista."


@then("permite voltar a tentar")
def offers_retry(context):
    assert context.view.can_retry
    context.fetch.assert_called_once()
    context.fetch.side_effect = context.client.get
    assert open_pending_inbox(context.fetch).rows == []
    assert context.fetch.call_count == 2
