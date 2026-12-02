FROM python:3.11-alpine
CMD ["python", "app.py"]
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt --no-cache-dir && rm requirements.txt
COPY app.py .
