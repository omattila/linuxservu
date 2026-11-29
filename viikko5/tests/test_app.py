from app import app

def test_homepage():
    client = app.test_client()
    response = client.get("/viikko5/")
    assert response.status_code == 200
    assert "Paikallinen tekoälychat".encode("utf-8") in response.data

def test_health():
    client = app.test_client()
    response = client.get("/viikko5/health")
    assert response.status_code == 200
    assert response.json["status"] == "ok"
