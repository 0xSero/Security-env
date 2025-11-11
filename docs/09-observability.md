# Observability and System Monitoring Guide

Observability tools help monitor and analyze system behavior, useful for incident response and malware analysis.

## Tools Overview

| Tool | Purpose |
|------|---------|
| osquery | SQL-powered OS monitoring |
| sysdig | System call monitoring |
| bpftrace | Dynamic tracing with eBPF |

## osquery

### Interactive Mode

```bash
# Start interactive shell
osqueryi

# Query running processes
SELECT pid, name, path, cmdline FROM processes;

# Find listening ports
SELECT * FROM listening_ports;

# Check users
SELECT * FROM users;

# Find SUID binaries
SELECT * FROM suid_bin;

# Network connections
SELECT * FROM process_open_sockets;

# Installed packages
SELECT * FROM deb_packages;  # Debian/Ubuntu
SELECT * FROM rpm_packages;  # RedHat/CentOS
```

### Useful Queries

```sql
-- Find processes with network connections
SELECT DISTINCT p.name, p.path, pos.remote_address, pos.remote_port
FROM processes p
JOIN process_open_sockets pos ON p.pid = pos.pid
WHERE pos.remote_port != 0;

-- Find recently modified files
SELECT * FROM file
WHERE path LIKE '/etc/%'
AND mtime > (SELECT unix_time FROM time) - 3600;

-- Suspicious processes
SELECT pid, name, path, cmdline
FROM processes
WHERE on_disk = 0;  -- Process binary deleted

-- Check for persistence
SELECT * FROM crontab;
SELECT * FROM startup_items;
```

### Daemon Mode

```bash
# Create config
cat > osquery.conf << 'EOF'
{
  "schedule": {
    "network_connections": {
      "query": "SELECT * FROM process_open_sockets;",
      "interval": 60
    }
  }
}
EOF

# Run daemon
sudo osqueryd --config_path=osquery.conf
```

## sysdig

### Basic Usage

```bash
# Capture system events
sudo sysdig

# Save to file
sudo sysdig -w capture.scap

# Read from file
sysdig -r capture.scap

# Filter by process
sudo sysdig proc.name=sshd

# Filter by network
sudo sysdig fd.type=ipv4

# Combine filters
sudo sysdig "proc.name=nginx and evt.type=accept"
```

### Useful Filters

```bash
# See file opens
sudo sysdig evt.type=open

# See network connections
sudo sysdig -A -c echo_fds fd.type=ipv4

# Monitor specific process
sudo sysdig proc.name=malware

# See all commands executed
sudo sysdig -p "%proc.name %proc.args" evt.type=execve

# Spy on bash
sudo sysdig -A -c spy_users
```

### Chisels (Built-in Scripts)

```bash
# List chisels
sysdig -cl

# Top processes by network
sudo sysdig -c topprocs_net

# Top files by I/O
sudo sysdig -c topfiles_bytes

# Monitor HTTP
sudo sysdig -c httplog

# Spy on terminal
sudo sysdig -c spy_users
```

## bpftrace

### One-Liners

```bash
# Trace file opens
sudo bpftrace -e 'tracepoint:syscalls:sys_enter_openat { printf("%s %s\n", comm, str(args->filename)); }'

# Count system calls
sudo bpftrace -e 'tracepoint:raw_syscalls:sys_enter { @[args->id] = count(); }'

# Trace TCP connections
sudo bpftrace -e 'kprobe:tcp_connect { printf("Connection by %s\n", comm); }'

# Read latency
sudo bpftrace -e 'kprobe:vfs_read { @start[tid] = nsecs; } kretprobe:vfs_read /@start[tid]/ { @ns = hist(nsecs - @start[tid]); delete(@start[tid]); }'
```

### Scripts

```bash
# Save to file
cat > trace_exec.bt << 'EOF'
#!/usr/bin/env bpftrace

tracepoint:syscalls:sys_enter_execve
{
    printf("%-10s %-6d %s\n", comm, pid, str(args->filename));
}
EOF

# Run script
sudo bpftrace trace_exec.bt
```

## Incident Response Workflow

```bash
# 1. Check running processes
osqueryi "SELECT * FROM processes WHERE on_disk = 0;"

# 2. Check network connections
sudo sysdig -c netstat

# 3. Monitor suspicious process
sudo sysdig proc.name=suspicious

# 4. Trace system calls
sudo strace -p <pid>

# 5. Check persistence
osqueryi "SELECT * FROM crontab; SELECT * FROM startup_items;"
```

## Quick Reference

```bash
# osquery
osqueryi                           # Interactive mode
SELECT * FROM processes;           # Query processes

# sysdig
sudo sysdig                        # Live capture
sudo sysdig proc.name=nginx        # Filter by process
sudo sysdig -c topprocs_cpu        # Top CPU processes

# bpftrace
sudo bpftrace -l                   # List probes
sudo bpftrace -e 'kprobe:...'      # One-liner
```

---

Next: [Password Tools Guide](./10-password-tools.md)
