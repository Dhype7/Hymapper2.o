#!/bin/bash

################################################################################
# Hymapper 2.0 - Installation Script
# Creator: Dhype7
# Installs all dependencies for Nmap scanning + ExploitFinder
################################################################################

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
NC='\033[0m'

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
EXPLOITFINDER_DIR="$SCRIPT_DIR/exploitfinder"
INSTALL_PATH="/usr/local/bin/hymapper2o"

echo -e "${CYAN}${BOLD}"
echo "═══════════════════════════════════════════════════════════════"
echo "              Hymapper 2.0 - Installer"
echo "              Creator: Dhype7"
echo "═══════════════════════════════════════════════════════════════"
echo -e "${NC}"

# Check root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}Error: Please run as root (sudo)${NC}"
    echo -e "${YELLOW}Usage: sudo bash install.sh${NC}"
    exit 1
fi

echo -e "${WHITE}${BOLD}[1/6] Detecting package manager...${NC}"
if command -v apt &> /dev/null; then
    PKG_MANAGER="apt"
    PKG_INSTALL="apt install -y"
    PKG_UPDATE="apt update"
elif command -v dnf &> /dev/null; then
    PKG_MANAGER="dnf"
    PKG_INSTALL="dnf install -y"
    PKG_UPDATE="dnf check-update"
elif command -v pacman &> /dev/null; then
    PKG_MANAGER="pacman"
    PKG_INSTALL="pacman -S --noconfirm"
    PKG_UPDATE="pacman -Sy"
elif command -v brew &> /dev/null; then
    PKG_MANAGER="brew"
    PKG_INSTALL="brew install"
    PKG_UPDATE="brew update"
else
    echo -e "${RED}No supported package manager found!${NC}"
    echo -e "${YELLOW}Manually install: nmap, python3, python3-pip, exploitdb${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Using: $PKG_MANAGER${NC}\n"

echo -e "${WHITE}${BOLD}[2/6] Updating package lists...${NC}"
$PKG_UPDATE 2>/dev/null
echo -e "${GREEN}✓ Done${NC}\n"

echo -e "${WHITE}${BOLD}[3/6] Installing system dependencies...${NC}"

# Core requirements
echo -e "${CYAN}Installing nmap...${NC}"
$PKG_INSTALL nmap 2>/dev/null
echo -e "${CYAN}Installing Python3 & pip...${NC}"
$PKG_INSTALL python3 python3-pip python3-venv 2>/dev/null

# ExploitDB / searchsploit
echo -e "${CYAN}Installing exploitdb (searchsploit)...${NC}"
if [ "$PKG_MANAGER" = "apt" ]; then
    $PKG_INSTALL exploitdb 2>/dev/null
elif [ "$PKG_MANAGER" = "pacman" ]; then
    echo -e "${YELLOW}Note: Install exploitdb from AUR manually${NC}"
else
    echo -e "${YELLOW}Note: Install searchsploit manually from https://gitlab.com/exploit-database/exploitdb${NC}"
fi

# Optional tools
echo -e "${CYAN}Installing optional tools...${NC}"
for tool in arp-scan netdiscover fping masscan; do
    if ! command -v "$tool" &> /dev/null; then
        $PKG_INSTALL "$tool" 2>/dev/null
        if command -v "$tool" &> /dev/null; then
            echo -e "${GREEN}  ✓ $tool installed${NC}"
        else
            echo -e "${YELLOW}  ⚠ $tool could not be installed (optional)${NC}"
        fi
    else
        echo -e "${GREEN}  ✓ $tool already installed${NC}"
    fi
done

echo -e "${GREEN}✓ System dependencies done${NC}\n"

echo -e "${WHITE}${BOLD}[4/6] Setting up Python virtual environment...${NC}"
cd "$EXPLOITFINDER_DIR"

# Create venv
python3 -m venv venv 2>/dev/null
if [ -d "venv" ]; then
    echo -e "${GREEN}✓ Virtual environment created${NC}"
    
    # Install Python dependencies
    echo -e "${CYAN}Installing Python packages...${NC}"
    
    # Create requirements.txt if missing
    if [ ! -f "requirements.txt" ]; then
        cat > requirements.txt << 'EOF'
typer>=0.9.0
rich>=13.0.0
lxml>=4.9.0
beautifulsoup4>=4.12.0
requests>=2.31.0
reportlab>=4.0.0
cryptography>=41.0.0
EOF
    fi
    
    venv/bin/pip install --upgrade pip 2>/dev/null
    venv/bin/pip install -r requirements.txt 2>/dev/null
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Python packages installed${NC}"
    else
        echo -e "${YELLOW}⚠ Some Python packages failed to install${NC}"
        echo -e "${YELLOW}  Try: pip3 install typer rich lxml beautifulsoup4 requests reportlab cryptography${NC}"
    fi
else
    echo -e "${YELLOW}⚠ Could not create venv, installing globally...${NC}"
    pip3 install typer rich lxml beautifulsoup4 requests reportlab cryptography 2>/dev/null
fi

cd "$SCRIPT_DIR"
echo ""

echo -e "${WHITE}${BOLD}[5/6] Setting up system-wide command...${NC}"

# Make main script executable
chmod +x "$SCRIPT_DIR/hymapper2o.sh"

# Create symlink
if [ -L "$INSTALL_PATH" ]; then
    rm "$INSTALL_PATH"
fi
ln -sf "$SCRIPT_DIR/hymapper2o.sh" "$INSTALL_PATH"

if [ -L "$INSTALL_PATH" ]; then
    echo -e "${GREEN}✓ Command 'hymapper2o' installed system-wide${NC}"
    echo -e "${WHITE}  Run from anywhere: ${CYAN}sudo hymapper2o${NC}"
else
    echo -e "${YELLOW}⚠ Could not create symlink at $INSTALL_PATH${NC}"
    echo -e "${WHITE}  Run directly: ${CYAN}sudo bash $SCRIPT_DIR/hymapper2o.sh${NC}"
fi
echo ""

echo -e "${WHITE}${BOLD}[6/6] Verifying installation...${NC}"

# Verify core tools
echo -e "${WHITE}Checking installed components:${NC}"
PASS=0
FAIL=0

check_tool() {
    if command -v "$1" &> /dev/null; then
        echo -e "  ${GREEN}✓ $1${NC}"
        ((PASS++))
    else
        echo -e "  ${RED}✗ $1${NC}"
        ((FAIL++))
    fi
}

check_tool "nmap"
check_tool "python3"
check_tool "searchsploit"

# Check Python packages
echo -e "${WHITE}Checking Python packages:${NC}"
PYTHON_CMD="python3"
[ -f "$EXPLOITFINDER_DIR/venv/bin/python" ] && PYTHON_CMD="$EXPLOITFINDER_DIR/venv/bin/python"

for pkg in typer rich requests lxml bs4 reportlab cryptography; do
    if $PYTHON_CMD -c "import $pkg" 2>/dev/null; then
        echo -e "  ${GREEN}✓ $pkg${NC}"
        ((PASS++))
    else
        echo -e "  ${RED}✗ $pkg${NC}"
        ((FAIL++))
    fi
done

echo ""
echo -e "${CYAN}${BOLD}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}${BOLD}Installation Complete!${NC}"
echo -e "${WHITE}Passed: ${GREEN}$PASS${NC} | ${WHITE}Failed: ${RED}$FAIL${NC}"
echo ""
echo -e "${WHITE}To start Hymapper 2.0:${NC}"
echo -e "  ${CYAN}sudo hymapper2o${NC}        (from anywhere)"
echo -e "  ${CYAN}sudo bash hymapper2o.sh${NC} (from this directory)"
echo ""
echo -e "${YELLOW}${BOLD}Note: Run as root/sudo for full scanning functionality!${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo ""
