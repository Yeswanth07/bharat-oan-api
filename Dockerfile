# Use Python as the base image
FROM python:3.11-slim

# Set work directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    supervisor \
    gcc \
    python3-dev \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements first for better Docker layer caching
COPY requirements.txt .

# Add pip index
RUN pip config set global.index-url https://pypi.org/simple

# Install Python dependencies
RUN python3 -m pip install --upgrade pip && python3 -m pip install --upgrade setuptools && python3 -m pip install --upgrade wheel
RUN python3 -m pip install --no-cache-dir -r requirements.txt

# Add build arguments for configuration
ARG LLM_PROVIDER
ARG LLM_MODEL_NAME
ARG GEMINI_API_KEY
ARG OPENAI_API_KEY
ARG MAPBOX_API_TOKEN
ARG ENVIRONMENT
ARG LOGFIRE_TOKEN
ARG LANGFUSE_SECRET_KEY
ARG LANGFUSE_PUBLIC_KEY
ARG LANGFUSE_BASE_URL

# Set them as environment variables in the image
ENV LLM_PROVIDER=$LLM_PROVIDER \
    LLM_MODEL_NAME=$LLM_MODEL_NAME \
    GEMINI_API_KEY=$GEMINI_API_KEY \
    OPENAI_API_KEY=$OPENAI_API_KEY \
    MAPBOX_API_TOKEN=$MAPBOX_API_TOKEN \
    ENVIRONMENT=$ENVIRONMENT \
    LOGFIRE_TOKEN=$LOGFIRE_TOKEN \
    LANGFUSE_SECRET_KEY=$LANGFUSE_SECRET_KEY \
    LANGFUSE_PUBLIC_KEY=$LANGFUSE_PUBLIC_KEY \
    LANGFUSE_BASE_URL=$LANGFUSE_BASE_URL

# Copy application code
COPY . .

# Create logs directory for supervisord
RUN mkdir -p /app/logs

# Copy supervisor configuration
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# Create non-root user for security (optional)
# RUN useradd --create-home --shell /bin/bash app
# RUN chown -R app:app /app
# USER app

# Expose FastAPI port
EXPOSE 8000

# Start supervisor to manage both FastAPI and Celery
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]