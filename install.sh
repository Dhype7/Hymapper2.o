#!/bin/bash

################################################################################
# Hymapper 2.0 - Installer
# Creator: Nurunim-Co | lead developer: Dhype7
# Description: Installs all system and Python dependencies, sets up the
#              Python virtual environment for ExploitFinder, makes scripts
#              executable, and creates global shortcuts:
#                hymapper   → main entry point (type from anywhere)
#                hymapper2o → alias for the same tool
################################################################################

# ── Colors ────────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
NC='\033[0m'

# ── Resolve the absolute path of the project root ─────────────────────────────
INSTALL_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
MAIN_SCRIPT="$INSTALL_DIR/hymapper2o.sh"
EXPLOITFINDER_DIR="$INSTALL_DIR/exploitfinder"
REQUIREMENTS_FILE="$EXPLOITFINDER_DIR/requirements.txt"

# Global shortcut paths (both work after install)
SHORTCUT_HYMAPPER="/usr/local/bin/hymapper"
SHORTCUT_HYMAPPER2O="/usr/local/bin/hymapper2o"

# Track counts for summary
INSTALLED_OK=0
INSTALLED_FAIL=0
OPTIONAL_SKIP=0

################################################################################
# Helper Functions
################################################################################

print_banner() {
    clear
    echo -e "${CYAN}${BOLD}"
    echo "═══════════════════════════════════════════════════════════════════════════"
    echo "██╗  ██╗██╗   ██╗███╗   ███╗ █████╗ ██████╗ ██████╗ ███████╗██████╗ "
    echo "██║  ██║╚██╗ ██╔╝████╗ ████║██╔══██╗██╔══██╗██╔══██╗██╔════╝██╔══██╗"
    echo "███████║ ╚████╔╝ ██╔████╔██║███████║██████╔╝██████╔╝█████╗  ██████╔╝"
    echo "██╔══██║  ╚██╔╝  ██║╚██╔╝██║██╔══██║██╔═══╝ ██╔═══╝ ██╔══╝  ██╔══██╗"
    echo "██║  ██║   ██║   ██║ ╚═╝ ██║██║  ██║██║     ██║     ███████╗██║  ██║"
    echo "╚═╝  ╚═╝   ╚═╝   ╚═╝     ╚═╝╚═╝  ╚═╝╚═╝     ╚═╝     ╚══════╝╚═╝  ╚═╝"
    echo -e "${RED}${BOLD}                           ██████╗    ██████╗ "
    echo "                           ╚════██╗   ██╔═══██╗"
    echo "                            █████╔╝   ██║   ██║"
    echo "                           ██╔═══╝    ██║   ██║"
    echo "                           ███████╗██╗╚██████╔╝"
    echo "                           ╚══════╝╚═╝ ╚═════╝ "
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════"
    echo -e "${YELLOW}              Installer  —  Creator: Nurunim-Co | lead developer: Dhype7${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════${NC}"
    echo ""
}

TOTAL_STEPS=7

step_header() {
    local label="$1"
    # Extract step number (e.g. "Step 3/7 — ..." → 3)
    local step_num
    step_num=$(echo "$label" | grep -oP 'Step \K[0-9]+')
    local pct=0
    if [ -n "$step_num" ]; then
        pct=$(( (step_num * 100) / TOTAL_STEPS ))
    fi
    # Build a compact progress bar (20 chars wide)
    local filled=$(( pct / 5 ))
    local empty=$(( 20 - filled ))
    local bar=""
    for ((i=0; i<filled; i++)); do bar+="█"; done
    for ((i=0; i<empty; i++));  do bar+="░"; done
    echo ""
    echo -e "${BLUE}${BOLD}┌─────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${BLUE}${BOLD}│  $label${NC}"
    echo -e "${BLUE}${BOLD}│  ${GREEN}[${bar}]${NC} ${WHITE}${pct}%${NC}"
    echo -e "${BLUE}${BOLD}└─────────────────────────────────────────────────────────────────┘${NC}"
}

ok()   { echo -e "  ${GREEN}✓${NC}  $1"; ((INSTALLED_OK++)); }
fail() { echo -e "  ${RED}✗${NC}  $1"; ((INSTALLED_FAIL++)); }
warn() { echo -e "  ${YELLOW}⚠${NC}  $1"; }
info() { echo -e "  ${CYAN}→${NC}  $1"; }
skip() { echo -e "  ${MAGENTA}–${NC}  $1 ${WHITE}(skipped)${NC}"; ((OPTIONAL_SKIP++)); }

# Detect if package is already installed (apt only fallback)
pkg_installed_apt() { dpkg -s "$1" &>/dev/null 2>&1; }

# Generic install using the detected package manager
pkg_install() {
    local desc="$1"; local pkg="$2"
    info "Installing $desc …"
    if $PKG_INSTALL "$pkg" &>/dev/null 2>&1; then
        ok "$desc installed"; return 0
    else
        fail "Failed to install $desc"; return 1
    fi
}

# Check command exists; skip if so, install otherwise
ensure_cmd() {
    local cmd="$1" pkg="$2" desc="${3:-$1}"
    command -v "$cmd" &>/dev/null && { ok "$desc already installed"; return 0; }
    pkg_install "$desc" "$pkg"
}

# Optional version — warns but doesn't count as failure
ensure_cmd_optional() {
    local cmd="$1" pkg="$2" desc="${3:-$1}"
    if command -v "$cmd" &>/dev/null; then
        ok "$desc already installed  ${WHITE}(optional)${NC}"; return 0
    fi
    info "Installing $desc (optional) …"
    if $PKG_INSTALL "$pkg" &>/dev/null 2>&1; then
        ok "$desc installed"
    else
        warn "$desc could not be installed – skipping"
        ((OPTIONAL_SKIP++))
    fi
}

# Write an executable launcher wrapper to /usr/local/bin/<name>
create_launcher() {
    local name="$1"
    local dest="/usr/local/bin/$name"
    rm -f "$dest" 2>/dev/null
    cat > "$dest" << WRAPPER
#!/bin/bash
# Hymapper 2.0 — global launcher ($name)
# Generated by install.sh | Creator: Nurunim-Co | lead developer: Dhype7

HYMAPPER_SCRIPT="$MAIN_SCRIPT"

if [ ! -f "\$HYMAPPER_SCRIPT" ]; then
    echo "[$name] Error: main script not found at \$HYMAPPER_SCRIPT"
    echo "        Re-run install.sh from the project directory to fix this."
    exit 1
fi

if [ "\$EUID" -ne 0 ]; then
    echo -e "\033[1;33m[$name] Warning: not root — some scans require sudo.\033[0m"
    echo -e "\033[1;33m        Restart with: sudo $name\033[0m"
    echo ""
    sleep 1
fi

exec bash "\$HYMAPPER_SCRIPT" "\$@"
WRAPPER
    chmod +x "$dest"
    if [ -x "$dest" ]; then
        ok "Shortcut created: $dest"
    else
        fail "Could not create shortcut at $dest"
    fi
}

################################################################################
# Pre-flight checks
################################################################################

print_banner

echo -e "${WHITE}${BOLD}Project directory:${NC} ${CYAN}$INSTALL_DIR${NC}"
echo -e "${WHITE}${BOLD}Main script:${NC}       ${CYAN}$MAIN_SCRIPT${NC}"
echo -e "${WHITE}${BOLD}Shortcuts:${NC}         ${GREEN}hymapper${NC}  and  ${GREEN}hymapper2o${NC}  → available from anywhere"
echo ""

if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}${BOLD}Error:${NC} This installer must be run as root."
    echo -e "       Re-run with:  ${CYAN}sudo bash install.sh${NC}"
    exit 1
fi

if [ ! -f "$MAIN_SCRIPT" ]; then
    echo -e "${RED}Error: hymapper2o.sh not found at $MAIN_SCRIPT${NC}"
    echo -e "       Run this script from inside the Hymapper 2.0 directory."
    exit 1
fi

echo -e "${YELLOW}Starting installation…  (this may take a few minutes)${NC}"
sleep 1

################################################################################
# Step 1 — Detect package manager & update index
################################################################################

step_header "Step 1/7 — Detecting package manager"

if command -v apt &>/dev/null; then
    PKG_MANAGER="apt"; PKG_INSTALL="apt-get install -y -qq"; PKG_UPDATE="apt-get update -qq"
elif command -v dnf &>/dev/null; then
    PKG_MANAGER="dnf"; PKG_INSTALL="dnf install -y -q"; PKG_UPDATE="dnf check-update -q"
elif command -v pacman &>/dev/null; then
    PKG_MANAGER="pacman"; PKG_INSTALL="pacman -S --noconfirm --quiet"; PKG_UPDATE="pacman -Sy --quiet"
elif command -v brew &>/dev/null; then
    PKG_MANAGER="brew"; PKG_INSTALL="brew install"; PKG_UPDATE="brew update"
else
    echo -e "${RED}No supported package manager (apt / dnf / pacman / brew).${NC}"
    echo -e "${YELLOW}Manually install: nmap, python3, python3-pip, python3-venv, exploitdb${NC}"
    exit 1
fi

ok "Package manager: $PKG_MANAGER"
info "Updating package index …"
$PKG_UPDATE &>/dev/null 2>&1 && ok "Package index updated" || warn "Update had warnings (continuing)"

################################################################################
# Step 2 — Required system packages
################################################################################

step_header "Step 2/7 — Installing required system packages"

ensure_cmd nmap nmap "nmap"
ensure_cmd python3 python3 "python3"
ensure_cmd pip3 python3-pip "python3-pip"

# venv
if python3 -m venv --help &>/dev/null 2>&1; then
    ok "python3-venv available"
else
    pkg_install "python3-venv" "python3-venv"
fi

# C libraries (apt only)
if [ "$PKG_MANAGER" = "apt" ]; then
    pkg_installed_apt python3-lxml  && ok "python3-lxml already installed"  || pkg_install "python3-lxml"  "python3-lxml"
    pkg_installed_apt libssl-dev    && ok "libssl-dev already installed"     || pkg_install "libssl-dev"    "libssl-dev"
fi

# ExploitDB / searchsploit
if command -v searchsploit &>/dev/null; then
    ok "exploitdb (searchsploit) already installed"
elif [ "$PKG_MANAGER" = "apt" ]; then
    info "Installing exploitdb …"
    if apt-get install -y -qq exploitdb &>/dev/null 2>&1; then
        ok "exploitdb installed"
    else
        warn "exploitdb not available via apt."
        warn "Install manually: sudo apt install exploitdb"
        warn "Or: git clone https://github.com/offensive-security/exploitdb /opt/exploitdb"
        warn "    ln -sf /opt/exploitdb/searchsploit /usr/local/bin/searchsploit"
        ((INSTALLED_FAIL++))
    fi
else
    warn "Install searchsploit from: https://gitlab.com/exploit-database/exploitdb"
    ((OPTIONAL_SKIP++))
fi

ensure_cmd curl curl "curl"
ensure_cmd wget wget "wget"

################################################################################
# Step 3 — Optional discovery tools
################################################################################

step_header "Step 3/7 — Installing optional discovery tools"
echo -e "  ${WHITE}Used by the Host Discovery menu. Skipped gracefully if unavailable.${NC}"
echo ""

ensure_cmd_optional arp-scan     arp-scan     "arp-scan     (local ARP discovery)"
ensure_cmd_optional netdiscover  netdiscover  "netdiscover  (passive discovery)"
ensure_cmd_optional fping        fping        "fping        (fast ping sweep)"
ensure_cmd_optional masscan      masscan      "masscan      (ultra-fast port scan)"

################################################################################
# Step 4 — Metasploit (very large, user choice)
################################################################################

step_header "Step 4/7 — Metasploit Framework (optional)"
echo ""
echo -e "  ${MAGENTA}Metasploit Framework${NC} enables live module lookups inside the tool."
echo -e "  ${WHITE}Download size: ~700 MB  |  Install size: ~2 GB${NC}"
echo ""
read -rp "  Install Metasploit Framework? [y/N]: " msf_choice
if [[ "$msf_choice" =~ ^[Yy]$ ]]; then
    ensure_cmd_optional msfconsole metasploit-framework "Metasploit Framework"
else
    skip "metasploit-framework (user declined)"
fi

################################################################################
# Step 5 — Python virtual environment + dependencies
################################################################################

step_header "Step 5/7 — Python virtual environment"

VENV_DIR="$EXPLOITFINDER_DIR/venv"
VENV_PIP="$VENV_DIR/bin/pip"

if [ ! -d "$VENV_DIR" ]; then
    info "Creating virtual environment at $VENV_DIR …"
    if python3 -m venv "$VENV_DIR" 2>/dev/null; then
        ok "Virtual environment created"
    else
        fail "Failed to create virtual environment — make sure python3-venv is installed"
        exit 1
    fi
else
    ok "Virtual environment already exists"
fi

info "Upgrading pip …"
"$VENV_PIP" install --upgrade pip --quiet 2>/dev/null && ok "pip upgraded" || warn "pip upgrade had issues"

if [ ! -f "$REQUIREMENTS_FILE" ]; then
    warn "requirements.txt not found — creating with defaults"
    mkdir -p "$EXPLOITFINDER_DIR"
    cat > "$REQUIREMENTS_FILE" << 'EOF'
typer>=0.9.0
rich>=13.0.0
lxml>=4.9.0
beautifulsoup4>=4.12.0
requests>=2.31.0
reportlab>=4.0.0
cryptography>=41.0.0
EOF
    ok "requirements.txt created"
fi

info "Installing Python dependencies …"
echo ""

# Count how many packages are listed in requirements.txt
total_pkgs=$(grep -cEv '^\s*#|^\s*$' "$REQUIREMENTS_FILE" 2>/dev/null || echo 1)
current_pkg=0
install_ok=true

while IFS= read -r req_line || [ -n "$req_line" ]; do
    # Skip blank lines and comments
    [[ -z "$req_line" || "$req_line" =~ ^[[:space:]]*# ]] && continue

    current_pkg=$(( current_pkg + 1 ))
    pkg_pct=$(( (current_pkg * 100) / total_pkgs ))
    pkg_filled=$(( pkg_pct / 5 ))
    pkg_bar=""
    for ((i=0; i<pkg_filled; i++)); do pkg_bar+="█"; done
    for ((i=pkg_filled; i<20; i++)); do pkg_bar+="░"; done

    # Get the clean package name (strip version specifiers)
    pkg_name=$(echo "$req_line" | sed 's/[>=<!].*//' | tr -d '[:space:]')

    printf "  ${CYAN}→${NC}  %-28s ${GREEN}[${pkg_bar}]${NC} ${WHITE}%3d%%${NC}\n" "$pkg_name" "$pkg_pct"

    if ! "$VENV_PIP" install "$req_line" --quiet 2>/tmp/hymapper_pip_err; then
        echo -e "    ${RED}✗ Failed: $pkg_name${NC}"
        cat /tmp/hymapper_pip_err | tail -3 | sed 's/^/      /'
        install_ok=false
    fi
done < "$REQUIREMENTS_FILE"

rm -f /tmp/hymapper_pip_err
echo ""
if $install_ok; then
    ok "All Python dependencies installed successfully"
else
    fail "Some Python dependencies failed — review messages above"
fi

################################################################################
# Step 6 — Permissions
################################################################################

step_header "Step 6/7 — Setting file permissions"

while IFS= read -r script; do
    chmod +x "$script"
    ok "chmod +x $(basename "$script")"
done < <(find "$INSTALL_DIR" -maxdepth 1 -name "*.sh")

if [ -f "$EXPLOITFINDER_DIR/main.py" ]; then
    chmod +x "$EXPLOITFINDER_DIR/main.py"
    ok "chmod +x exploitfinder/main.py"
fi

chmod +x "$VENV_DIR/bin/"* 2>/dev/null && ok "venv binaries marked executable"

################################################################################
# Step 7 — Global shortcuts
################################################################################

step_header "Step 7/7 — Creating global shortcuts"

create_launcher "hymapper"
create_launcher "hymapper2o"

################################################################################
# Verification
################################################################################

echo ""
echo -e "${BLUE}${BOLD}┌─────────────────────────────────────────────────────────────────┐${NC}"
echo -e "${BLUE}${BOLD}│  Verifying installation${NC}"
echo -e "${BLUE}${BOLD}└─────────────────────────────────────────────────────────────────┘${NC}"
echo ""

PYTHON_CMD="$VENV_DIR/bin/python"
[ ! -x "$PYTHON_CMD" ] && PYTHON_CMD="python3"

VPASS=0; VFAIL=0
check_cmd() {
    command -v "$1" &>/dev/null \
        && { echo -e "  ${GREEN}✓${NC}  $1"; ((VPASS++)); } \
        || { echo -e "  ${RED}✗${NC}  $1 not found"; ((VFAIL++)); }
}
check_py() {
    "$PYTHON_CMD" -c "import $1" 2>/dev/null \
        && { echo -e "  ${GREEN}✓${NC}  python: $1"; ((VPASS++)); } \
        || { echo -e "  ${RED}✗${NC}  python: $1 missing"; ((VFAIL++)); }
}

echo -e "  ${WHITE}${BOLD}System tools:${NC}"
check_cmd nmap
check_cmd python3
check_cmd searchsploit
check_cmd hymapper
check_cmd hymapper2o

echo ""
echo -e "  ${WHITE}${BOLD}Python packages:${NC}"
for pkg in typer rich requests lxml bs4 reportlab cryptography; do
    check_py "$pkg"
done

################################################################################
# Final Summary
################################################################################

echo ""
echo -e "${CYAN}${BOLD}═══════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${WHITE}${BOLD}                         Installation Summary${NC}"
echo -e "${CYAN}${BOLD}═══════════════════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  ${GREEN}✓  Installed / OK:${NC}    $INSTALLED_OK item(s)"
[ "$OPTIONAL_SKIP" -gt 0 ] && echo -e "  ${MAGENTA}–  Optional skipped:${NC}  $OPTIONAL_SKIP item(s)"
[ "$INSTALLED_FAIL" -gt 0 ] && echo -e "  ${RED}✗  Failures:${NC}          $INSTALLED_FAIL item(s)  ${YELLOW}← review warnings above${NC}"
echo ""
echo -e "  ${WHITE}Project directory:${NC}   ${CYAN}$INSTALL_DIR${NC}"
echo -e "  ${WHITE}Virtual environment:${NC} ${CYAN}$VENV_DIR${NC}"
echo -e "  ${WHITE}Reports saved to:${NC}    ${CYAN}\$HOME/hymapper2o_scans/${NC}  (PDF, HTML, CSV, XML)"
echo ""
echo -e "${CYAN}${BOLD}═══════════════════════════════════════════════════════════════════════════${NC}"
echo ""

if [ "$INSTALLED_FAIL" -eq 0 ] && [ "$VFAIL" -eq 0 ]; then
    echo -e "${GREEN}${BOLD}  ✓  Installation complete — everything looks good!${NC}"
elif [ "$INSTALLED_FAIL" -eq 0 ]; then
    echo -e "${YELLOW}${BOLD}  ⚠  Installed, but some tools could not be verified.${NC}"
else
    echo -e "${YELLOW}${BOLD}  ⚠  Installation finished with warnings. Review output above.${NC}"
fi

echo ""
echo -e "${WHITE}${BOLD}  How to run:${NC}"
echo -e "    ${GREEN}${BOLD}sudo hymapper${NC}     — recommended (full root privileges)"
echo -e "    ${GREEN}${BOLD}sudo hymapper2o${NC}   — alias, same tool"
echo ""
echo -e "  ${WHITE}All reports (PDF / HTML / CSV) are saved to:${NC}"
echo -e "    ${CYAN}/root/hymapper2o_scans/${NC}   when running as root (sudo)"
echo -e "    ${CYAN}~/hymapper2o_scans/${NC}       when running as your user"
echo ""
echo -e "${YELLOW}  Remember: Only scan systems you own or have explicit permission to test.${NC}"
echo ""
