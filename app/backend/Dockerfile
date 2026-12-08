FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /srv

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# El volumen con nombre hereda el propietario de /uploads al crearse.
RUN useradd --create-home --uid 10001 appuser \
    && mkdir /uploads \
    && chown appuser:appuser /uploads
USER appuser

EXPOSE 8000
CMD ["uvicorn", "app.main:create_app", "--factory", "--host", "0.0.0.0", "--port", "8000"]
