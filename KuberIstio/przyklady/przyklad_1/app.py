#!/usr/bin/env python3

import http.server
import socketserver
import os

# Wybór portu na którym aplikacja będzie odpowiadać
# Jeżeli zmienna środowiskowa PORT jest ustawiona, aplikacja użyje jej zawartości jako portu
ENV_PORT = os.environ.get('PORT')
PORT = int(ENV_PORT) if ENV_PORT != None else 8080

# Serwowanie zawartości katalogu web
DIRECTORY = "web"

# Handler SimpleHTTPRequestHandler będzie serwował pliki w katalogu "DIRECTORY"
class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DIRECTORY, **kwargs)

# Uruchomienie aplikacji na porcie "PORT"
with socketserver.TCPServer(("", PORT), Handler) as httpd:
    print("serving_at_port", PORT, flush=True)
    httpd.serve_forever()
