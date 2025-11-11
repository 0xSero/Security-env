# Fuzzing Tools Guide

Fuzzing is an automated software testing technique that provides invalid, unexpected, or random data as inputs to a program to find bugs and vulnerabilities.

## Tools Overview

| Tool | Type | Best For |
|------|------|----------|
| AFL++ | Coverage-guided | General purpose fuzzing |
| honggfuzz | Multi-process | Fast, parallel fuzzing |
| radamsa | Mutation | Simple test case generation |

## AFL++ (American Fuzzy Lop)

### Basic Workflow

```bash
# 1. Compile target with AFL instrumentation
afl-gcc -o program program.c
# Or for C++
afl-g++ -o program program.cpp

# 2. Create input directory with sample inputs
mkdir input
echo "test" > input/sample1.txt

# 3. Create output directory
mkdir output

# 4. Start fuzzing
afl-fuzz -i input -o output -- ./program @@
# @@ is replaced with input filename
```

### Advanced Features

```bash
# Use dictionaries for better mutations
afl-fuzz -i input -o output -x dict.txt -- ./program @@

# Parallel fuzzing (multiple cores)
# Master instance
afl-fuzz -i input -o output -M master -- ./program @@

# Secondary instances (in other terminals)
afl-fuzz -i input -o output -S slave1 -- ./program @@
afl-fuzz -i input -o output -S slave2 -- ./program @@

# Resume fuzzing
afl-fuzz -i - -o output -- ./program @@

# Check results
ls output/crashes/     # Crash-inducing inputs
ls output/hangs/       # Hang-inducing inputs
```

### Example: Fuzzing a File Parser

```c
// vulnerable.c
#include <stdio.h>
#include <string.h>

int main(int argc, char **argv) {
    if (argc < 2) return 1;

    FILE *f = fopen(argv[1], "r");
    char buf[64];

    // Vulnerable: no size check!
    fscanf(f, "%s", buf);

    fclose(f);
    return 0;
}
```

```bash
# Compile with AFL
afl-gcc -o vulnerable vulnerable.c

# Create inputs
mkdir input
echo "test" > input/test.txt

# Fuzz
afl-fuzz -i input -o output -- ./vulnerable @@

# After crashes found
./vulnerable output/crashes/id:000000*
# Should crash!
```

## honggfuzz

### Basic Usage

```bash
# Simple fuzzing
honggfuzz -f input_dir -- ./program ___FILE___

# With persistent mode (faster)
honggfuzz -f input_dir -n 4 -- ./program

# Network fuzzing
honggfuzz -f input_dir --socket_fuzzer -- ./server_program
```

### Example

```bash
# Create input corpus
mkdir corpus
echo "test" > corpus/test.txt

# Fuzz
honggfuzz -f corpus -F 100000 -- ./vulnerable ___FILE___

# Options:
# -F: max fuzz iterations
# -n: number of threads
# ___FILE___: replaced with input filename
```

## radamsa

### Basic Usage

```bash
# Generate mutated data
echo "test data" | radamsa

# Multiple mutations
echo "test data" | radamsa -n 10

# From file
radamsa file.txt -n 100 -o output-%n.txt

# Seed for reproducibility
echo "test" | radamsa -s 12345
```

### Example: Fuzzing Script

```bash
#!/bin/bash

# Generate 1000 fuzzed inputs
for i in $(seq 1 1000); do
    radamsa original.txt > fuzzed/input_$i.txt

    # Test program
    timeout 1 ./program fuzzed/input_$i.txt

    # Check exit code
    if [ $? -eq 139 ]; then
        echo "Crash found: input_$i.txt"
        cp fuzzed/input_$i.txt crashes/
    fi
done
```

## Fuzzing Workflow

### 1. Prepare Target

```bash
# Enable core dumps
ulimit -c unlimited

# Compile with sanitizers
gcc -fsanitize=address -g -o program program.c

# Or with AFL
afl-gcc -fsanitize=address -g -o program program.c
```

### 2. Create Corpus

```bash
# Collect valid inputs
mkdir corpus
cp /path/to/valid/inputs/* corpus/

# Minimize corpus
afl-cmin -i corpus -o corpus_min -- ./program @@
```

### 3. Fuzz

```bash
# Start fuzzing
afl-fuzz -i corpus_min -o findings -- ./program @@
```

### 4. Triage Crashes

```bash
# Minimize crashing input
afl-tmin -i findings/crashes/id:000000 -o min_crash -- ./program @@

# Analyze with GDB
gdb ./program
run min_crash
backtrace
```

## Tips and Tricks

### Performance Optimization

```bash
# Disable CPU frequency scaling
echo performance | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor

# Use RAM disk for better performance
mkdir /tmp/ramdisk
sudo mount -t tmpfs -o size=512M tmpfs /tmp/ramdisk
afl-fuzz -i input -o /tmp/ramdisk/output -- ./program @@
```

### Effective Corpus

```bash
# Start with valid inputs
# - Sample files
# - Protocol examples
# - Test cases

# Use dictionaries for known formats
# AFL comes with dictionaries in /usr/share/afl/dictionaries/
afl-fuzz -i input -o output -x /usr/share/afl/dictionaries/xml.dict -- ./xmlparser @@
```

### Monitoring

```bash
# Watch AFL status
watch -n 1 afl-whatsup output/

# Check coverage
# Higher coverage = better fuzzing
```

## Quick Reference

```bash
# AFL++
afl-gcc program.c -o program
afl-fuzz -i input -o output -- ./program @@

# honggfuzz
honggfuzz -f input -- ./program ___FILE___

# radamsa
radamsa file.txt -n 100 -o output-%n.txt
```

---

Next: [Containers Guide](./07-containers.md)
