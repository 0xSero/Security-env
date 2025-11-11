# Containers and Sandboxing Guide

Containers and sandboxing tools help isolate potentially malicious code and create reproducible testing environments.

## Tools Overview

| Tool | Type | Use Case |
|------|------|----------|
| Docker | Container platform | Application isolation, testing environments |
| Podman | Daemonless containers | Rootless containers, Docker alternative |
| Firejail | Sandbox | Quick sandboxing of applications |

## Docker

### Basic Commands

```bash
# Search for images
docker search ubuntu

# Pull image
docker pull ubuntu:latest

# List images
docker images

# Run container
docker run -it ubuntu bash

# Run in background
docker run -d --name mycontainer ubuntu sleep infinity

# List running containers
docker ps

# List all containers
docker ps -a

# Stop container
docker stop mycontainer

# Remove container
docker rm mycontainer

# Remove image
docker rmi ubuntu
```

### Security Testing with Docker

```bash
# Run isolated analysis environment
docker run -it --rm -v $(pwd):/work ubuntu bash
# --rm: remove container on exit
# -v: mount current directory to /work

# Run vulnerable web app for testing
docker run -d -p 8080:80 vulnerables/web-dvwa

# Run Kali Linux tools
docker run -it --rm kalilinux/kali-rolling bash
```

### Creating Custom Images

```dockerfile
# Dockerfile
FROM ubuntu:20.04

RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    gdb \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /work
```

```bash
# Build image
docker build -t myimage .

# Run
docker run -it myimage
```

## Podman

### Basic Usage

```bash
# Same commands as Docker
podman run -it ubuntu bash
podman ps
podman images

# Rootless containers (no sudo needed)
podman run --rm -it alpine sh

# Generate systemd unit
podman generate systemd mycontainer > mycontainer.service
```

## Firejail

### Quick Sandboxing

```bash
# Run application in sandbox
firejail firefox

# No network access
firejail --net=none ./suspicious_binary

# Read-only home directory
firejail --read-only=~ ./program

# Custom profile
firejail --profile=custom.profile ./program

# Whitelist only specific directories
firejail --whitelist=~/Downloads ./program
```

### Security Profiles

```bash
# Create custom profile
cat > myapp.profile << 'EOF'
# Disable network
net none

# Whitelist specific directories
whitelist ~/workspace

# Blacklist sensitive areas
blacklist ~/.ssh
blacklist ~/.gnupg

# No new privileges
nonewprivs

# Seccomp filter
seccomp
EOF

# Use profile
firejail --profile=myapp.profile ./myapp
```

## Malware Analysis Environment

### Safe Analysis Container

```bash
# Create Dockerfile for analysis
cat > Dockerfile.analysis << 'EOF'
FROM ubuntu:20.04

RUN apt-get update && apt-get install -y \
    python3 python3-pip \
    gdb radare2 \
    strings file \
    strace ltrace \
    && rm -rf /var/lib/apt/lists/*

# Isolated network
RUN echo "net.ipv4.ip_forward=0" >> /etc/sysctl.conf

WORKDIR /malware
EOF

# Build
docker build -f Dockerfile.analysis -t analysis-env .

# Run (network isolated)
docker run -it --rm --network none \
    -v $(pwd)/samples:/malware \
    analysis-env bash
```

### Inside Analysis Container

```bash
# Safe to analyze malware
strings suspicious.exe
radare2 -A suspicious.exe

# No network access, can't communicate out
```

## Testing Environments

### Web Application Testing

```bash
# DVWA
docker run -d -p 8080:80 vulnerables/web-dvwa

# OWASP Juice Shop
docker run -d -p 3000:3000 bkimminich/juice-shop

# WebGoat
docker run -d -p 8081:8080 webgoat/goatandwolf
```

### CTF Environment

```bash
# Pwntools container
docker run -it --rm \
    -v $(pwd):/ctf \
    pwntools/pwntools bash

# Inside container
python3
>>> from pwn import *
```

## Quick Reference

```bash
# Docker
docker run -it ubuntu               # Interactive container
docker run -d nginx                 # Background container
docker exec -it container bash      # Execute in running container
docker-compose up                   # Start multi-container app

# Podman
podman run --rm -it alpine          # Rootless container
podman pod create --name mypod      # Create pod

# Firejail
firejail --net=none program         # No network
firejail --private program          # Private /home
firejail --noprofile program        # No restrictions
```

---

Next: [Observability Guide](./09-observability.md)
