from app.db.base import Base
from app.db.session import engine
from app.models import GlobalAccountLink, LocalProfile


def init_db() -> None:
    """Crée les tables des modèles importés."""

    Base.metadata.create_all(bind=engine)


if __name__ == "__main__":
    init_db()
    print("Initialisation de la base KOTEYO terminée.")