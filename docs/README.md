# Security Research Environment - Complete Guide

Welcome to your comprehensive security research, reverse engineering, and penetration testing environment! This guide will help you understand and use all the tools available in this setup.

## Table of Contents

1. [Quick Start](#quick-start)
2. [Tool Categories](#tool-categories)
3. [Installation](#installation)
4. [Environment Setup](#environment-setup)
5. [Documentation Index](#documentation-index)
6. [Best Practices](#best-practices)
7. [Legal and Ethical Considerations](#legal-and-ethical-considerations)

## Quick Start

### Installation

```bash
# Make the installation script executable
chmod +x install-security-tools.sh

# Run the installer
./install-security-tools.sh
```

Choose your installation option:
- **Option 1**: Full installation (all tools) - ~5-10 GB, 30-60 minutes
- **Option 2**: Custom installation (select specific categories)
- **Option 3**: Quick start (essential tools only) - ~1-2 GB, 10-15 minutes

### Post-Installation Setup

```bash
# Logout and login again, or run:
newgrp docker
newgrp wireshark

# Load the security environment
source setup-env.sh

# Add to your ~/.bashrc for automatic loading
echo "source $(pwd)/setup-env.sh" >> ~/.bashrc
```

### Verify Installation

```bash
# Check some key tools
radare2 -v
nmap --version
gdb --version
python3 --version

# Activate Python security environment
sec-python
python3 -c "import pwn; print(pwn.__version__)"
```

## Tool Categories

This environment includes 12 major categories of security tools:

### 1. Reverse Engineering
- **Ghidra**: NSA's software reverse engineering suite
- **radare2**: Advanced command-line reverse engineering framework
- **Cutter**: GUI for radare2
- **binwalk**: Firmware analysis and extraction
- **Binary utilities**: objdump, readelf, nm, strings

📖 [Reverse Engineering Guide](./01-reverse-engineering.md)

### 2. Network Analysis
- **Wireshark**: Network protocol analyzer
- **nmap**: Network discovery and security auditing
- **tcpdump**: Command-line packet analyzer
- **masscan**: Fast port scanner
- **Netcat/Socat**: Network utilities

📖 [Network Analysis Guide](./02-network-analysis.md)

### 3. Web Security Testing
- **OWASP ZAP**: Web application security scanner
- **Burp Suite**: Web vulnerability scanner (manual install)
- **sqlmap**: Automatic SQL injection tool
- **gobuster/ffuf**: Directory and file brute forcing
- **nikto**: Web server scanner

📖 [Web Security Guide](./03-web-security.md)

### 4. Debugging & Binary Analysis
- **GDB with pwndbg**: Enhanced debugger for exploitation
- **GEF**: GDB Enhanced Features
- **strace/ltrace**: System and library call tracers
- **Valgrind**: Memory debugging and profiling
- **rr**: Record and replay debugger

📖 [Debugging Guide](./04-debugging.md)

### 5. Fuzzing
- **AFL++**: American Fuzzy Lop fuzzer
- **honggfuzz**: Security-oriented fuzzer
- **radamsa**: General-purpose test case fuzzer

📖 [Fuzzing Guide](./05-fuzzing.md)

### 6. Exploitation
- **Metasploit Framework**: Exploitation framework
- **pwntools**: CTF and exploit development framework
- **ROPgadget**: ROP chain building
- **one_gadget**: Find one-shot gadgets

📖 [Exploitation Guide](./06-exploitation.md)

### 7. Containers & Sandboxing
- **Docker**: Container platform
- **Podman**: Daemonless container engine
- **Firejail**: Linux sandbox program

📖 [Containers Guide](./07-containers.md)

### 8. Python Security Libraries
- **pwntools**: CTF framework and exploit development
- **scapy**: Packet manipulation
- **impacket**: Network protocol implementations
- **requests**: HTTP library
- **cryptography**: Cryptographic recipes

📖 [Python Tools Guide](./08-python-tools.md)

### 9. Observability
- **osquery**: SQL-powered operating system monitoring
- **sysdig**: System exploration and troubleshooting
- **bpftrace**: High-level tracing language

📖 [Observability Guide](./09-observability.md)

### 10. Password & Hash Tools
- **John the Ripper**: Password cracker
- **Hashcat**: Advanced password recovery
- **Hydra**: Network login bracker
- **hashid**: Hash identifier

📖 [Password Tools Guide](./10-password-tools.md)

### 11. Forensics
- **Volatility**: Memory forensics framework
- **Sleuthkit/Autopsy**: Disk image analysis
- **foremost**: File carving tool
- **testdisk**: Data recovery

📖 [Forensics Guide](./11-forensics.md)

### 12. Wireless Security
- **aircrack-ng**: WiFi security auditing suite
- **reaver**: WPS attack tool
- **kismet**: Wireless network detector

📖 [Wireless Tools Guide](./12-wireless-tools.md)

## Environment Setup

### Directory Structure

```
Security-env/
├── install-security-tools.sh    # Main installation script
├── setup-env.sh                  # Environment configuration
├── tools/                        # All security tools
│   ├── reverse-engineering/
│   ├── network-analysis/
│   ├── web-security/
│   ├── binary-analysis/
│   ├── fuzzing/
│   ├── exploitation/
│   ├── containers/
│   ├── scripting/
│   ├── observability/
│   ├── password-tools/
│   ├── forensics/
│   ├── wireless/
│   └── utilities/
├── configs/                      # Configuration files
│   ├── proxychains.conf
│   └── .tmux.conf
└── docs/                         # Documentation
    └── [12 detailed guides]
```

### Custom Aliases

After sourcing `setup-env.sh`, you'll have these aliases:

```bash
sec-python    # Activate Python security environment
ghidra        # Launch Ghidra
r2            # Launch radare2
tmux          # tmux with security research config
```

### Python Virtual Environment

All Python security libraries are installed in an isolated virtual environment:

```bash
# Activate the environment
sec-python
# or manually:
source tools/scripting/sec-venv/bin/activate

# Now you can use all the security libraries
python3
>>> import pwn
>>> from scapy.all import *
```

## Documentation Index

Each category has a detailed guide with:
- Tool descriptions and use cases
- Installation verification
- Basic and advanced usage examples
- Common workflows
- Tips and tricks
- Further resources

| Category | Guide | Quick Reference |
|----------|-------|-----------------|
| Reverse Engineering | [01-reverse-engineering.md](./01-reverse-engineering.md) | Ghidra, radare2, binwalk |
| Network Analysis | [02-network-analysis.md](./02-network-analysis.md) | Wireshark, nmap, tcpdump |
| Web Security | [03-web-security.md](./03-web-security.md) | ZAP, sqlmap, gobuster |
| Debugging | [04-debugging.md](./04-debugging.md) | GDB+pwndbg, strace, valgrind |
| Fuzzing | [05-fuzzing.md](./05-fuzzing.md) | AFL++, honggfuzz, radamsa |
| Exploitation | [06-exploitation.md](./06-exploitation.md) | Metasploit, pwntools, ROPgadget |
| Containers | [07-containers.md](./07-containers.md) | Docker, Podman, Firejail |
| Python Tools | [08-python-tools.md](./08-python-tools.md) | pwntools, scapy, impacket |
| Observability | [09-observability.md](./09-observability.md) | osquery, sysdig, bpftrace |
| Password Tools | [10-password-tools.md](./10-password-tools.md) | John, Hashcat, Hydra |
| Forensics | [11-forensics.md](./11-forensics.md) | Volatility, Sleuthkit, foremost |
| Wireless | [12-wireless-tools.md](./12-wireless-tools.md) | aircrack-ng, reaver, kismet |

## Best Practices

### 1. Working with Isolated Environments

Always use containers or VMs when analyzing potentially malicious code:

```bash
# Use Docker for isolation
docker run -it --rm -v $(pwd):/work ubuntu:latest

# Use Firejail for sandboxing
firejail --noprofile --net=none ./suspicious_binary
```

### 2. Network Testing Safety

- Always get written permission before testing networks
- Use isolated lab environments when possible
- Configure firewalls to prevent accidental scanning

### 3. Tool Updates

Keep your tools updated:

```bash
# Update system packages
sudo apt-get update && sudo apt-get upgrade

# Update radare2
cd tools/reverse-engineering/radare2 && git pull && sys/install.sh

# Update Python packages
sec-python
pip install --upgrade pip pwntools scapy
```

### 4. Documentation and Note-Taking

Use tools like:
- **tmux**: Multiple terminal panes for parallel work
- **Jupyter notebooks**: Document Python-based analysis
- **CherryTree/Joplin**: Structured note-taking

### 5. Backup and Version Control

```bash
# Initialize git for your work
git init
git add .
git commit -m "Initial setup"

# Create a .gitignore to exclude binaries and sensitive data
cat > .gitignore << EOF
*.bin
*.exe
*.dump
*.pcap
passwords.txt
EOF
```

## Legal and Ethical Considerations

### ⚠️ IMPORTANT: Legal Usage

This toolkit contains powerful security testing and analysis tools. **You are responsible for ensuring your use of these tools complies with all applicable laws and regulations.**

### Authorized Use Only

Only use these tools:
- On systems you own
- On systems you have explicit written permission to test
- In authorized penetration testing engagements
- For educational purposes in controlled environments
- For security research with proper authorization
- In CTF (Capture The Flag) competitions

### Prohibited Activities

**DO NOT** use these tools for:
- Unauthorized access to computer systems
- Disruption of services (DoS/DDoS attacks)
- Data theft or destruction
- Any illegal activities

### Ethical Guidelines

1. **Get Permission**: Always obtain written authorization before testing
2. **Define Scope**: Clearly define what systems and tests are in scope
3. **Handle Data Carefully**: Respect privacy and handle sensitive data appropriately
4. **Report Responsibly**: Follow responsible disclosure practices
5. **Stay Current**: Keep up with legal and ethical standards in your jurisdiction

### Resources

- [OWASP Code of Ethics](https://owasp.org/www-community/Ethics)
- [EC-Council Code of Ethics](https://www.eccouncil.org/code-of-ethics/)
- [ISC2 Code of Ethics](https://www.isc2.org/Ethics)

## Troubleshooting

### Common Issues

**Permission denied errors**:
```bash
# Make sure you're in the correct groups
groups
# Should include: docker, wireshark

# If not, logout and login again, or:
newgrp docker
newgrp wireshark
```

**Tool not found**:
```bash
# Source the environment
source setup-env.sh

# Check if installed
which <tool-name>

# Re-run specific installation
./install-security-tools.sh
```

**Python import errors**:
```bash
# Make sure virtual environment is activated
sec-python

# Reinstall package
pip install --force-reinstall <package-name>
```

## Additional Resources

### Learning Platforms
- [HackTheBox](https://www.hackthebox.eu/) - Penetration testing labs
- [TryHackMe](https://tryhackme.com/) - Guided cybersecurity training
- [PentesterLab](https://pentesterlab.com/) - Web penetration testing
- [OverTheWire](https://overthewire.org/wargames/) - Wargames for learning

### Books
- "The Hacker Playbook 3" by Peter Kim
- "Practical Malware Analysis" by Michael Sikorski
- "The Web Application Hacker's Handbook" by Dafydd Stuttard
- "Hacking: The Art of Exploitation" by Jon Erickson

### Online Resources
- [GTFOBins](https://gtfobins.github.io/) - Unix binaries exploitation
- [PayloadsAllTheThings](https://github.com/swisskyrepo/PayloadsAllTheThings) - Useful payloads
- [Exploit-DB](https://www.exploit-db.com/) - Exploits database
- [CWE](https://cwe.mitre.org/) - Common Weakness Enumeration

## Support and Community

### Getting Help
- Tool documentation: `man <tool-name>` or `<tool-name> --help`
- Search existing issues on tool GitHub repositories
- Security Stack Exchange: [security.stackexchange.com](https://security.stackexchange.com/)

### Contributing
Found an issue or want to add more tools? Contributions are welcome!

## License

This setup script and documentation are provided as-is for educational purposes. Individual tools have their own licenses - please review them before use.

---

**Happy learning and stay ethical! 🔒**

Last updated: 2025-11-11
