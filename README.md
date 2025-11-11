# Security Research Environment

A comprehensive, professional-grade security research and penetration testing environment for Linux. This setup includes everything you need for reverse engineering, network analysis, web security testing, exploitation, forensics, and more.

## 🚀 Quick Start

```bash
# Run the installation script
chmod +x install-security-tools.sh
./install-security-tools.sh

# After installation, load the environment
source setup-env.sh

# Add to your shell for automatic loading (optional)
echo "source $(pwd)/setup-env.sh" >> ~/.bashrc
```

**For detailed quick start guide**: See [docs/QUICK-START.md](docs/QUICK-START.md)

## 📚 What's Included

This environment includes 12 major categories of security tools:

### 1. 🔍 Reverse Engineering
- **Ghidra** - NSA's powerful reverse engineering suite
- **radare2** - Advanced command-line RE framework
- **Cutter** - GUI for radare2
- **binwalk** - Firmware analysis and extraction
- Binary utilities (objdump, readelf, strings, etc.)

[📖 Full Guide](docs/01-reverse-engineering.md)

### 2. 🌐 Network Analysis
- **Wireshark/tshark** - Network protocol analyzer
- **nmap** - Network discovery and security auditing
- **tcpdump** - Packet capture
- **masscan** - Fast port scanner
- **netcat/socat** - Network utilities

[📖 Full Guide](docs/02-network-analysis.md)

### 3. 🕸️ Web Security Testing
- **OWASP ZAP** - Web application security scanner
- **Burp Suite Community** - Web testing suite
- **sqlmap** - SQL injection automation
- **gobuster/ffuf** - Directory/file enumeration
- **nikto** - Web server scanner

[📖 Full Guide](docs/03-web-security.md)

### 4. 🐛 Debugging & Binary Analysis
- **GDB with pwndbg** - Enhanced debugger for exploitation
- **GEF** - GDB Enhanced Features
- **strace/ltrace** - System and library call tracers
- **Valgrind** - Memory debugging and profiling
- **rr** - Record and replay debugger

[📖 Full Guide](docs/04-debugging.md)

### 5. 🔨 Fuzzing
- **AFL++** - Coverage-guided fuzzer
- **honggfuzz** - Security-oriented fuzzer
- **radamsa** - General-purpose fuzzer

[📖 Full Guide](docs/05-fuzzing.md)

### 6. 💥 Exploitation
- **Metasploit Framework** - Exploitation framework
- **pwntools** - CTF and exploit development
- **ROPgadget/ropper** - ROP chain building
- **one_gadget** - Find one-shot gadgets

[📖 Full Guide](docs/06-exploitation.md)

### 7. 📦 Containers & Sandboxing
- **Docker** - Container platform
- **Podman** - Daemonless container engine
- **Firejail** - Linux sandbox program

[📖 Full Guide](docs/07-containers.md)

### 8. 🐍 Python Security Libraries
- **pwntools** - CTF framework
- **scapy** - Packet manipulation
- **impacket** - Network protocols
- **requests** - HTTP library
- **cryptography** - Crypto operations

[📖 Full Guide](docs/08-python-tools.md)

### 9. 👁️ Observability
- **osquery** - SQL-powered OS monitoring
- **sysdig** - System call monitoring
- **bpftrace** - Dynamic tracing with eBPF

[📖 Full Guide](docs/09-observability.md)

### 10. 🔐 Password & Hash Tools
- **John the Ripper** - Password cracker
- **Hashcat** - GPU-accelerated password recovery
- **Hydra** - Network login brute forcer
- **hashid** - Hash identifier

[📖 Full Guide](docs/10-password-tools.md)

### 11. 🔬 Forensics
- **Volatility** - Memory forensics framework
- **Sleuthkit/Autopsy** - Disk image analysis
- **foremost** - File carving
- **testdisk** - Data recovery

[📖 Full Guide](docs/11-forensics.md)

### 12. 📡 Wireless Security
- **aircrack-ng** - WiFi security auditing suite
- **reaver** - WPS attack tool
- **kismet** - Wireless network detector

[📖 Full Guide](docs/12-wireless-tools.md)

## 📖 Documentation

### Complete Documentation
- **[Main Documentation](docs/README.md)** - Comprehensive guide to all tools
- **[Quick Start Guide](docs/QUICK-START.md)** - Get started in minutes
- **[Category Guides](docs/)** - Detailed guides for each tool category

### Directory Structure

```
Security-env/
├── README.md                      # This file
├── install-security-tools.sh      # Main installation script
├── setup-env.sh                   # Environment setup script
├── tools/                         # All security tools
│   ├── reverse-engineering/
│   ├── network-analysis/
│   ├── web-security/
│   ├── binary-analysis/
│   ├── fuzzing/
│   ├── exploitation/
│   ├── containers/
│   ├── scripting/                 # Python virtual environment
│   ├── observability/
│   ├── password-tools/
│   ├── forensics/
│   └── wireless/
├── configs/                       # Configuration files
│   ├── proxychains.conf
│   └── .tmux.conf
└── docs/                          # Documentation
    ├── README.md                  # Main documentation
    ├── QUICK-START.md             # Quick start guide
    └── [12 detailed guides]
```

## 🎯 Installation Options

When you run the installation script, you'll have three options:

1. **Full Installation** (Recommended)
   - All 12 categories of tools
   - ~5-10 GB disk space
   - 30-60 minutes installation time

2. **Custom Installation**
   - Choose specific categories
   - Variable disk space and time

3. **Quick Start**
   - Essential tools only
   - ~1-2 GB disk space
   - 10-15 minutes installation time

## 🔧 Usage

### Load Environment

```bash
# Load security research environment
source setup-env.sh
```

### Available Commands

```bash
sec-python    # Activate Python security environment
ghidra        # Launch Ghidra reverse engineering suite
r2            # Launch radare2
tmux          # tmux with security research config
```

### Python Environment

```bash
# Activate Python security tools
sec-python

# Now you have access to:
# - pwntools
# - scapy
# - requests
# - impacket
# - cryptography
# and more...
```

## 🎓 Learning Resources

### Practice Platforms
- [HackTheBox](https://www.hackthebox.eu/) - Penetration testing labs
- [TryHackMe](https://tryhackme.com/) - Guided cybersecurity training
- [OverTheWire](https://overthewire.org/wargames/) - Wargames for learning
- [PentesterLab](https://pentesterlab.com/) - Web penetration testing

### Vulnerable Applications (Local)
```bash
# DVWA (Damn Vulnerable Web Application)
docker run -d -p 8080:80 vulnerables/web-dvwa

# OWASP Juice Shop
docker run -d -p 3000:3000 bkimminich/juice-shop

# WebGoat
docker run -d -p 8081:8080 webgoat/goatandwolf
```

## ⚖️ Legal and Ethical Considerations

### ⚠️ IMPORTANT: Legal Usage

This toolkit contains powerful security testing and analysis tools. **You are responsible for ensuring your use complies with all applicable laws and regulations.**

### Authorized Use Only

✅ **DO** use these tools:
- On systems you own
- On systems you have explicit written permission to test
- In authorized penetration testing engagements
- For educational purposes in controlled environments
- For security research with proper authorization
- In CTF (Capture The Flag) competitions

### Prohibited Activities

❌ **DO NOT** use these tools for:
- Unauthorized access to computer systems
- Disruption of services (DoS/DDoS attacks)
- Data theft or destruction
- Any illegal activities

### Best Practices

1. **Get Permission** - Always obtain written authorization before testing
2. **Define Scope** - Clearly define what systems and tests are in scope
3. **Handle Data Carefully** - Respect privacy and handle sensitive data appropriately
4. **Report Responsibly** - Follow responsible disclosure practices
5. **Stay Current** - Keep up with legal and ethical standards in your jurisdiction

## 🛠️ Maintenance

### Update Tools

```bash
# Update system packages
sudo apt-get update && sudo apt-get upgrade

# Update radare2
cd tools/reverse-engineering/radare2 && git pull && sys/install.sh

# Update Python packages
sec-python
pip install --upgrade pip
pip install --upgrade pwntools scapy requests
```

### Add Custom Tools

```bash
# Add your own tools to the appropriate category directory
cd tools/<category>/
git clone <tool-repo>
cd <tool>
# Install according to tool's instructions
```

## 🐛 Troubleshooting

### Permission Denied

```bash
# Make sure you're in the correct groups
groups

# Should include: docker, wireshark
# If not, logout and login again, or run:
newgrp docker
newgrp wireshark
```

### Tool Not Found

```bash
# Load environment
source setup-env.sh

# Check if installed
which <tool-name>

# Re-run installer if needed
./install-security-tools.sh
```

### Python Import Errors

```bash
# Activate virtual environment
sec-python

# Verify
which python3
# Should show: .../sec-venv/bin/python3

# Reinstall package if needed
pip install --force-reinstall <package-name>
```

## 🤝 Contributing

This is your personal security research environment! Feel free to:
- Add your own tools
- Customize configurations
- Create your own scripts
- Share your improvements

## 📝 Notes

- **Beginner Friendly**: Comprehensive documentation for each tool
- **Professional Grade**: Industry-standard tools used by security researchers
- **Free and Open Source**: All tools are FOSS with no license restrictions
- **Regularly Updated**: Tools are actively maintained by their communities
- **Modular Design**: Install only what you need

## 📞 Getting Help

### Documentation
All tools have detailed documentation in the `docs/` directory. Start with:
- [docs/README.md](docs/README.md) - Main documentation
- [docs/QUICK-START.md](docs/QUICK-START.md) - Quick start guide

### Tool-Specific Help
```bash
# Most tools have built-in help
<tool-name> --help
man <tool-name>

# GDB help
gdb
(gdb) help
```

### Online Resources
- Tool GitHub repositories
- Security Stack Exchange: [security.stackexchange.com](https://security.stackexchange.com/)
- Individual tool documentation

## 📜 License

This setup script and documentation are provided as-is for educational purposes. Individual tools have their own licenses - please review them before use.

---

## 🔒 Remember: Stay Legal and Ethical!

These are powerful tools. Use them responsibly, legally, and ethically. Always get permission before testing systems you don't own. Happy learning and stay curious! 🎓

---

**Created**: 2025-11-11
**Version**: 1.0
**Maintained by**: Security Researchers, for Security Researchers

For detailed documentation, see: [docs/README.md](docs/README.md)
For quick start, see: [docs/QUICK-START.md](docs/QUICK-START.md)
