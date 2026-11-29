from behave import given
from django.contrib.auth import get_user_model
from django.test import Client


@given("que uma funcionária administrativa tem sessão iniciada")
def iniciar_sessao(context):
    context.staff = get_user_model().objects.create_user(username="rececao-bdd")
    context.client = Client()
    context.client.force_login(context.staff)
