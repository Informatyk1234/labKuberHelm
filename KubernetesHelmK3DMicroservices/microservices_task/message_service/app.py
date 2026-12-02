"""Prosty mikroserwis wysyłający wiadomość Hello World"""
import os
import time
from flask import Flask, jsonify
import requests

PORT = int(os.getenv("SERWIS1_PORT") or 8000)
USERS_URL = os.getenv("SERWIS2_URL")

app = Flask(__name__)

@app.get("/")
def get_messages():
    from_user = requests.get(f"{USERS_URL}").json()
    return jsonify([{"message": "Hello world!", "from": from_user}])


@app.get("/-/ready")
def readiness():
    """Endpoint służący do wykrywania czy pod jest gotowy do pracy"""
    return "OK"


@app.get("/-/healthy")
def healthiness():
    """Endpoint służący do wykrywania czy dany pod dalej działa"""
    return "OK"


@app.get("/-/envs")
def environment_variables():
    """Endpoint by móc zweryfikować czy poprawnie wpisały się wartości zmiennych środowiskowych"""
    return jsonify(
        {
            "SERWIS1_PORT": PORT,
            "SERWIS2_URL": USERS_URL,
            "NODE_NAME": os.getenv("HOSTNAME"),
        }
    )


def main():
    print("Starting messages service...")
    time.sleep(10)
    # Port ustawiany także z poziomu zmiennej środowiskowej, jest to standardowa praktyka
    # w przygotowywaniu aplikacji cloud native, które muszą być łatwo konfigurowalne przy uruchomieniu w kontenerze
    app.run(host="0.0.0.0", port=PORT)


if __name__ == "__main__":
    main()
