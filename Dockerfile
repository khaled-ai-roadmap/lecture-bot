FROM python:3.11-slim
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
# The code archive is uploaded through the GitHub web page, which renames it on
# every upload, so it is copied by pattern and the newest one is unpacked.
COPY payload*.zip /app/
RUN python -c "import glob,zipfile; f=sorted(glob.glob('/app/payload*.zip'))[-1]; print('unpacking', f); zipfile.ZipFile(f).extractall('/app')" \
 && rm -f /app/payload*.zip
RUN pip install --no-cache-dir -r requirements.txt
ENV DATA_DIR=/tmp/lecture-bot PORT=10000 PYTHONUNBUFFERED=1
EXPOSE 10000
CMD ["python", "bot.py"]
