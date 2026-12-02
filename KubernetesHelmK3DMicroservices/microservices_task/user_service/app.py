"""Prosty mikroserwis łączący się z pierwszym mikroserwisem do sprawdzenia czy działa"""
import os
import time

from flask import Flask, jsonify

PORT = int(os.getenv("SERWIS2_PORT") or 8001)

app = Flask(__name__)

@app.get("/")
def get_user():
    return jsonify({"user_id": 2, "username": "heheh", "email": "hehe@hehe.pl"})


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
            "SERWIS2_PORT": PORT,
            "NODE_NAME": os.getenv("HOSTNAME"),
        }
    )


def main():
    print("Starting user service...")
    time.sleep(10)  # celowe wydłużenie uruchamiania się aplikacji
    app.run(host="0.0.0.0", port=PORT)


if __name__ == "__main__":
    main()
