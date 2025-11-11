# Password and Hash Tools Guide

Password cracking and hash analysis tools for security testing and password auditing.

## Tools Overview

| Tool | Purpose | Speed |
|------|---------|-------|
| John the Ripper | CPU password cracker | Medium |
| Hashcat | GPU password cracker | Very Fast |
| Hydra | Network login brute forcer | Medium |
| hashid | Hash type identifier | Instant |

## John the Ripper

### Basic Usage

```bash
# Crack password hashes
john hashes.txt

# With specific wordlist
john --wordlist=/usr/share/wordlists/rockyou.txt hashes.txt

# Show cracked passwords
john --show hashes.txt

# Crack with rules
john --wordlist=wordlist.txt --rules hashes.txt
```

### Hash Formats

```bash
# Auto-detect format
john hashes.txt

# Specify format
john --format=raw-md5 hashes.txt
john --format=sha256crypt hashes.txt

# List formats
john --list=formats

# Unix shadow file
sudo john /etc/shadow

# Windows hashes
john --format=NT hashes.txt
```

### Modes

```bash
# Wordlist mode
john --wordlist=words.txt hashes.txt

# Incremental mode (brute force)
john --incremental hashes.txt

# Single crack mode (uses username info)
john --single hashes.txt

# External mode (custom)
john --external=MyMode hashes.txt
```

### Examples

```bash
# MD5 hashes
echo "5f4dcc3b5aa765d61d8327deb882cf99" > hashes.txt
john --format=raw-md5 --wordlist=/usr/share/wordlists/rockyou.txt hashes.txt

# ZIP file password
zip2john file.zip > zip.hash
john zip.hash

# SSH private key
ssh2john id_rsa > ssh.hash
john ssh.hash
```

## Hashcat

### Basic Usage

```bash
# Crack hashes
hashcat -m 0 -a 0 hashes.txt wordlist.txt
# -m 0: MD5
# -a 0: Straight wordlist attack

# With rules
hashcat -m 0 -a 0 hashes.txt wordlist.txt -r rules/best64.rule

# Brute force
hashcat -m 0 -a 3 hashes.txt ?a?a?a?a?a?a
# ?a = all characters
```

### Hash Types (-m)

```bash
# Common hash types
-m 0     # MD5
-m 100   # SHA1
-m 1400  # SHA256
-m 1700  # SHA512
-m 1000  # NTLM
-m 1800  # sha512crypt (Linux)
-m 500   # md5crypt (Linux)
-m 3200  # bcrypt

# List all types
hashcat --help | grep -i "hash"
```

### Attack Modes (-a)

```bash
-a 0    # Straight (wordlist)
-a 1    # Combination
-a 3    # Brute-force
-a 6    # Hybrid wordlist + mask
-a 7    # Hybrid mask + wordlist
```

### Masks

```bash
# Character sets
?l = lowercase (a-z)
?u = uppercase (A-Z)
?d = digits (0-9)
?s = special characters
?a = all characters
?b = all bytes (0x00-0xFF)

# Examples
?d?d?d?d              # 4 digits (0000-9999)
?u?l?l?l?l?l?l?d      # Password1 style
?a?a?a?a?a?a?a?a      # 8 any characters

# Run
hashcat -m 0 -a 3 hashes.txt ?d?d?d?d?d?d
```

### Examples

```bash
# MD5 with wordlist
hashcat -m 0 -a 0 md5.txt /usr/share/wordlists/rockyou.txt

# NTLM with rules
hashcat -m 1000 -a 0 ntlm.txt wordlist.txt -r rules/best64.rule

# WPA2 handshake
hashcat -m 22000 -a 0 capture.hc22000 wordlist.txt

# Incremental brute force
hashcat -m 0 -a 3 hashes.txt --increment --increment-min=1 --increment-max=8 ?a?a?a?a?a?a?a?a

# Show cracked
hashcat -m 0 hashes.txt --show
```

### Performance

```bash
# Benchmark
hashcat -b

# Use specific GPU
hashcat -d 1 -m 0 hashes.txt wordlist.txt

# Optimize
hashcat -m 0 -a 0 hashes.txt wordlist.txt -O
# -O: Enable optimized kernels
```

## Hydra

### Network Service Brute Force

```bash
# SSH
hydra -l username -P passwords.txt ssh://target

# FTP
hydra -l admin -P passwords.txt ftp://target

# HTTP Basic Auth
hydra -l admin -P passwords.txt target http-get /admin

# HTTP POST Form
hydra -l admin -P passwords.txt target http-post-form "/login:username=^USER^&password=^PASS^:F=incorrect"

# RDP
hydra -l administrator -P passwords.txt rdp://target

# SMB
hydra -l admin -P passwords.txt smb://target
```

### Options

```bash
# Multiple usernames
hydra -L users.txt -P passwords.txt ssh://target

# Single password
hydra -L users.txt -p password ssh://target

# Threads
hydra -l admin -P passwords.txt -t 4 ssh://target

# Verbose
hydra -l admin -P passwords.txt -V ssh://target

# Exit on first success
hydra -l admin -P passwords.txt -f ssh://target
```

## hashid

### Identify Hash Types

```bash
# Single hash
hashid '5f4dcc3b5aa765d61d8327deb882cf99'

# From file
hashid hashes.txt

# With hashcat mode
hashid -m '5f4dcc3b5aa765d61d8327deb882cf99'

# Example output:
# Analyzing '5f4dcc3b5aa765d61d8327deb882cf99'
# [+] MD5
# [+] Domain Cached Credentials - MD4(MD4(($pass)).(strtolower($username)))
```

## Cracking Workflow

### 1. Identify Hash

```bash
# Identify hash type
hashid '$2a$10$...'

# Or check hash length
echo -n '5f4dcc3b5aa765d61d8327deb882cf99' | wc -c
# 32 chars = probably MD5 or NTLM
```

### 2. Choose Tool

```bash
# For offline hashes: Hashcat (faster) or John
# For online services: Hydra
```

### 3. Start Cracking

```bash
# Quick wordlist attack
hashcat -m 0 -a 0 hashes.txt /usr/share/wordlists/rockyou.txt

# With rules
hashcat -m 0 -a 0 hashes.txt wordlist.txt -r rules/best64.rule

# If that fails, try more wordlists or brute force
```

### 4. Check Results

```bash
# Hashcat
hashcat -m 0 hashes.txt --show

# John
john --show hashes.txt
```

## Creating Custom Wordlists

### Crunch

```bash
# Install
sudo apt-get install crunch

# Generate wordlist
crunch 6 6 0123456789 -o numbers.txt
# 6 6 = min and max length
# 0123456789 = charset

# Pattern
crunch 8 8 -t pass@@@@ -o wordlist.txt
# @ = lowercase
# , = uppercase
# % = numbers
# ^ = symbols
```

### CeWL (Custom Word List)

```bash
# Spider website and create wordlist
cewl http://example.com -w wordlist.txt

# Minimum word length
cewl http://example.com -m 6 -w wordlist.txt

# Include meta tags
cewl http://example.com --meta -w wordlist.txt
```

## Common Wordlists

```bash
# RockYou (most common)
/usr/share/wordlists/rockyou.txt

# SecLists
git clone https://github.com/danielmiessler/SecLists.git
~/SecLists/Passwords/

# Download rockyou
wget https://github.com/brannondorsey/naive-hashcat/releases/download/data/rockyou.txt
```

## Quick Reference

```bash
# John
john hashes.txt
john --wordlist=words.txt hashes.txt
john --show hashes.txt

# Hashcat
hashcat -m <type> -a 0 hashes.txt wordlist.txt
hashcat -m <type> -a 3 hashes.txt ?a?a?a?a?a?a
hashcat hashes.txt --show

# Hydra
hydra -l user -P pass.txt service://target
hydra -L users.txt -P pass.txt ssh://target

# hashid
hashid 'hash'
```

---

**Remember**: Only crack passwords you're authorized to test!

Next: [Forensics Guide](./11-forensics.md)
