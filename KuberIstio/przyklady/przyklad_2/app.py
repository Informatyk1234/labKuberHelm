#!/usr/bin/env python3

import http.server
import socketserver
import os

# Wybór portu na którym aplikacja będzie odpowiadać
# Jeżeli zmienna środowiskowa PORT jest ustawiona, aplikacja użyje jej zawartości jako portu
ENV_PORT = os.environ.get('PORT')
PORT = int(ENV_PORT) if ENV_PORT != None else 8080

# Serwowanie zawartości katalogu web
DIRECTORY = "/web"
TO_WRITE=os.environ.get('TO_WRITE') if os.environ.get('TO_WRITE') != None else "/web/persistent/msg.txt"

# Handler SimpleHTTPRequestHandler będzie serwował pliki w katalogu "DIRECTORY"
class Handler(http.server.SimpleHTTPRequestHandler):
    def do_POST(self):
        if self.path == '/save':
            content_len = int(self.headers.get('Content-Length'))
            post_body = self.rfile.read(content_len)
            self.send_response(200)
            self.end_headers()
            f = open(TO_WRITE, "a")
            f.write(post_body.decode())
            f.write("\n")
            f.close()
            self.wfile.write("SAVED!".encode())
            return
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DIRECTORY, **kwargs)

# Uruchomienie aplikacji na porcie "PORT"
with socketserver.TCPServer(("", PORT), Handler) as httpd:
    print("serving_at_port", PORT, flush=True)
    httpd.serve_forever()
