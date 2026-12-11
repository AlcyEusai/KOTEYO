import pytest
from pydantic import ValidationError

from app.core.config import Settings


def build_settings(**overrides):
    return Settings(_env_file=None, **overrides)


def test_debug_is_disabled_by_default():
    settings = build_settings()
    assert settings.debug is False


def test_development_environment_is_supported():
    settings = build_settings(environment="development")
    assert settings.environment == "development"


def test_testing_environment_is_supported():
    settings = build_settings(environment="testing")
    assert settings.environment == "testing"


def test_unknown_environment_is_rejected():
    with pytest.raises(ValidationError):
        build_settings(environment="staging")


def test_production_rejects_debug_mode():
    with pytest.raises(ValidationError):
        build_settings(environment="production", debug=True)


def test_production_accepts_https_origins():
    settings = build_settings(
        environment="production",
        debug=False,
        cors_origins=["https://koteyo.example"],
    )
    assert settings.cors_origins == ["https://koteyo.example"]


def test_production_rejects_http_origins():
    with pytest.raises(ValidationError):
        build_settings(
            environment="production",
            debug=False,
            cors_origins=["http://koteyo.example"],
        )


def test_wildcard_cors_origin_is_rejected():
    with pytest.raises(ValidationError):
        build_settings(cors_origins=["*"])


def test_invalid_cors_origin_is_rejected():
    with pytest.raises(ValidationError):
        build_settings(cors_origins=["not-a-valid-origin"])


def test_localhost_http_origin_is_allowed_in_development():
    settings = build_settings(
        environment="development",
        cors_origins=["http://localhost:3000"],
    )
    assert settings.cors_origins == ["http://localhost:3000"]