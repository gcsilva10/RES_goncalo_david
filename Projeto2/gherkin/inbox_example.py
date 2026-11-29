"""Reference view for the pending inbox specified in UC-01."""

from dataclasses import dataclass

EMPTY_MESSAGE = "Não existem conversas a aguardar resposta da clínica."
ERROR_MESSAGE = "Não foi possível carregar a lista."


@dataclass
class PendingInbox:
    rows: list[dict] | None
    message: str = ""
    can_retry: bool = False


def open_pending_inbox(fetch):
    rows = []
    page = 1
    while True:
        response = fetch("/api/v1/conversations", {"state": "OPEN", "page": page})
        if response.status_code != 200:
            return PendingInbox(None, ERROR_MESSAGE, can_retry=True)
        data = response.json()
        rows.extend(
            row
            for row in data["results"]
            if row["state"] == "OPEN" and row["waiting_on"] == "CLINIC"
        )
        if not data["next"]:
            return PendingInbox(rows, EMPTY_MESSAGE if not rows else "")
        page += 1
