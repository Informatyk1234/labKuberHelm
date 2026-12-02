# Uzycie bazowego obrazu `python`,
# który zawiera wymagane przez nas srodowisko

FROM python:3.11.6-alpine

# Wybór /app jako katalogu w którym zawrzemy pliki aplikacji
WORKDIR /app

# Dodanie aplikacji i katalogu z zawartością
COPY app.py app.py
COPY web /web
RUN mkdir /web/persistent

# Uruchomienie aplikacji
CMD [ "python", "./app.py" ]
