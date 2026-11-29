from unittest.mock import patch

import app.main as main_mod


def test_health_returns_commit_sha(monkeypatch):
    monkeypatch.setenv("APP_COMMIT_SHA", "abc1234def5678")
    client = main_mod.create_app().test_client()
    resp = client.get("/week5/health")
    assert resp.status_code == 200
    assert resp.get_json() == {"status": "ok", "commit": "abc1234def5678"}


def test_index_and_chat_with_mocked_db_and_llm():
    stored = []

    def fake_fetch(sid):
        return [m for m in stored if m["session_id"] == sid]

    def fake_save(sid, role, content):
        stored.append({"session_id": sid, "role": role, "content": content})

    with (
        patch.object(main_mod, "fetch_history", side_effect=fake_fetch),
        patch.object(main_mod, "save_message", side_effect=fake_save),
        patch.object(main_mod, "ask_ollama", return_value="Mocked reply from qwen3.5:4b"),
    ):
        client = main_mod.create_app().test_client()
        page = client.get("/week5/")
        assert page.status_code == 200

        res = client.post("/week5/api/chat", json={"message": "Hello"})
        assert res.status_code == 200
        assert res.get_json() == {"reply": "Mocked reply from qwen3.5:4b"}

        page_after = client.get("/week5/")
        assert b"Hello" in page_after.data
        assert b"Mocked reply from qwen3.5:4b" in page_after.data
