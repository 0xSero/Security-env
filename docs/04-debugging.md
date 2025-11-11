# Debugging and Binary Analysis Tools Guide

Debugging is essential for understanding program behavior, finding vulnerabilities, and developing exploits. This guide covers GDB with pwndbg/GEF, dynamic analysis tools, and common debugging workflows.

## Table of Contents
1. [Tools Overview](#tools-overview)
2. [GDB with pwndbg](#gdb-with-pwndbg)
3. [GEF (GDB Enhanced Features)](#gef)
4. [strace and ltrace](#strace-and-ltrace)
5. [Valgrind](#valgrind)
6. [rr (Record and Replay)](#rr)
7. [Common Workflows](#common-workflows)

## Tools Overview

| Tool | Purpose | Difficulty |
|------|---------|------------|
| GDB + pwndbg | Enhanced debugger for exploitation | Medium |
| GEF | GDB extension for reverse engineering | Medium |
| strace | Trace system calls | Easy |
| ltrace | Trace library calls | Easy |
| Valgrind | Memory debugging and profiling | Medium |
| rr | Deterministic record and replay debugger | Advanced |

## GDB with pwndbg

### Overview
GDB (GNU Debugger) is the standard debugger for Linux. pwndbg is an extension that makes it powerful for exploitation and reverse engineering.

### Launch GDB with pwndbg

```bash
# pwndbg is loaded automatically if installed correctly
gdb ./binary

# With arguments
gdb --args ./binary arg1 arg2

# Attach to running process
gdb -p <pid>

# Quiet mode (no banner)
gdb -q ./binary
```

### Basic GDB Commands

#### Running Programs

```bash
# Start program
run
r

# Run with arguments
run arg1 arg2

# Start and break at main
start

# Continue execution
continue
c

# Step (into functions)
step
s

# Next (over functions)
next
n

# Finish current function
finish

# Until (run until line number)
until 10
```

#### Breakpoints

```bash
# Break at function
break main
b main

# Break at address
break *0x08048000
b *0x08048000

# Break at offset from function
break *main+10

# List breakpoints
info breakpoints
i b

# Delete breakpoint
delete 1

# Delete all breakpoints
delete

# Disable/enable breakpoint
disable 1
enable 1

# Temporary breakpoint (auto-delete after hit)
tbreak main

# Conditional breakpoint
break main if argc > 1
```

#### Examining Memory and Registers

```bash
# Show registers (pwndbg)
registers
regs

# Show specific register
p $rax
print $rax

# Examine memory
x/10x $rsp          # 10 hex words
x/10i $rip          # 10 instructions
x/s 0x08048000      # string
x/10gx $rsp         # 10 giant (8-byte) hex

# x/[count][format][size] address
# format: x(hex), d(decimal), s(string), i(instruction)
# size: b(byte), h(halfword), w(word), g(giant)

# Disassemble
disassemble main
disas main

# Intel syntax
set disassembly-flavor intel

# pwndbg enhanced disassembly
nearpc
context
```

#### Stack and Memory

```bash
# Show stack
stack
telescope $rsp

# Show memory map
vmmap
info proc mappings

# Search memory
search "flag{"
search -t string "/bin/sh"
search -t byte 0x90

# Find ROP gadgets (pwndbg)
rop
rop --grep "pop rdi"
```

#### Process Information

```bash
# Show loaded libraries
info sharedlibrary
info proc mappings

# Show threads
info threads

# Show files
info files

# Show functions
info functions

# Show variables
info variables
info locals
info args
```

### pwndbg-Specific Features

#### Context Display

```bash
# Show context (automatic on each step)
context

# Disable/enable sections
set context-sections "regs disasm code stack backtrace"

# Clear screen
clear
```

#### Heap Analysis

```bash
# Show heap chunks
heap
vis_heap_chunks

# Analyze heap
heap bins
heap arenas
```

#### Exploit Development

```bash
# Generate cyclic pattern
cyclic 200
cyclic -l 0x61616161  # Find offset

# ROPgadget integration
rop --grep "pop rdi"

# Show PLT/GOT
plt
got

# ELF info
elf

# Checksec
checksec
```

#### Memory Operations

```bash
# Search for patterns
search -t string "/bin/sh"
search -t bytes 0x90 0x90

# Dump memory
dump binary memory output.bin 0x08048000 0x08049000

# Hexdump
hexdump $rsp
hexdump $rsp 64
```

### Example: Basic Debugging Session

```bash
# Start GDB
gdb ./vulnerable_program

# Set Intel syntax
set disassembly-flavor intel

# Break at main
break main

# Run
run

# Step through
next
next
step  # Steps into function

# Examine registers
info registers
p $rax

# Examine stack
x/20wx $rsp

# Continue to next breakpoint
continue

# Exit
quit
```

### Example: Finding Buffer Overflow Offset

```bash
# Start GDB
gdb ./vuln

# Generate cyclic pattern
cyclic 200

# Run with pattern
run < <(cyclic 200)

# Program crashes, check $rip or $eip
p $rip

# Find offset
cyclic -l 0x6161616161616167
# Output: 56

# Now you know the offset is 56 bytes
```

### Example: Debugging with Input

```bash
# Run with stdin from file
run < input.txt

# Run with command substitution
run < <(python -c 'print "A"*100')

# With Python 3
run < <(python3 -c 'import sys; sys.stdout.buffer.write(b"A"*100)')

# With environment variables
set env LD_PRELOAD=./lib.so
run
```

### GDB Scripting

```bash
# Create a GDB script (exploit.gdb)
cat > exploit.gdb << 'EOF'
set disassembly-flavor intel
break main
run
continue
info registers
quit
EOF

# Run with script
gdb -x exploit.gdb ./binary
```

### Python Integration (pwndbg)

```python
# In GDB with pwndbg
gdb-peda$ python print(hex(pwndbg.regs.rip))
gdb-peda$ python print(pwndbg.memory.read(pwndbg.regs.rsp, 8))
```

## GEF

### Overview
GEF (GDB Enhanced Features) is another powerful GDB extension, alternative to pwndbg.

### Launch GDB with GEF

```bash
# If installed separately
gdb -x ~/.gdbinit-gef.py ./binary

# Or if set as default
gdb ./binary
```

### GEF-Specific Commands

```bash
# Enhanced context
context

# Checksec
checksec

# Pattern create/search
pattern create 200
pattern search 0x61616161

# ROPgadget
ropper

# Heap analysis
heap chunks
heap bins

# Search memory
grep "/bin/sh"

# Show got/plt
got
plt

# Format string helper
format-string-helper

# Shellcode search
shellcode search x86

# Trace execution
trace-run

# Heap visualization
visual-heap
```

## strace and ltrace

### strace - System Call Tracer

```bash
# Trace system calls
strace ./program

# Trace specific calls
strace -e open,read,write ./program

# Trace file operations
strace -e trace=file ./program

# Trace network operations
strace -e trace=network ./program

# Follow forks
strace -f ./program

# Attach to running process
strace -p <pid>

# Trace with timestamps
strace -t ./program
strace -tt ./program  # Microsecond precision

# Count calls
strace -c ./program

# Output to file
strace -o output.txt ./program

# Verbose output
strace -v ./program

# String size
strace -s 1000 ./program  # Show 1000 chars of strings

# Example: Find config files
strace -e open ./program 2>&1 | grep ".conf"

# Example: Find accessed files
strace -e trace=file ./program 2>&1 | grep -E "open|access"
```

### ltrace - Library Call Tracer

```bash
# Trace library calls
ltrace ./program

# Trace specific functions
ltrace -e malloc,free ./program

# Follow forks
ltrace -f ./program

# Count calls
ltrace -c ./program

# Output to file
ltrace -o output.txt ./program

# Show timestamps
ltrace -t ./program

# Attach to process
ltrace -p <pid>

# Example: Find string functions
ltrace -e strcpy,strcmp,strlen ./program

# Example: Find memory allocations
ltrace -e malloc,calloc,realloc,free ./program
```

### Common Use Cases

```bash
# Find what files a program opens
strace -e open ./program 2>&1 | grep -v ENOENT

# Find network connections
strace -e connect ./program 2>&1

# Find environment variable access
strace -e getenv ./program 2>&1

# Trace child processes
strace -f ./program 2>&1

# Find sensitive data access
ltrace -s 100 ./program 2>&1 | grep -i "password\|key\|secret"
```

## Valgrind

### Overview
Valgrind is a framework for building dynamic analysis tools, primarily used for memory debugging and profiling.

### Memcheck - Memory Error Detector

```bash
# Basic memory check
valgrind ./program

# Detailed leak check
valgrind --leak-check=full ./program

# Show reachable leaks
valgrind --leak-check=full --show-reachable=yes ./program

# Track origins of uninitialized values
valgrind --track-origins=yes ./program

# Verbose output
valgrind -v ./program

# With program arguments
valgrind ./program arg1 arg2

# Log to file
valgrind --log-file=valgrind.log ./program

# Show all errors
valgrind --leak-check=full --show-leak-kinds=all ./program
```

### Example Output

```
==12345== Invalid write of size 4
==12345==    at 0x400567: main (test.c:10)
==12345==  Address 0x5204068 is 0 bytes after a block of size 40 alloc'd

==12345== LEAK SUMMARY:
==12345==    definitely lost: 40 bytes in 1 blocks
==12345==    indirectly lost: 0 bytes in 0 blocks
```

### Callgrind - Call Graph Profiler

```bash
# Profile program
valgrind --tool=callgrind ./program

# Visualize with kcachegrind
kcachegrind callgrind.out.12345

# Or callgrind_annotate
callgrind_annotate callgrind.out.12345
```

### Massif - Heap Profiler

```bash
# Profile heap usage
valgrind --tool=massif ./program

# Visualize
ms_print massif.out.12345
```

## rr

### Overview
rr is a record and replay debugger. It records program execution and allows you to replay it deterministically.

### Basic Usage

```bash
# Record execution
rr record ./program

# Replay (opens GDB)
rr replay

# In replay:
# - Use all normal GDB commands
# - Reverse execution commands:
reverse-continue    # Run backwards
rc
reverse-step        # Step backwards
rs
reverse-next        # Next backwards
rn

# Restart replay
run

# Record with arguments
rr record ./program arg1 arg2
```

### Advanced Features

```bash
# Record with input
rr record ./program < input.txt

# Replay specific recording
rr replay latest
rr replay trace_dir/

# Checkpoint and restore
checkpoint
# Later:
restart <checkpoint-id>

# Find when variable changed
watch variable
reverse-continue  # Find previous change
```

### Example: Debugging a Crash

```bash
# Record the crash
rr record ./buggy_program

# Replay
rr replay

# In GDB:
continue  # Let it crash

# Go back to before crash
reverse-continue

# Step forward carefully
next
next
# Find exact crash location
```

## Common Workflows

### Workflow 1: Analyzing Unknown Binary

```bash
# 1. Check security features
checksec ./binary

# 2. Run with strace to understand behavior
strace -e trace=file ./binary 2>&1 | less

# 3. Debug with GDB
gdb ./binary
break main
run
# Analyze behavior

# 4. Check for memory issues
valgrind ./binary
```

### Workflow 2: Finding Buffer Overflow

```bash
# 1. Run program normally
./vulnerable

# 2. Test with long input
python -c 'print "A"*1000' | ./vulnerable

# 3. Crashes? Debug with GDB
gdb ./vulnerable
run < <(python -c 'print "A"*1000')

# 4. Find offset with cyclic pattern
cyclic 1000
run < <(cyclic 1000)
# Crash: check $rip
cyclic -l <value>

# 5. Verify offset
python -c 'print "A"*offset + "BBBBBBBB"' | ./vulnerable
# $rip should be 0x4242424242424242
```

### Workflow 3: Reversing Authentication

```bash
# 1. Run with ltrace to see string comparisons
ltrace ./password_checker 2>&1 | tee ltrace.log

# 2. Look for strcmp, strncmp, memcmp
grep -E "strcmp|strncmp|memcmp" ltrace.log

# 3. Debug with GDB
gdb ./password_checker
break strcmp
run
# When breaks, examine arguments
x/s $rdi  # First argument
x/s $rsi  # Second argument

# 4. Find correct password
continue
# Repeat until you see the comparison
```

### Workflow 4: Analyzing Heap Exploitation

```bash
# 1. Debug with pwndbg
gdb ./heap_vuln

# 2. Break before heap operations
break malloc
break free

# 3. Run and analyze heap state
run
heap
vis_heap_chunks

# 4. Continue and check after operations
continue
heap bins
# Look for corruption
```

### Workflow 5: Using rr for Complex Bugs

```bash
# 1. Record the execution
rr record ./complex_program

# 2. Replay
rr replay

# 3. In replay session
break interesting_function
continue

# 4. Found the bug area? Go back
reverse-continue

# 5. Step forward carefully
next
step
# Examine state at each step
info locals
info registers
```

## Tips and Tricks

### 1. GDB Customization

```bash
# Create ~/.gdbinit
cat > ~/.gdbinit << 'EOF'
set disassembly-flavor intel
set pagination off
set follow-fork-mode child

# Pretty printing
set print pretty on
set print array on

# History
set history save on
set history filename ~/.gdb_history
EOF
```

### 2. Useful GDB Commands

```bash
# Define custom command
define hook-stop
  info registers
  x/10i $rip
end

# Save breakpoints
save breakpoints bp.txt
# Load breakpoints
source bp.txt

# Run shell command
shell ls -la

# Examine return value
finish
p $rax
```

### 3. Finding Interesting Strings

```bash
# In GDB
grep "/bin/sh"
search "/bin/sh"

# With strace
strace -e read,write -s 1000 ./program 2>&1 | grep "flag"
```

### 4. Bypassing ASLR for Testing

```bash
# Disable ASLR
echo 0 | sudo tee /proc/sys/kernel/randomize_va_space

# Re-enable
echo 2 | sudo tee /proc/sys/kernel/randomize_va_space

# Or in GDB
set disable-randomization on
```

### 5. Debugging Stripped Binaries

```bash
# Find main through entry point
info files  # Get entry point
break *<entry_point>
run
# Step through until you find __libc_start_main call
# First argument is usually main
```

### 6. Debugging with Core Dumps

```bash
# Enable core dumps
ulimit -c unlimited

# Run program (it crashes and creates core)
./program

# Analyze core dump
gdb ./program core

# In GDB:
where  # Show backtrace
info registers
```

## Quick Reference

### GDB Commands

```bash
# Execution
run, start, continue, next, step, finish, until

# Breakpoints
break, delete, disable, enable, info breakpoints

# Memory
x, print, dump, hexdump

# Info
info registers, info functions, info variables
vmmap, stack, heap

# Search
search, grep, find

# pwndbg specific
cyclic, rop, checksec, vmmap, telescope
```

### strace Filters

```bash
-e trace=file        # File operations
-e trace=process     # Process management
-e trace=network     # Network operations
-e trace=signal      # Signal handling
-e trace=ipc         # IPC
-e open,read,write   # Specific calls
```

### Valgrind Tools

```bash
--tool=memcheck      # Memory errors (default)
--tool=callgrind     # Profiling
--tool=massif        # Heap profiling
--tool=helgrind      # Thread errors
```

---

Next: [Exploitation Guide](./06-exploitation.md)
