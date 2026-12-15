from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_health():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json()["status"] == "ok"


def test_create_list_delete_note():
    r = client.post("/notes", json={"text": "hello"})
    assert r.status_code == 201
    note_id = r.json()["id"]
    assert any(n["id"] == note_id for n in client.get("/notes").json())
    assert client.delete(f"/notes/{note_id}").status_code == 204
    assert client.delete(f"/notes/{note_id}").status_code == 404


def test_metrics_exposed():
    assert client.get("/metrics").status_code == 200
