
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8080

WORKDIR /app

# Update Debian OS packages to receive available security patches
RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Copy application
COPY app.py ./app.py

# Create a non-root application user
RUN useradd --system --uid 10001 --no-create-home appuser

# Run application as non-root
USER 10001

EXPOSE 8080

CMD ["python", "app.py"]
