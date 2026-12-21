FROM python:3.11-slim
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY payload.zip /app/payload.zip
RUN python -c "import zipfile; zipfile.ZipFile('/app/payload.zip').extractall('/app')" \
    && rm /app/payload.zip
RUN pip install --no-cache-dir -r requirements.txt
ENV DATA_DIR=/tmp/lecture-bot PORT=8080 PYTHONUNBUFFERED=1
EXPOSE 8080
CMD ["python", "bot.py"]
