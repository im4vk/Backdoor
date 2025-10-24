FROM python:3.11-slim

# Install dependencies
RUN apt-get update && apt-get install -y \
    tcpdump \
    net-tools \
    vim \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Install Python packages
RUN pip install --no-cache-dir \
    flask \
    scapy \
    pandas

# Create working directory
WORKDIR /monitoring

# Copy monitoring scripts
COPY scripts/ /monitoring/scripts/
COPY dashboards/ /monitoring/dashboards/

# Expose port for web dashboard
EXPOSE 9090

# Make scripts executable
RUN chmod +x /monitoring/scripts/*.py

# Start monitoring dashboard
CMD ["python", "/monitoring/dashboards/monitor_dashboard.py"]

