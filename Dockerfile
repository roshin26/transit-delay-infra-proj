
FROM python:3.12-slim


ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1


RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        pkg-config \
        default-libmysqlclient-dev \
    && rm -rf /var/lib/apt/lists/*


WORKDIR /app


COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt


COPY . .

RUN SECRET_KEY=build-only-not-a-real-key python manage.py collectstatic --noinput


RUN useradd --create-home --uid 1000 appuser \
    && chown -R appuser:appuser /app
USER appuser


EXPOSE 8000
CMD ["gunicorn", "transit_tracker.wsgi:application", \
     "--bind", "0.0.0.0:8000", \
     "--workers", "1", \
     "--threads", "4", \
     "--access-logfile", "-"]