import uuid

import pytest

from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.db.base import Base
from app.db.session import get_db
from app.main import app
from app.models import GlobalAccountLink, LocalProfile


@pytest.fixture
def client():
    test_engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )

    TestingSessionLocal = sessionmaker(
        bind=test_engine,
        autoflush=False,
        autocommit=False,
    )

    Base.metadata.create_all(bind=test_engine)

    def override_get_db():
        db = TestingSessionLocal()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db

    try:
        with TestClient(app) as test_client:
            yield test_client
    finally:
        app.dependency_overrides.pop(get_db, None)
        Base.metadata.drop_all(bind=test_engine)
        test_engine.dispose()


def test_create_local_profile(client):
    response = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "Eusai_92",
            "display_name": "Eusai",
            "bio": "Profil local KOTEYO",
        },
    )

    assert response.status_code == 201

    payload = response.json()

    assert payload["handle"] == "eusai_92"
    assert payload["display_name"] == "Eusai"
    assert payload["bio"] == "Profil local KOTEYO"
    assert payload["is_active"] is True
    assert payload["id"]


def test_duplicate_handle_is_rejected(client):
    data = {
        "handle": "koteyo_user",
        "display_name": "Utilisateur KOTEYO",
    }

    first = client.post("/api/v1/profiles/", json=data)

    second = client.post(
        "/api/v1/profiles/",
        json={
            **data,
            "handle": "KOTEYO_USER",
        },
    )

    assert first.status_code == 201
    assert second.status_code == 409


def test_profile_can_be_retrieved_and_updated(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "local_user",
            "display_name": "Nom initial",
        },
    )

    assert created.status_code == 201
    profile_id = created.json()["id"]

    retrieved = client.get(
        f"/api/v1/profiles/{profile_id}"
    )

    assert retrieved.status_code == 200
    assert retrieved.json()["display_name"] == "Nom initial"

    updated = client.patch(
        f"/api/v1/profiles/{profile_id}",
        json={
            "display_name": "Nouveau nom",
        },
    )

    assert updated.status_code == 200
    assert updated.json()["display_name"] == "Nouveau nom"


def test_invalid_handle_is_rejected(client):
    response = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "ab",
            "display_name": "Profil invalide",
        },
    )

    assert response.status_code == 422


def test_unknown_profile_returns_404(client):
    response = client.get(
        f"/api/v1/profiles/{uuid.uuid4()}"
    )

    assert response.status_code == 404


def test_handle_is_trimmed_and_lowercased(client):
    response = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "  Eusai_92  ",
            "display_name": "Eusai",
        },
    )

    assert response.status_code == 201
    assert response.json()["handle"] == "eusai_92"


def test_whitespace_only_display_name_is_rejected(client):
    response = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "valid_user",
            "display_name": "   ",
        },
    )

    assert response.status_code == 422


def test_whitespace_only_display_name_update_is_rejected(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "update_user",
            "display_name": "Nom initial",
        },
    )

    assert created.status_code == 201

    profile_id = created.json()["id"]

    response = client.patch(
        f"/api/v1/profiles/{profile_id}",
        json={
            "display_name": "   ",
        },
    )

    assert response.status_code == 422

def test_update_handle_already_used_returns_409(client):
    first = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "first_user",
            "display_name": "Premier utilisateur",
        },
    )

    second = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "second_user",
            "display_name": "DeuxiÃƒÂ¨me utilisateur",
        },
    )

    assert first.status_code == 201
    assert second.status_code == 201

    response = client.patch(
        f"/api/v1/profiles/{second.json()['id']}",
        json={"handle": "first_user"},
    )

    assert response.status_code == 409


def test_update_handle_null_returns_422(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "null_handle_user",
            "display_name": "Utilisateur",
        },
    )

    assert created.status_code == 201

    response = client.patch(
        f"/api/v1/profiles/{created.json()['id']}",
        json={"handle": None},
    )

    assert response.status_code == 422


def test_update_display_name_null_returns_422(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "null_name_user",
            "display_name": "Utilisateur",
        },
    )

    assert created.status_code == 201

    response = client.patch(
        f"/api/v1/profiles/{created.json()['id']}",
        json={"display_name": None},
    )

    assert response.status_code == 422

def test_partial_update_preserves_other_profile_fields(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "partial_update_user",
            "display_name": "Nom initial",
            "bio": "Biographie ÃƒÂ  conserver",
            "avatar_path": "avatars/profile.png",
        },
    )

    assert created.status_code == 201
    profile_id = created.json()["id"]

    response = client.patch(
        f"/api/v1/profiles/{profile_id}",
        json={"display_name": "Nom modifiÃƒÂ©"},
    )

    assert response.status_code == 200

    payload = response.json()

    assert payload["display_name"] == "Nom modifiÃƒÂ©"
    assert payload["bio"] == "Biographie ÃƒÂ  conserver"
    assert payload["avatar_path"] == "avatars/profile.png"


def test_profile_bio_can_be_cleared_with_null(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "clear_bio_user",
            "display_name": "Utilisateur",
            "bio": "Biographie temporaire",
        },
    )

    assert created.status_code == 201
    profile_id = created.json()["id"]

    response = client.patch(
        f"/api/v1/profiles/{profile_id}",
        json={"bio": None},
    )

    assert response.status_code == 200
    assert response.json()["bio"] is None
    assert response.json()["handle"] == "clear_bio_user"

def test_create_profile_rejects_unknown_fields(client):
    response = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "unknown_field_user",
            "display_name": "Utilisateur",
            "is_admin": True,
        },
    )

    assert response.status_code == 422


def test_update_profile_rejects_unknown_fields(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "patch_unknown_user",
            "display_name": "Utilisateur",
        },
    )

    assert created.status_code == 201

    response = client.patch(
        f"/api/v1/profiles/{created.json()['id']}",
        json={"is_admin": True},
    )

    assert response.status_code == 422
def test_empty_profile_update_is_rejected(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "empty_patch_user",
            "display_name": "Utilisateur",
        },
    )

    assert created.status_code == 201

    response = client.patch(
        f"/api/v1/profiles/{created.json()['id']}",
        json={},
    )

    assert response.status_code == 422

def test_whitespace_only_handle_is_rejected(client):
    response = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "   ",
            "display_name": "Utilisateur",
        },
    )

    assert response.status_code == 422


def test_whitespace_only_handle_update_is_rejected(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "valid_handle",
            "display_name": "Utilisateur",
        },
    )

    assert created.status_code == 201

    response = client.patch(
        f"/api/v1/profiles/{created.json()['id']}",
        json={"handle": "   "},
    )

    assert response.status_code == 422


def test_display_name_is_trimmed_on_creation(client):
    response = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "trim_create_user",
            "display_name": "  Nom utilisateur  ",
        },
    )

    assert response.status_code == 201
    assert response.json()["display_name"] == "Nom utilisateur"


def test_display_name_is_trimmed_on_update(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "trim_update_user",
            "display_name": "Ancien nom",
        },
    )

    assert created.status_code == 201

    response = client.patch(
        f"/api/v1/profiles/{created.json()['id']}",
        json={"display_name": "  Nouveau nom  "},
    )

    assert response.status_code == 200
    assert response.json()["display_name"] == "Nouveau nom"


def test_profile_avatar_can_be_cleared_with_null(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "avatar_clear_user",
            "display_name": "Utilisateur avatar",
            "avatar_path": "avatars/user.png",
        },
    )

    assert created.status_code == 201
    assert created.json()["avatar_path"] == "avatars/user.png"

    response = client.patch(
        f"/api/v1/profiles/{created.json()['id']}",
        json={"avatar_path": None},
    )

    assert response.status_code == 200
    assert response.json()["avatar_path"] is None

def test_invalid_profile_uuid_returns_422(client):
    response = client.get("/api/v1/profiles/not-a-valid-uuid")

    assert response.status_code == 422


def test_update_unknown_profile_returns_404(client):
    from uuid import uuid4

    response = client.patch(
        f"/api/v1/profiles/{uuid4()}",
        json={"display_name": "Profil inexistant"},
    )

    assert response.status_code == 404


def test_profile_can_be_deactivated(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "deactivate_test",
            "display_name": "Profil ÃƒÂ  dÃƒÂ©sactiver",
        },
    )

    assert created.status_code == 201
    profile_id = created.json()["id"]

    response = client.post(
        f"/api/v1/profiles/{profile_id}/deactivate"
    )

    assert response.status_code == 200
    assert response.json()["is_active"] is False

    retrieved = client.get(f"/api/v1/profiles/{profile_id}")

    assert retrieved.status_code == 200
    assert retrieved.json()["is_active"] is False


def test_deactivated_profile_cannot_be_updated(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "inactive_update",
            "display_name": "Profil inactif",
        },
    )

    profile_id = created.json()["id"]

    deactivated = client.post(
        f"/api/v1/profiles/{profile_id}/deactivate"
    )

    assert deactivated.status_code == 200

    response = client.patch(
        f"/api/v1/profiles/{profile_id}",
        json={"display_name": "Modification interdite"},
    )

    assert response.status_code == 409

    retrieved = client.get(f"/api/v1/profiles/{profile_id}")

    assert retrieved.json()["display_name"] == "Profil inactif"
    assert retrieved.json()["is_active"] is False


def test_profile_can_be_reactivated(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "reactivate_test",
            "display_name": "Profil rÃƒÂ©activable",
        },
    )

    profile_id = created.json()["id"]

    client.post(f"/api/v1/profiles/{profile_id}/deactivate")

    response = client.post(
        f"/api/v1/profiles/{profile_id}/activate"
    )

    assert response.status_code == 200
    assert response.json()["is_active"] is True

    updated = client.patch(
        f"/api/v1/profiles/{profile_id}",
        json={"display_name": "Profil rÃƒÂ©activÃƒÂ©"},
    )

    assert updated.status_code == 200
    assert updated.json()["display_name"] == "Profil rÃƒÂ©activÃƒÂ©"


def test_profile_deactivation_is_idempotent(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "deactivate_twice",
            "display_name": "DÃƒÂ©sactivation rÃƒÂ©pÃƒÂ©tÃƒÂ©e",
        },
    )

    profile_id = created.json()["id"]

    first = client.post(
        f"/api/v1/profiles/{profile_id}/deactivate"
    )

    second = client.post(
        f"/api/v1/profiles/{profile_id}/deactivate"
    )

    assert first.status_code == 200
    assert second.status_code == 200
    assert second.json()["is_active"] is False


def test_profile_reactivation_is_idempotent(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "activate_twice",
            "display_name": "RÃƒÂ©activation rÃƒÂ©pÃƒÂ©tÃƒÂ©e",
        },
    )

    profile_id = created.json()["id"]

    first = client.post(
        f"/api/v1/profiles/{profile_id}/activate"
    )

    second = client.post(
        f"/api/v1/profiles/{profile_id}/activate"
    )

    assert first.status_code == 200
    assert second.status_code == 200
    assert second.json()["is_active"] is True

def test_create_profile_rolls_back_after_commit_failure(monkeypatch):
    from sqlalchemy import create_engine
    from sqlalchemy.orm import Session
    from sqlalchemy.pool import StaticPool

    from app.db.base import Base
    from app.schemas.profile import ProfileCreate
    from app.services import profile_service

    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(bind=engine)

    rollback_called = False

    try:
        with Session(engine) as db:
            original_rollback = db.rollback

            def failing_commit():
                raise RuntimeError("Simulated commit failure")

            def tracking_rollback():
                nonlocal rollback_called
                rollback_called = True
                original_rollback()

            monkeypatch.setattr(db, "commit", failing_commit)
            monkeypatch.setattr(db, "rollback", tracking_rollback)

            with pytest.raises(RuntimeError, match="Simulated commit failure"):
                profile_service.create_profile(
                    db,
                    ProfileCreate(
                        handle="rollback_create",
                        display_name="Test rollback",
                    ),
                )

        assert rollback_called is True
    finally:
        Base.metadata.drop_all(bind=engine)
        engine.dispose()


def test_update_profile_rolls_back_after_commit_failure(monkeypatch):
    from sqlalchemy import create_engine, select
    from sqlalchemy.orm import Session
    from sqlalchemy.pool import StaticPool

    from app.db.base import Base
    from app.models.profile import LocalProfile
    from app.schemas.profile import ProfileCreate, ProfileUpdate
    from app.services import profile_service

    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(bind=engine)

    rollback_called = False

    try:
        with Session(engine) as db:
            profile = profile_service.create_profile(
                db,
                ProfileCreate(
                    handle="rollback_update",
                    display_name="Nom initial",
                ),
            )

            original_rollback = db.rollback

            def failing_commit():
                raise RuntimeError("Simulated commit failure")

            def tracking_rollback():
                nonlocal rollback_called
                rollback_called = True
                original_rollback()

            monkeypatch.setattr(db, "commit", failing_commit)
            monkeypatch.setattr(db, "rollback", tracking_rollback)

            with pytest.raises(RuntimeError, match="Simulated commit failure"):
                profile_service.update_profile(
                    db,
                    profile,
                    ProfileUpdate(display_name="Nom modifiÃ©"),
                )

            assert rollback_called is True

            monkeypatch.undo()

            persisted = db.scalar(
                select(LocalProfile).where(
                    LocalProfile.id == profile.id
                )
            )

            assert persisted.display_name == "Nom initial"
    finally:
        Base.metadata.drop_all(bind=engine)
        engine.dispose()


def test_set_profile_active_rolls_back_after_commit_failure(monkeypatch):
    from sqlalchemy import create_engine, select
    from sqlalchemy.orm import Session
    from sqlalchemy.pool import StaticPool

    from app.db.base import Base
    from app.models.profile import LocalProfile
    from app.schemas.profile import ProfileCreate
    from app.services import profile_service

    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(bind=engine)

    rollback_called = False

    try:
        with Session(engine) as db:
            profile = profile_service.create_profile(
                db,
                ProfileCreate(
                    handle="rollback_active",
                    display_name="Test activation",
                ),
            )

            original_rollback = db.rollback

            def failing_commit():
                raise RuntimeError("Simulated commit failure")

            def tracking_rollback():
                nonlocal rollback_called
                rollback_called = True
                original_rollback()

            monkeypatch.setattr(db, "commit", failing_commit)
            monkeypatch.setattr(db, "rollback", tracking_rollback)

            with pytest.raises(RuntimeError, match="Simulated commit failure"):
                profile_service.set_profile_active(
                    db,
                    profile,
                    False,
                )

            assert rollback_called is True

            monkeypatch.undo()

            persisted = db.scalar(
                select(LocalProfile).where(
                    LocalProfile.id == profile.id
                )
            )

            assert persisted.is_active is True
    finally:
        Base.metadata.drop_all(bind=engine)
        engine.dispose()

def test_deactivate_unknown_profile_returns_404(client):
    response = client.post(
        "/api/v1/profiles/00000000-0000-0000-0000-000000000000/deactivate"
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Profil introuvable."


def test_activate_unknown_profile_returns_404(client):
    response = client.post(
        "/api/v1/profiles/00000000-0000-0000-0000-000000000000/activate"
    )

    assert response.status_code == 404
    assert response.json()["detail"] == "Profil introuvable."


def test_deactivated_profile_remains_readable(client):
    created = client.post(
        "/api/v1/profiles/",
        json={
            "handle": "inactive_readable",
            "display_name": "Profil désactivé",
        },
    )

    assert created.status_code == 201

    profile_id = created.json()["id"]

    deactivated = client.post(
        f"/api/v1/profiles/{profile_id}/deactivate"
    )

    assert deactivated.status_code == 200
    assert deactivated.json()["is_active"] is False

    response = client.get(
        f"/api/v1/profiles/{profile_id}"
    )

    assert response.status_code == 200
    assert response.json()["is_active"] is False
