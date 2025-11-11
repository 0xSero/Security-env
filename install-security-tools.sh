#!/bin/bash

##############################################################################
# Security Research Environment Setup Script
# A comprehensive installation script for security research, reverse
# engineering, penetration testing, and analysis tools
##############################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLS_DIR="$SCRIPT_DIR/tools"
CONFIGS_DIR="$SCRIPT_DIR/configs"

# Log functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
check_root() {
    if [[ $EUID -eq 0 ]]; then
        log_error "This script should NOT be run as root (except for system package installation)"
        log_info "The script will use sudo when needed"
        exit 1
    fi
}

# Update system
update_system() {
    log_info "Updating system packages..."
    sudo apt-get update
    log_success "System updated"
}

# Install base dependencies
install_base_dependencies() {
    log_info "Installing base dependencies..."
    sudo apt-get install -y \
        build-essential \
        git \
        wget \
        curl \
        vim \
        python3 \
        python3-pip \
        python3-dev \
        python3-venv \
        cmake \
        pkg-config \
        libssl-dev \
        libffi-dev \
        libpcap-dev \
        libsqlite3-dev \
        libreadline-dev \
        libbz2-dev \
        zlib1g-dev \
        unzip \
        p7zip-full \
        jq \
        htop \
        tmux \
        screen \
        tree \
        net-tools \
        ca-certificates \
        gnupg \
        lsb-release

    log_success "Base dependencies installed"
}

# Install reverse engineering tools
install_reverse_engineering_tools() {
    log_info "Installing reverse engineering tools..."

    # radare2
    log_info "Installing radare2..."
    if ! command -v radare2 &> /dev/null; then
        git clone https://github.com/radareorg/radare2 "$TOOLS_DIR/reverse-engineering/radare2"
        cd "$TOOLS_DIR/reverse-engineering/radare2"
        sys/install.sh
        cd "$SCRIPT_DIR"
        log_success "radare2 installed"
    else
        log_warning "radare2 already installed"
    fi

    # Cutter (radare2 GUI)
    log_info "Installing Cutter..."
    if ! command -v cutter &> /dev/null; then
        wget -O /tmp/cutter.AppImage https://github.com/rizinorg/cutter/releases/latest/download/Cutter-v2.3.4-Linux-x86_64.AppImage 2>/dev/null || true
        if [ -f /tmp/cutter.AppImage ]; then
            chmod +x /tmp/cutter.AppImage
            sudo mv /tmp/cutter.AppImage /usr/local/bin/cutter
            log_success "Cutter installed"
        else
            log_warning "Could not download Cutter, skipping..."
        fi
    else
        log_warning "Cutter already installed"
    fi

    # Ghidra
    log_info "Installing Ghidra..."
    if [ ! -d "$TOOLS_DIR/reverse-engineering/ghidra" ]; then
        # Install Java if needed
        sudo apt-get install -y openjdk-17-jdk

        # Download and extract Ghidra
        GHIDRA_VERSION="11.2.1"
        GHIDRA_DATE="20241105"
        wget -O /tmp/ghidra.zip "https://github.com/NationalSecurityAgency/ghidra/releases/download/Ghidra_${GHIDRA_VERSION}_build/ghidra_${GHIDRA_VERSION}_PUBLIC_${GHIDRA_DATE}.zip" 2>/dev/null || true

        if [ -f /tmp/ghidra.zip ]; then
            unzip -q /tmp/ghidra.zip -d "$TOOLS_DIR/reverse-engineering/"
            mv "$TOOLS_DIR/reverse-engineering/ghidra_"* "$TOOLS_DIR/reverse-engineering/ghidra" 2>/dev/null || true
            rm /tmp/ghidra.zip

            # Create wrapper script
            cat > "$TOOLS_DIR/reverse-engineering/ghidra.sh" << 'EOF'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$SCRIPT_DIR/ghidra/ghidraRun"
EOF
            chmod +x "$TOOLS_DIR/reverse-engineering/ghidra.sh"
            sudo ln -sf "$TOOLS_DIR/reverse-engineering/ghidra.sh" /usr/local/bin/ghidra
            log_success "Ghidra installed"
        else
            log_warning "Could not download Ghidra, skipping..."
        fi
    else
        log_warning "Ghidra already installed"
    fi

    # Binary analysis tools
    sudo apt-get install -y \
        binutils \
        binwalk \
        foremost \
        exiftool \
        strings \
        file \
        hexedit \
        xxd \
        objdump \
        readelf \
        ldd \
        nm

    log_success "Reverse engineering tools installed"
}

# Install network analysis tools
install_network_tools() {
    log_info "Installing network analysis tools..."

    sudo apt-get install -y \
        wireshark \
        tshark \
        tcpdump \
        nmap \
        netcat \
        socat \
        proxychains4 \
        dsniff \
        ettercap-text-only \
        arpspoof \
        net-tools \
        iproute2 \
        traceroute \
        mtr \
        iftop \
        nethogs \
        iptraf-ng

    # Add user to wireshark group
    sudo usermod -aG wireshark $USER || true

    # masscan
    if ! command -v masscan &> /dev/null; then
        git clone https://github.com/robertdavidgraham/masscan "$TOOLS_DIR/network-analysis/masscan"
        cd "$TOOLS_DIR/network-analysis/masscan"
        make
        sudo make install
        cd "$SCRIPT_DIR"
        log_success "masscan installed"
    fi

    log_success "Network analysis tools installed"
}

# Install web security tools
install_web_security_tools() {
    log_info "Installing web security tools..."

    # OWASP ZAP
    log_info "Installing OWASP ZAP..."
    if [ ! -d "$TOOLS_DIR/web-security/zap" ]; then
        wget -O /tmp/zap.tar.gz "https://github.com/zaproxy/zaproxy/releases/download/v2.14.0/ZAP_2.14.0_Linux.tar.gz" 2>/dev/null || true
        if [ -f /tmp/zap.tar.gz ]; then
            mkdir -p "$TOOLS_DIR/web-security/zap"
            tar -xzf /tmp/zap.tar.gz -C "$TOOLS_DIR/web-security/zap" --strip-components=1
            rm /tmp/zap.tar.gz
            sudo ln -sf "$TOOLS_DIR/web-security/zap/zap.sh" /usr/local/bin/zap
            log_success "OWASP ZAP installed"
        fi
    fi

    # Install web security tools from apt
    sudo apt-get install -y \
        nikto \
        dirb \
        wfuzz \
        sqlmap \
        curl \
        wget \
        whatweb

    # gobuster
    if ! command -v gobuster &> /dev/null; then
        sudo apt-get install -y golang-go
        go install github.com/OJ/gobuster/v3@latest
        sudo cp ~/go/bin/gobuster /usr/local/bin/ 2>/dev/null || true
    fi

    # ffuf
    if ! command -v ffuf &> /dev/null; then
        go install github.com/ffuf/ffuf/v2@latest
        sudo cp ~/go/bin/ffuf /usr/local/bin/ 2>/dev/null || true
    fi

    # Burp Suite Community (manual download required)
    log_info "Note: Burp Suite Community Edition requires manual download from PortSwigger"

    log_success "Web security tools installed"
}

# Install debugging and binary analysis tools
install_debugging_tools() {
    log_info "Installing debugging and binary analysis tools..."

    sudo apt-get install -y \
        gdb \
        gdb-multiarch \
        strace \
        ltrace \
        valgrind \
        rr

    # pwndbg
    if [ ! -d "$TOOLS_DIR/binary-analysis/pwndbg" ]; then
        git clone https://github.com/pwndbg/pwndbg "$TOOLS_DIR/binary-analysis/pwndbg"
        cd "$TOOLS_DIR/binary-analysis/pwndbg"
        ./setup.sh
        cd "$SCRIPT_DIR"
        log_success "pwndbg installed"
    fi

    # GEF (alternative to pwndbg)
    if [ ! -f ~/.gdbinit-gef.py ]; then
        wget -O ~/.gdbinit-gef.py https://github.com/hugsy/gef/raw/main/gef.py
        log_info "GEF installed (use 'gdb -x ~/.gdbinit-gef.py' to use it)"
    fi

    log_success "Debugging tools installed"
}

# Install fuzzing tools
install_fuzzing_tools() {
    log_info "Installing fuzzing tools..."

    # AFL++
    if ! command -v afl-fuzz &> /dev/null; then
        sudo apt-get install -y afl++
    fi

    # honggfuzz
    if ! command -v honggfuzz &> /dev/null; then
        sudo apt-get install -y honggfuzz || {
            git clone https://github.com/google/honggfuzz "$TOOLS_DIR/fuzzing/honggfuzz"
            cd "$TOOLS_DIR/fuzzing/honggfuzz"
            make
            sudo make install
            cd "$SCRIPT_DIR"
        }
    fi

    # radamsa
    if ! command -v radamsa &> /dev/null; then
        git clone https://gitlab.com/akihe/radamsa.git "$TOOLS_DIR/fuzzing/radamsa"
        cd "$TOOLS_DIR/fuzzing/radamsa"
        make
        sudo make install
        cd "$SCRIPT_DIR"
    fi

    log_success "Fuzzing tools installed"
}

# Install exploitation tools
install_exploitation_tools() {
    log_info "Installing exploitation tools..."

    # Metasploit
    if ! command -v msfconsole &> /dev/null; then
        log_info "Installing Metasploit Framework..."
        curl https://raw.githubusercontent.com/rapid7/metasploit-omnibus/master/config/templates/metasploit-framework-wrappers/msfupdate.erb > /tmp/msfinstall
        chmod 755 /tmp/msfinstall
        sudo /tmp/msfinstall
        rm /tmp/msfinstall
    fi

    # ROPgadget
    sudo apt-get install -y python3-ropgadget || pip3 install ropgadget

    # ropper
    pip3 install ropper

    # one_gadget
    sudo apt-get install -y ruby-full
    sudo gem install one_gadget 2>/dev/null || true

    log_success "Exploitation tools installed"
}

# Install container and sandbox tools
install_container_tools() {
    log_info "Installing container and sandbox tools..."

    # Docker
    if ! command -v docker &> /dev/null; then
        curl -fsSL https://get.docker.com -o /tmp/get-docker.sh
        sudo sh /tmp/get-docker.sh
        sudo usermod -aG docker $USER
        rm /tmp/get-docker.sh
    fi

    # Podman
    sudo apt-get install -y podman

    # Firejail
    sudo apt-get install -y firejail

    log_success "Container and sandbox tools installed"
}

# Install Python security libraries
install_python_tools() {
    log_info "Installing Python security libraries..."

    # Create virtual environment
    python3 -m venv "$TOOLS_DIR/scripting/sec-venv"
    source "$TOOLS_DIR/scripting/sec-venv/bin/activate"

    pip install --upgrade pip
    pip install \
        pwntools \
        scapy \
        requests \
        beautifulsoup4 \
        paramiko \
        cryptography \
        pycryptodome \
        pyshark \
        impacket \
        ldap3 \
        dnspython \
        colorama \
        termcolor \
        rich \
        click \
        ipython \
        jupyter

    deactivate

    # Create activation script
    cat > "$TOOLS_DIR/scripting/activate-sec-env.sh" << 'EOF'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/sec-venv/bin/activate"
echo "Security Python environment activated"
echo "Installed packages: pwntools, scapy, requests, impacket, and more"
EOF
    chmod +x "$TOOLS_DIR/scripting/activate-sec-env.sh"

    log_success "Python security libraries installed"
}

# Install observability tools
install_observability_tools() {
    log_info "Installing observability tools..."

    # osquery
    if ! command -v osqueryi &> /dev/null; then
        wget -O /tmp/osquery.deb https://pkg.osquery.io/deb/osquery_5.10.2-1.linux_amd64.deb 2>/dev/null || true
        if [ -f /tmp/osquery.deb ]; then
            sudo dpkg -i /tmp/osquery.deb
            sudo apt-get install -f -y
            rm /tmp/osquery.deb
        fi
    fi

    # sysdig
    sudo apt-get install -y sysdig || true

    # bpftrace
    sudo apt-get install -y bpftrace || true

    log_success "Observability tools installed"
}

# Install password and hash tools
install_password_tools() {
    log_info "Installing password and hash tools..."

    sudo apt-get install -y \
        john \
        hashcat \
        hydra \
        medusa \
        crunch \
        hashid \
        hash-identifier

    log_success "Password and hash tools installed"
}

# Install forensics tools
install_forensics_tools() {
    log_info "Installing forensics tools..."

    sudo apt-get install -y \
        sleuthkit \
        autopsy \
        foremost \
        scalpel \
        testdisk \
        ddrescue \
        dc3dd

    # Volatility 3
    pip3 install volatility3

    log_success "Forensics tools installed"
}

# Install wireless tools
install_wireless_tools() {
    log_info "Installing wireless tools..."

    sudo apt-get install -y \
        aircrack-ng \
        reaver \
        bully \
        kismet \
        horst \
        wavemon

    log_success "Wireless tools installed"
}

# Setup configurations
setup_configurations() {
    log_info "Setting up configurations..."

    # Proxychains configuration
    cat > "$CONFIGS_DIR/proxychains.conf" << 'EOF'
# Proxychains configuration
strict_chain
proxy_dns
tcp_read_time_out 15000
tcp_connect_time_out 8000

[ProxyList]
# Example: socks5 127.0.0.1 9050
EOF

    # tmux configuration
    cat > "$CONFIGS_DIR/.tmux.conf" << 'EOF'
# Security research tmux configuration
set -g mouse on
set -g history-limit 10000
set -g base-index 1
setw -g pane-base-index 1

# Better split commands
bind | split-window -h
bind - split-window -v

# Status bar
set -g status-style bg=black,fg=white
set -g status-right '#[fg=yellow]#(whoami)@#H #[fg=green]%H:%M'
EOF

    # Create environment setup script
    cat > "$SCRIPT_DIR/setup-env.sh" << 'EOF'
#!/bin/bash
# Security Research Environment Setup

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Add custom aliases
alias sec-python="source $SCRIPT_DIR/tools/scripting/activate-sec-env.sh"
alias ghidra="$SCRIPT_DIR/tools/reverse-engineering/ghidra.sh"
alias r2="radare2"

# Add paths
export PATH="$PATH:/usr/local/bin"
export TOOLS_DIR="$SCRIPT_DIR/tools"

# Load tmux config
alias tmux="tmux -f $SCRIPT_DIR/configs/.tmux.conf"

echo "Security research environment loaded!"
echo "Available commands:"
echo "  sec-python  - Activate Python security environment"
echo "  ghidra      - Launch Ghidra"
echo "  r2          - radare2"
echo ""
echo "See $SCRIPT_DIR/docs/ for tool documentation"
EOF
    chmod +x "$SCRIPT_DIR/setup-env.sh"

    log_success "Configurations created"
}

# Main installation function
main() {
    log_info "Starting Security Research Environment Setup..."
    echo ""

    check_root

    # Menu selection
    echo "Select installation option:"
    echo "1) Full installation (all tools)"
    echo "2) Custom installation (select categories)"
    echo "3) Quick start (essential tools only)"
    read -p "Enter choice [1-3]: " choice

    case $choice in
        1)
            update_system
            install_base_dependencies
            install_reverse_engineering_tools
            install_network_tools
            install_web_security_tools
            install_debugging_tools
            install_fuzzing_tools
            install_exploitation_tools
            install_container_tools
            install_python_tools
            install_observability_tools
            install_password_tools
            install_forensics_tools
            install_wireless_tools
            setup_configurations
            ;;
        2)
            update_system
            install_base_dependencies

            echo ""
            echo "Select categories to install (comma-separated numbers):"
            echo "1) Reverse Engineering"
            echo "2) Network Analysis"
            echo "3) Web Security"
            echo "4) Debugging & Binary Analysis"
            echo "5) Fuzzing"
            echo "6) Exploitation"
            echo "7) Containers & Sandboxing"
            echo "8) Python Security Libraries"
            echo "9) Observability"
            echo "10) Password & Hash Tools"
            echo "11) Forensics"
            echo "12) Wireless"
            read -p "Enter categories: " categories

            IFS=',' read -ra CATS <<< "$categories"
            for cat in "${CATS[@]}"; do
                case $cat in
                    1) install_reverse_engineering_tools ;;
                    2) install_network_tools ;;
                    3) install_web_security_tools ;;
                    4) install_debugging_tools ;;
                    5) install_fuzzing_tools ;;
                    6) install_exploitation_tools ;;
                    7) install_container_tools ;;
                    8) install_python_tools ;;
                    9) install_observability_tools ;;
                    10) install_password_tools ;;
                    11) install_forensics_tools ;;
                    12) install_wireless_tools ;;
                esac
            done
            setup_configurations
            ;;
        3)
            update_system
            install_base_dependencies
            install_network_tools
            install_debugging_tools
            install_python_tools
            setup_configurations
            ;;
        *)
            log_error "Invalid choice"
            exit 1
            ;;
    esac

    echo ""
    log_success "Installation complete!"
    echo ""
    echo "Next steps:"
    echo "1. Logout and login again (or run 'newgrp docker' and 'newgrp wireshark')"
    echo "2. Source the environment: source $SCRIPT_DIR/setup-env.sh"
    echo "3. Read the documentation in $SCRIPT_DIR/docs/"
    echo "4. Add 'source $SCRIPT_DIR/setup-env.sh' to your ~/.bashrc for automatic loading"
    echo ""
    log_info "Happy hacking! 🔒"
}

main "$@"
