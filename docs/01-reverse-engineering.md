# Reverse Engineering Tools Guide

Reverse engineering is the process of analyzing software to understand its design, functionality, and behavior. This guide covers the essential tools for binary analysis, disassembly, and decompilation.

## Table of Contents
1. [Tools Overview](#tools-overview)
2. [Ghidra](#ghidra)
3. [radare2](#radare2)
4. [Cutter](#cutter)
5. [Binary Utilities](#binary-utilities)
6. [Common Workflows](#common-workflows)
7. [Tips and Tricks](#tips-and-tricks)

## Tools Overview

| Tool | Purpose | Difficulty | GUI/CLI |
|------|---------|------------|---------|
| Ghidra | Full-featured reverse engineering suite | Medium | GUI |
| radare2 | Advanced RE framework | Advanced | CLI |
| Cutter | GUI for radare2 | Medium | GUI |
| binwalk | Firmware analysis and extraction | Easy | CLI |
| objdump | Disassembler for object files | Medium | CLI |
| readelf | Display ELF file information | Easy | CLI |
| strings | Extract printable strings | Easy | CLI |
| nm | List symbols from object files | Easy | CLI |

## Ghidra

### Overview
Ghidra is a software reverse engineering framework developed by the NSA. It's one of the most powerful free RE tools available.

### Launch Ghidra

```bash
ghidra
# or
cd tools/reverse-engineering/ghidra && ./ghidraRun
```

### Basic Workflow

#### 1. Create a New Project
```
File → New Project → Non-Shared Project
Choose location and name
```

#### 2. Import Binary
```
File → Import File
Select your binary
Ghidra will auto-detect format (ELF, PE, Mach-O, etc.)
```

#### 3. Analyze Binary
```
Analysis → Auto Analyze
Check desired analyzers (usually default is fine)
Click "Analyze"
```

#### 4. Navigate the Interface

**Main Windows:**
- **Program Trees**: File structure and memory map
- **Listing**: Disassembly view
- **Decompiler**: C-like pseudocode (right-click function → Decompile)
- **Symbol Tree**: Functions, labels, and symbols
- **Data Type Manager**: Structures and types

### Key Features

#### Decompiler
```
Right-click on a function → Decompile Function
Or press Ctrl+E
```

The decompiler produces C-like pseudocode, making analysis much easier.

#### Cross-References (XREFs)
```
Right-click on function/data → References → Show References to
Or select and press Ctrl+Shift+F
```

Find where functions/data are used throughout the binary.

#### Patching
```
Right-click → Patch Instruction
Modify assembly instructions
Export modified binary: File → Export Program
```

#### Scripting
Ghidra supports Python and Java scripting:
```
Window → Script Manager
Create new script or use existing ones
```

### Example: Analyzing a Binary

```bash
# Get a sample binary (example)
cp /bin/ls sample_binary

# Launch Ghidra and:
# 1. Create new project
# 2. Import sample_binary
# 3. Double-click to open CodeBrowser
# 4. Analyze (Yes when prompted)
# 5. Navigate to 'main' function in Symbol Tree
# 6. View decompiled code
```

### Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| G | Go to address/symbol |
| L | Rename label/function |
| ; | Add comment |
| Ctrl+E | Decompile function |
| Ctrl+Shift+F | Find references |
| Ctrl+Alt+G | Find next |
| D | Disassemble |
| F | Create function |

## radare2

### Overview
radare2 (r2) is a powerful command-line reverse engineering framework with scripting capabilities.

### Basic Usage

```bash
# Analyze binary
r2 -A binary_file

# Open without analysis (faster)
r2 binary_file
```

### Essential Commands

#### Analysis
```bash
# Analyze all
aa

# Analyze all functions (more thorough)
aaa

# Analyze all and auto-name functions
aaaa

# Show analysis info
afl              # List functions
afi              # Function info
```

#### Navigation
```bash
# Seek (navigate) to address
s main           # Seek to main
s 0x08048000     # Seek to address

# Print
pdf              # Print disassembly of function
pdf @ main       # Print main function
px 100           # Print 100 bytes in hexadecimal
ps @ str.hello   # Print string
```

#### Information Gathering
```bash
# Binary info
i               # File info
ie              # Entry points
il              # Libraries
is              # Symbols
iz              # Strings in data section
izz             # Search for strings in whole binary

# Functions
afl             # List all functions
afl~main        # Filter for 'main'
```

#### Visual Mode
```bash
# Enter visual mode
V

# In visual mode:
p/P             # Cycle print modes
V               # Enter visual panel mode
:               # Enter command
q               # Quit visual mode
```

#### Cross-References
```bash
# Find references to current address
axt

# Find references from current address
axf
```

#### Debugging
```bash
# Open in debug mode
r2 -d binary_file

# Debug commands
db 0x08048000   # Set breakpoint
dc              # Continue
ds              # Step
dr              # Show registers
```

### Example: Basic Analysis

```bash
# Analyze a binary
r2 -A /bin/ls

# List functions
afl

# Disassemble main
pdf @ main

# Find strings
izz

# Find references to a string
axt @ str.some_string

# Exit
q
```

### radare2 Scripting

Create r2 scripts for automation:

```bash
# Save to script.r2
cat > analyze.r2 << 'EOF'
aaa
afl
pdf @ main
EOF

# Run script
r2 -i analyze.r2 binary_file
```

### r2pipe - Python Integration

```python
import r2pipe

# Open binary
r2 = r2pipe.open("/bin/ls")

# Analyze
r2.cmd("aaa")

# Get functions
functions = r2.cmdj("aflj")  # 'j' suffix returns JSON

for func in functions:
    print(f"Function: {func['name']} at {hex(func['offset'])}")

# Close
r2.quit()
```

## Cutter

### Overview
Cutter is a Qt-based GUI for radare2, providing a more user-friendly interface.

### Launch
```bash
cutter
```

### Features
- Graph view of functions (control flow graphs)
- Built-in decompiler
- Hex editor
- Debug mode
- Plugin system

### Basic Workflow
1. Open binary: File → Open
2. Wait for analysis (or configure in Analysis options)
3. Navigate to functions in sidebar
4. View disassembly and graph
5. Use Decompiler for pseudocode

## Binary Utilities

### strings - Extract Printable Strings

```bash
# Basic usage
strings binary_file

# Show offset of strings
strings -t x binary_file

# Minimum string length (default 4)
strings -n 10 binary_file

# Search for specific strings
strings binary_file | grep -i password
```

### file - Identify File Type

```bash
# Identify file
file binary_file

# Detailed output
file -i binary_file  # MIME type
```

### readelf - ELF File Analysis

```bash
# Show ELF header
readelf -h binary_file

# Show program headers
readelf -l binary_file

# Show section headers
readelf -S binary_file

# Show symbols
readelf -s binary_file

# Show dynamic section
readelf -d binary_file

# Show relocations
readelf -r binary_file

# Show all
readelf -a binary_file
```

### objdump - Object File Disassembler

```bash
# Disassemble all sections
objdump -d binary_file

# Disassemble with source (if available)
objdump -S binary_file

# Show headers
objdump -x binary_file

# Show all headers and disassembly
objdump -D binary_file

# Intel syntax
objdump -M intel -d binary_file

# Specific section
objdump -d -j .text binary_file
```

### nm - Symbol Lister

```bash
# List all symbols
nm binary_file

# Show only defined symbols
nm -g binary_file

# Demangle C++ names
nm -C binary_file

# Show dynamic symbols
nm -D binary_file
```

### hexdump / xxd - Hex Viewer

```bash
# Canonical hex+ASCII display
hexdump -C binary_file | less

# xxd (more readable)
xxd binary_file | less

# Show first 256 bytes
xxd -l 256 binary_file

# Create hex dump and reverse it
xxd binary_file > binary.hex
xxd -r binary.hex > binary_restored
```

### binwalk - Firmware Analysis

```bash
# Scan for embedded files
binwalk firmware.bin

# Extract embedded files
binwalk -e firmware.bin

# Extract with matryoshka mode (recursive)
binwalk -Me firmware.bin

# Signature scan
binwalk --signature firmware.bin

# Entropy analysis (find encrypted/compressed sections)
binwalk -E firmware.bin
```

## Common Workflows

### Workflow 1: Quick Binary Analysis

```bash
# 1. Identify file type
file binary

# 2. Check if stripped
nm binary 2>&1 | grep -q "no symbols" && echo "Stripped" || echo "Not stripped"

# 3. Extract strings
strings binary > strings.txt

# 4. Check for interesting strings
grep -iE "password|key|secret|flag|admin" strings.txt

# 5. View ELF header and sections
readelf -h binary
readelf -S binary

# 6. Quick disassembly of entry point
objdump -d binary | less
```

### Workflow 2: Function Analysis with Ghidra

```
1. Import binary into Ghidra
2. Auto-analyze
3. Locate main function (or entry point)
4. Decompile main
5. Follow function calls
6. Identify interesting functions
7. Analyze data references
8. Document findings with comments
```

### Workflow 3: Finding Vulnerabilities

```bash
# 1. Check security features
checksec binary  # (from pwntools)

# 2. Find dangerous functions
objdump -d binary | grep -E "call.*<(strcpy|gets|sprintf)@plt>"

# 3. Analyze in Ghidra
# - Look for buffer operations
# - Check bounds checking
# - Find format string uses
# - Identify command injection points

# 4. Dynamic analysis with GDB (see debugging guide)
```

### Workflow 4: Firmware Analysis

```bash
# 1. Identify firmware type
file firmware.bin
binwalk firmware.bin

# 2. Extract filesystem
binwalk -Me firmware.bin

# 3. Analyze extracted files
cd _firmware.bin.extracted
find . -type f -executable

# 4. Look for configuration files
find . -name "*.conf" -o -name "*.cfg"

# 5. Search for hardcoded credentials
grep -r -iE "password|passwd|pwd" .

# 6. Analyze interesting binaries with Ghidra/r2
```

## Tips and Tricks

### 1. Finding main in Stripped Binaries

```bash
# Method 1: Entry point often calls __libc_start_main with main as arg
readelf -h binary | grep Entry
r2 -A binary
# Look for call to __libc_start_main, first argument is main
```

### 2. Decompiler Tips

- Rename variables (L in Ghidra) for clarity
- Add comments (; in Ghidra) to document understanding
- Define structures for complex data
- Use cross-references to trace data flow

### 3. Comparing Binaries

```bash
# Use radiff2
radiff2 binary1 binary2

# Or in r2
r2 -A binary1
# Then in r2:
o binary2
c  # Compare
```

### 4. Patching Binaries

**With radare2:**
```bash
r2 -w binary  # Open in write mode
s address     # Seek to address
wa nop        # Write assembly (nop instruction)
# or
wx 90         # Write hex (90 = nop)
```

**With Ghidra:**
- Right-click instruction → Patch Instruction
- File → Export Program

### 5. Automated Analysis

```python
# Example: Extract all function names with r2pipe
import r2pipe

r2 = r2pipe.open("binary")
r2.cmd("aaa")
funcs = r2.cmdj("aflj")

for f in funcs:
    print(f"{f['name']}: {f['size']} bytes")
```

### 6. Analyzing Obfuscated Code

- Use emulation: r2's ESIL or Ghidra's emulator
- Dynamic analysis (see debugging guide)
- De-obfuscation scripts
- Patience!

## Learning Resources

### Tutorials
- [Ghidra CheatSheet](https://ghidra-sre.org/)
- [radare2 book](https://book.rada.re/)
- [Reverse Engineering for Beginners](https://beginners.re/)

### Practice
- [Crackmes.one](https://crackmes.one/) - Practice reversing
- [reverse.kr](http://reversing.kr/) - Reversing challenges
- [pwnable.kr](http://pwnable.kr/) - Binary exploitation

### Videos
- [LiveOverflow](https://www.youtube.com/c/LiveOverflow) - Reverse engineering and exploitation
- [John Hammond](https://www.youtube.com/c/JohnHammond010) - CTF walkthroughs

## Quick Reference

### Common File Types
- **ELF**: Linux executables
- **PE**: Windows executables (.exe, .dll)
- **Mach-O**: macOS executables

### Common Architectures
- **x86**: 32-bit Intel/AMD
- **x86_64 (amd64)**: 64-bit Intel/AMD
- **ARM**: Mobile devices, embedded systems
- **MIPS**: Routers, embedded systems

### Security Protections
- **NX/DEP**: Non-executable stack
- **ASLR**: Address space layout randomization
- **PIE**: Position independent executable
- **Stack Canaries**: Buffer overflow protection
- **RELRO**: Relocation read-only
- **Stripped**: Debug symbols removed

---

Next: [Network Analysis Guide](./02-network-analysis.md)
