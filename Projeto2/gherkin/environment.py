"""Prepare the real Django application with a fresh database for the suite."""

import os
import sys
from contextlib import ExitStack
from datetime import UTC, datetime
from pathlib import Path
from unittest.mock import patch


def setup_django():
    repo = os.environ.get("ELPESCLINIC_REPO")
    if not repo:
        raise RuntimeError(
            "Defina ELPESCLINIC_REPO com o caminho do repositório ElpesClinic."
        )
    backend = Path(repo).expanduser().resolve() / "backend"
    if not (backend / "config" / "settings.py").is_file():
        raise RuntimeError(f"Não foi encontrado o backend ElpesClinic em {backend}.")
    sys.path[:0] = [str(Path(__file__).resolve().parent), str(backend)]
    os.environ["DJANGO_SETTINGS_MODULE"] = "bdd_settings"

    import django

    django.setup()


setup_django()


def before_all(context):
    from django.contrib.postgres.fields import ArrayField
    from django.core.management import call_command
    from django.db import migrations

    # The PostgreSQL array is only used for duplicate-contact reviews, outside these scenarios.
    # PostgreSQL trigger guards are outside the SQLite suite; audit records are still checked.
    with (
        patch.object(ArrayField, "db_type", return_value="text"),
        patch(
            "apps.core.migration_ops.append_only", return_value=migrations.RunSQL("")
        ),
        patch(
            "apps.core.migration_ops.append_only_except_cleared",
            return_value=migrations.RunSQL(""),
        ),
    ):
        call_command("migrate", verbosity=0, interactive=False)


def single_process_queries(execute, sql, params, many, execution_context):
    # SQLite has no advisory locks. The suite runs one scenario at a time.
    if sql == "SELECT pg_advisory_xact_lock(hashtext(%s))":
        return None
    return execute(sql, params, many, execution_context)


def before_scenario(context, scenario):
    from apps.integrations import providers
    from apps.integrations.calendar import FakeCalendar
    from django.db import connection, transaction

    stack = ExitStack()
    context.add_cleanup(stack.close)
    stack.enter_context(transaction.atomic())
    context.add_cleanup(transaction.set_rollback, True)
    stack.enter_context(connection.execute_wrapper(single_process_queries))

    context.now = datetime(2026, 11, 30, 9, tzinfo=UTC)
    stack.enter_context(
        patch("django.utils.timezone.now", side_effect=lambda: context.now)
    )
    context.calendar_provider = FakeCalendar()
    stack.enter_context(
        patch.object(providers, "calendar", return_value=context.calendar_provider)
    )
