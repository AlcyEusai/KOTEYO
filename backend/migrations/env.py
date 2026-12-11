from logging.config import fileConfig
from pathlib import Path
import sys

from alembic import context

# Garantit que le package app est importable depuis backend.
BACKEND_DIR = Path(__file__).resolve().parents[1]
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

from app.core.config import settings
from app.db.base import Base
from app.db.session import engine
from app.models import GlobalAccountLink, LocalProfile  # noqa: F401

config = context.config

if config.config_file_name is not None:
    fileConfig(config.config_file_name)

# Métadonnées de tous les modèles SQLAlchemy KOTEYO.
target_metadata = Base.metadata

# L'URL vient de la configuration centrale KOTEYO.
# Le double % évite une interpolation incorrecte de ConfigParser.
config.set_main_option(
    "sqlalchemy.url",
    settings.database_url.replace("%", "%%"),
)


def run_migrations_offline() -> None:
    """Génère les instructions de migration sans connexion directe."""

    context.configure(
        url=settings.database_url,
        target_metadata=target_metadata,
        literal_binds=True,
        dialect_opts={"paramstyle": "named"},
        compare_type=True,
    )

    with context.begin_transaction():
        context.run_migrations()


def run_migrations_online() -> None:
    """Exécute les migrations avec le moteur SQLAlchemy KOTEYO."""

    with engine.connect() as connection:
        context.configure(
            connection=connection,
            target_metadata=target_metadata,
            compare_type=True,
        )

        with context.begin_transaction():
            context.run_migrations()


if context.is_offline_mode():
    run_migrations_offline()
else:
    run_migrations_online()