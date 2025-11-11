# Digital Forensics Tools Guide

Digital forensics tools for analyzing disk images, memory dumps, and recovering deleted data.

## Tools Overview

| Tool | Purpose |
|------|---------|
| Volatility | Memory forensics |
| Sleuthkit/Autopsy | Disk image analysis |
| foremost | File carving |
| testdisk | Data recovery |

## Volatility 3

### Memory Analysis

```bash
# List available plugins
vol -h

# Identify OS profile
vol -f memory.dump windows.info
vol -f memory.dump linux.info

# List processes
vol -f memory.dump windows.pslist
vol -f memory.dump linux.pslist

# Process tree
vol -f memory.dump windows.pstree

# Network connections
vol -f memory.dump windows.netscan
vol -f memory.dump linux.netstat

# Command line
vol -f memory.dump windows.cmdline

# DLL list
vol -f memory.dump windows.dlllist --pid 1234

# Dump process
vol -f memory.dump windows.memmap --pid 1234 --dump

# Registry hives
vol -f memory.dump windows.registry.hivelist
```

### Malware Analysis

```bash
# Detect injected code
vol -f memory.dump windows.malfind

# Scan for suspicious processes
vol -f memory.dump windows.psxview

# Check hooks
vol -f memory.dump windows.ssdt

# Extract processes
vol -f memory.dump windows.dumpfiles --pid 1234
```

### Example Workflow

```bash
# 1. Identify OS
vol -f memory.dmp windows.info

# 2. List processes
vol -f memory.dmp windows.pslist > processes.txt

# 3. Check network
vol -f memory.dmp windows.netscan > network.txt

# 4. Look for malware
vol -f memory.dmp windows.malfind > malfind.txt

# 5. Dump suspicious process
vol -f memory.dmp windows.memmap --pid <pid> --dump
```

## Sleuthkit/Autopsy

### Sleuthkit (Command Line)

```bash
# Image information
mmls disk.img

# File system information
fsstat -o <offset> disk.img

# List files
fls -o <offset> disk.img

# List specific directory
fls -o <offset> disk.img <inode>

# Display file content
icat -o <offset> disk.img <inode>

# Timeline
fls -r -m / -o <offset> disk.img > timeline.body
mactime -b timeline.body > timeline.csv

# File metadata
istat -o <offset> disk.img <inode>
```

### Example Analysis

```bash
# 1. Find partitions
mmls disk.img
# Note the offset (e.g., 2048)

# 2. List root directory
fls -o 2048 disk.img

# 3. Navigate to directory
fls -o 2048 disk.img 123

# 4. Extract file
icat -o 2048 disk.img 456 > extracted_file

# 5. Search for files
fls -r -o 2048 disk.img | grep "\.txt"
```

### Autopsy (GUI)

```bash
# Launch Autopsy
autopsy

# Then:
# 1. Create new case
# 2. Add data source (disk image)
# 3. Wait for ingestion
# 4. Browse file system, view timeline, search
```

## foremost

### File Carving

```bash
# Carve all file types
foremost -i disk.img -o output/

# Specific file types
foremost -t jpg,png,pdf -i disk.img -o output/

# From memory dump
foremost -i memory.dmp -o carved/

# Check results
ls -lh output/
```

### Configuration

```bash
# Edit config for custom signatures
sudo nano /etc/foremost.conf

# Add custom signature
# Format: extension  case  size  header  footer
png     y       10000000    \x89\x50\x4e\x47    \x49\x45\x4e\x44

# Use custom config
foremost -c custom.conf -i disk.img -o output/
```

## testdisk

### Data Recovery

```bash
# Launch testdisk
testdisk disk.img

# Interactive menu:
# 1. Select disk
# 2. Analyze partition table
# 3. Quick Search for partitions
# 4. If found, Write partition table
# 5. Or use Advanced menu to recover files
```

### PhotoRec (File Recovery)

```bash
# Launch photorec
photorec disk.img

# Interactive:
# 1. Select partition
# 2. Select file system type
# 3. Choose output directory
# 4. Wait for recovery
```

## Common Forensics Workflow

### 1. Acquire Image

```bash
# Create disk image
sudo dd if=/dev/sda of=disk.img bs=4M status=progress

# With verification
sudo dc3dd if=/dev/sda of=disk.img hash=md5 log=acquisition.log

# Calculate hash
md5sum disk.img > disk.img.md5
sha256sum disk.img > disk.img.sha256
```

### 2. Analysis

```bash
# Examine partitions
mmls disk.img

# Mount read-only (if needed)
sudo mount -o ro,loop,offset=$((2048*512)) disk.img /mnt/analysis

# Create timeline
fls -r -m / -o 2048 disk.img > timeline.body
mactime -b timeline.body > timeline.csv

# Search for files
fls -r -o 2048 disk.img | grep -i "password"

# Extract files of interest
icat -o 2048 disk.img <inode> > extracted_file
```

### 3. Memory Analysis

```bash
# Capture memory (if live system)
# sudo apt-get install lime-forensics-dkms
# Then use LiME or similar tool

# Analyze dump
vol -f memory.dmp windows.info
vol -f memory.dmp windows.pslist
vol -f memory.dmp windows.netscan
vol -f memory.dmp windows.malfind
```

### 4. File Carving

```bash
# Recover deleted files
foremost -i disk.img -o carved/

# Or use photorec
photorec disk.img
```

### 5. Reporting

```bash
# Document findings
cat > report.md << 'EOF'
# Forensics Report

## Case Information
- Date: 2025-01-15
- Analyst: [Name]
- Evidence: disk.img

## Findings
1. Deleted file recovered: document.pdf (MD5: abc123...)
2. Suspicious process found in memory: malware.exe
3. Network connection to 192.168.1.100:4444

## Timeline
- 2025-01-14 10:00: File created
- 2025-01-14 10:30: File deleted
- 2025-01-14 11:00: Suspicious network activity

## Conclusion
[Analysis conclusion]
EOF
```

## Additional Tools

### strings

```bash
# Extract strings from binary
strings disk.img > strings.txt

# Grep for interesting patterns
strings disk.img | grep -i "password"
strings memory.dmp | grep -E "http://|https://"

# Unicode strings
strings -e l disk.img  # 16-bit little-endian
strings -e b disk.img  # 16-bit big-endian
```

### binwalk

```bash
# Analyze firmware/binary for embedded files
binwalk firmware.bin

# Extract embedded files
binwalk -e firmware.bin

# Entropy analysis (find encrypted sections)
binwalk -E firmware.bin
```

### exiftool

```bash
# View image metadata
exiftool image.jpg

# Remove metadata
exiftool -all= image.jpg

# Search for GPS data
exiftool -GPS* *.jpg
```

## Quick Reference

```bash
# Volatility
vol -f memory.dmp windows.pslist
vol -f memory.dmp windows.netscan

# Sleuthkit
mmls disk.img
fls -o <offset> disk.img
icat -o <offset> disk.img <inode> > file

# foremost
foremost -i disk.img -o output/

# testdisk
testdisk disk.img

# dd
sudo dd if=/dev/sda of=disk.img bs=4M status=progress
```

---

**Remember**: Maintain chain of custody and document everything!

Next: [Wireless Tools Guide](./12-wireless-tools.md)
