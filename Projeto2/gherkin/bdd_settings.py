"""Isolated settings for the course's single-process BDD suite."""

import base64
import os
from unittest.mock import patch

os.environ.update(
    APP_ENV="test",
    DEV_AUTO_LOGIN_USER="",
    DEBUG="0",
    ALLOWED_HOSTS="testserver",
    SECRET_KEY="fictional-key-for-bdd",
    DB_PASSWORD="unused-in-sqlite",
    DB_ENCRYPTION_KEY=base64.b64encode(b"e" * 32).decode(),
    DB_BLIND_INDEX_KEY=base64.b64encode(b"b" * 32).decode(),
    INTEGRATIONS="fake",
)

with patch("dotenv.load_dotenv"):
    from config.settings import *  # noqa: F403

DATABASES = {"default": {"ENGINE": "django.db.backends.sqlite3", "NAME": ":memory:"}}
PASSWORD_HASHERS = ["django.contrib.auth.hashers.MD5PasswordHasher"]
