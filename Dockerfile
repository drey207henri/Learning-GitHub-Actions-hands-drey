FROM python:3.12-slim

# Set working directory
WORKDIR /app

# Prevent Python from writing .pyc files & buffering stdout/stderr
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Environment variables for Flask (optional but useful)
ENV FLASK_ENV=production \
    PYTHONPATH=/app

# Copy the locked dependency list first (better layer caching).
# requirements.txt pins every package to an exact version + SHA-256 hash
# (generated from requirements.in with `uv pip compile --generate-hashes`).
COPY requirements.txt .

# Install dependencies securely:
#   --require-hashes      refuse any package whose hash doesn't match the lock file
#   --only-binary :all:   install prebuilt wheels only, never run setup.py scripts
# (No compiler needed any more, so build-essential/gcc were removed.)
RUN pip install --no-cache-dir --require-hashes --only-binary :all: -r requirements.txt

# Copy ONLY the application code (not the whole folder)
COPY app.py .

# Create non-root user for security
RUN useradd -m appuser
USER appuser

# Expose Flask port
EXPOSE 8000

# Use Gunicorn for production serving
# Replace `app:app` with your Flask instance path if different
# 1 worker with 4 threads: idle keep-alive connections (e.g. from Chrome) no longer block
# the only worker, and all threads share the same in-memory task list.
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "1", "--threads", "4", "app:app"]