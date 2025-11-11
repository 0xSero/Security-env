# Quick Start Guide

Get up and running with your security research environment in minutes!

## Installation

### Step 1: Run the Installer

```bash
cd ~/Security-env

# Make the script executable
chmod +x install-security-tools.sh

# Run installation
./install-security-tools.sh
```

### Step 2: Choose Installation Type

When prompted, select:
- **Option 1**: Full installation (recommended for complete environment)
- **Option 2**: Custom installation (choose specific tool categories)
- **Option 3**: Quick start (essential tools only - fastest option)

**Recommendation for beginners**: Start with Option 3 (Quick start), then add more tools as needed.

### Step 3: Wait for Installation

Depending on your choice:
- Quick start: ~10-15 minutes
- Full installation: ~30-60 minutes

Grab a coffee while tools are being installed!

### Step 4: Post-Installation Setup

```bash
# Logout and login again to apply group memberships
# Or run:
newgrp docker
newgrp wireshark

# Load the security environment
source setup-env.sh

# Add to .bashrc for automatic loading (optional)
echo "source ~/Security-env/setup-env.sh" >> ~/.bashrc
```

## Verify Installation

```bash
# Check key tools
radare2 -v
nmap --version
python3 --version

# Activate Python security environment
sec-python
python3 -c "import pwn; print(pwn.__version__)"
```

## Your First Security Tasks

### 1. Reverse Engineering: Analyze a Binary

```bash
# Use a system binary as practice
cp /bin/ls test_binary

# Quick analysis with radare2
r2 -A test_binary
afl          # List functions
pdf @ main   # Disassemble main
q            # Quit

# Or use Ghidra (GUI)
ghidra
# Then: File → Import → test_binary
```

### 2. Network Scanning: Discover Your Network

```bash
# Find devices on your network (replace with your subnet)
sudo nmap -sn 192.168.1.0/24

# Scan a single host
nmap localhost

# Detailed scan
sudo nmap -sV -sC localhost
```

### 3. Web Testing: Practice on a Test Site

```bash
# Install a vulnerable app for practice
docker run -d -p 8080:80 vulnerables/web-dvwa

# Scan it with nikto
nikto -h http://localhost:8080

# Or open in browser and use ZAP proxy
zap
# Configure browser proxy: 127.0.0.1:8080
```

### 4. Binary Debugging: Find a Buffer Overflow

```bash
# Create a vulnerable program
cat > vuln.c << 'EOF'
#include <stdio.h>
#include <string.h>

void win() {
    printf("You win!\n");
}

void vuln() {
    char buffer[64];
    gets(buffer);
}

int main() {
    vuln();
    return 0;
}
EOF

# Compile without protections
gcc -fno-stack-protector -z execstack -no-pie vuln.c -o vuln

# Debug with GDB
gdb ./vuln
break vuln
run
# Type some input
next
quit

# Try to overflow
python3 -c 'print("A"*100)' | ./vuln
```

### 5. Python Exploit: Write Your First Script

```bash
# Activate Python environment
sec-python

# Create exploit script
cat > exploit.py << 'EOF'
#!/usr/bin/env python3
from pwn import *

# Context
context.arch = 'amd64'
context.log_level = 'info'

# Start process
p = process('./vuln')

# Create payload
offset = 72  # Buffer size + saved RBP
win_addr = 0x401136  # Address of win() function (check with: objdump -d vuln | grep win)

payload = flat([
    b'A' * offset,
    win_addr
])

# Send payload
p.sendline(payload)

# Interact
p.interactive()
EOF

chmod +x exploit.py
# python3 exploit.py
```

## Essential Commands Reference

### General

```bash
# Load environment
source ~/Security-env/setup-env.sh

# Activate Python security tools
sec-python

# Launch Ghidra
ghidra

# Check tool installation
which <tool-name>
```

### Reverse Engineering

```bash
# radare2
r2 -A binary        # Analyze binary
afl                 # List functions
pdf @ main          # Disassemble main

# Ghidra
ghidra             # Launch GUI

# Quick binary info
file binary
strings binary
readelf -h binary
```

### Network Analysis

```bash
# nmap
nmap target                    # Basic scan
sudo nmap -sS -sV target      # SYN scan with version detection

# Wireshark
wireshark                     # Launch GUI
tshark -i eth0                # Capture on eth0

# tcpdump
sudo tcpdump -i eth0          # Capture packets
sudo tcpdump -r file.pcap     # Read capture file
```

### Web Security

```bash
# OWASP ZAP
zap                           # Launch ZAP

# Directory enumeration
gobuster dir -u http://target -w wordlist.txt

# SQL injection
sqlmap -u "http://target?id=1"

# Web scanner
nikto -h http://target
```

### Debugging

```bash
# GDB with pwndbg
gdb ./binary
break main
run
next / step
info registers

# System call tracing
strace ./binary

# Memory debugging
valgrind ./binary
```

### Python Exploitation

```python
# In Python (after: sec-python)
from pwn import *

p = process('./binary')      # Start process
p.sendline(b'data')          # Send data
data = p.recvline()          # Receive data
p.interactive()              # Interactive mode
```

## Practice Environments

### Legal Practice Sites

1. **HackTheBox**: https://www.hackthebox.eu/
   - Virtual machines for penetration testing

2. **TryHackMe**: https://tryhackme.com/
   - Guided cybersecurity training

3. **OverTheWire**: https://overthewire.org/wargames/
   - War games for learning security

4. **PentesterLab**: https://pentesterlab.com/
   - Web penetration testing exercises

### Local Vulnerable Applications

```bash
# Damn Vulnerable Web Application (DVWA)
docker run -d -p 8080:80 vulnerables/web-dvwa

# OWASP Juice Shop
docker run -d -p 3000:3000 bkimminich/juice-shop

# WebGoat
docker run -d -p 8081:8080 webgoat/goatandwolf
```

## Common Issues

### Permission Denied

```bash
# Make sure you're in the right groups
groups

# Should include: docker, wireshark
# If not, logout/login or:
newgrp docker
newgrp wireshark
```

### Tool Not Found

```bash
# Load environment
source ~/Security-env/setup-env.sh

# Check if installed
which tool-name

# Re-run installer if needed
./install-security-tools.sh
```

### Python Import Errors

```bash
# Make sure virtual environment is activated
sec-python

# Verify
which python3
# Should show: .../sec-venv/bin/python3

# Reinstall package if needed
pip install --force-reinstall package-name
```

## Next Steps

1. **Read the full documentation**: Check `docs/README.md`

2. **Try each category**: Explore the 12 tool categories
   - docs/01-reverse-engineering.md
   - docs/02-network-analysis.md
   - docs/03-web-security.md
   - etc.

3. **Join CTF competitions**: Practice on HackTheBox, TryHackMe

4. **Build your own tools**: Use Python with pwntools, scapy, requests

5. **Stay ethical**: Always get permission before testing!

## Getting Help

### Built-in Help

```bash
# Most tools have help
tool-name --help
man tool-name

# GDB help
gdb
(gdb) help
(gdb) help breakpoints
```

### Documentation

```bash
# View docs
cd ~/Security-env/docs
ls -la
cat README.md
```

### Online Resources

- Tool GitHub repositories
- Security Stack Exchange
- Tool-specific documentation

## Remember: Stay Legal and Ethical!

- ✅ Only test systems you own or have written permission to test
- ✅ Use practice labs and CTF platforms
- ✅ Learn and understand before using tools
- ❌ Never attack systems without authorization
- ❌ Don't use tools for illegal activities

---

**Happy learning! 🔒**

For detailed documentation, see: [docs/README.md](./README.md)
