from app import health_response


def test_health_response_is_healthy() -> None:
    status, payload = health_response()

    assert status == 200
    assert payload == {"status": "ok"}
