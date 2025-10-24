FROM kalilinux/kali-rolling:latest

# Install essential tools
RUN apt-get update && apt-get install -y \
    netcat-traditional \
    curl \
    wget \
    nmap \
    python3 \
    python3-pip \
    vim \
    net-tools \
    dnsutils \
    tcpdump \
    john \
    hydra \
    sqlmap \
    nikto \
    && rm -rf /var/lib/apt/lists/*

# Install Python packages
RUN pip3 install requests pwntools beautifulsoup4 --break-system-packages

# Create working directory
WORKDIR /attacks

# Copy attack scripts
COPY exploits/ /attacks/exploits/
COPY payloads/ /attacks/payloads/
COPY menu.sh /attacks/
COPY tools/ /attacks/tools/

# Make scripts executable
RUN chmod +x /attacks/exploits/*.sh && \
    chmod +x /attacks/menu.sh && \
    chmod +x /attacks/tools/*.py

CMD ["/bin/bash"]

