#!/bin/bash

################################################################################
# Hymapper 2.0 - The Ultimate Network Security Toolkit
# Creator: Nurunim-Co | lead developer: Dhype7
# Description: Hymapper + ExploitFinder combined into one powerful tool
#              All-in-one: Nmap scanning, exploit discovery, CVE lookup,
#              Metasploit integration, Vulners API, PDF reports
################################################################################

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Global variables
TARGET_IP=""
TARGET_PORT=""
SCAN_COMMAND=""
CSV_MODE="OFF"
CSV_FILE=""
OUTPUT_DIR="$HOME/hymapper2o_scans"
EXPLOITFINDER_DIR=""

################################################################################
# Resolve script directory (handles symlinks)
################################################################################
if [ -L "${BASH_SOURCE[0]}" ]; then
    SCRIPT_DIR="$( cd "$( dirname "$( readlink -f "${BASH_SOURCE[0]}" )" )" && pwd )"
else
    SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
fi

EXPLOITFINDER_DIR="$SCRIPT_DIR/exploitfinder"

################################################################################
# Display Functions
################################################################################

show_banner() {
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
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════${NC}"
    echo -e "${YELLOW}       The Ultimate Network Security Toolkit${NC}"
    echo -e "${GREEN} Nmap + ExploitFinder | Creator: Nurunim-Co | lead developer: Dhype7${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════${NC}"
    
    # Show export status + output dir
    if [ "$CSV_MODE" = "ON" ]; then
        echo -e "${WHITE}Auto-Export: ${NC}${GREEN}CSV: ${BOLD}ON${NC}  ${WHITE}|  Save Dir: ${CYAN}$OUTPUT_DIR${NC}"
    else
        echo -e "${WHITE}Save Dir:  ${CYAN}$OUTPUT_DIR${NC}"
    fi
    echo ""
}

show_menu() {
    echo -e "${BOLD}${WHITE}Please select an option:${NC}"
    echo ""
    echo -e "${WHITE}${BOLD}── NMAP SCANNING ──${NC}"
    echo -e "${GREEN}[1]${NC}  Standard Scans (40 pre-configured scans)"
    echo -e "${GREEN}[2]${NC}  Host Discovery (Find live hosts on network)"
    echo -e "${GREEN}[3]${NC}  Build Your Own Scan (Custom flags)"
    echo -e "${GREEN}[4]${NC}  View Flag Descriptions"
    echo -e "${GREEN}[5]${NC}  About Hymapper 2.0"
    echo -e "${GREEN}[6]${NC}  NSE Scripts Guide (Learn & use Nmap scripts)"
    echo ""
    echo -e "${RED}${BOLD}── EXPLOIT FINDER ──${NC}"
    echo -e "${RED}[7]${NC}  Search Exploits (ExploitDB)"
    echo -e "${RED}[8]${NC}  CVE Database Lookup"
    echo -e "${RED}[9]${NC}  Parse Nmap XML & Find Exploits"
    echo -e "${RED}[10]${NC} Vulners Database Search"
    echo -e "${RED}[11]${NC} Generate PDF Vulnerability Report"
    echo -e "${RED}[12]${NC} Metasploit Module Finder"
    echo -e "${RED}[13]${NC} Advanced Exploit Filter (Presets)"
    echo -e "${RED}[14]${NC} API Key Management"
    echo -e "${RED}[15]${NC} System & Dependency Check"
    echo ""
    echo -e "${CYAN}${BOLD}── SETTINGS ──${NC}"
    echo -e "${CYAN}[16]${NC} Change Target"
    # CSV Toggle option
    if [ "$CSV_MODE" = "OFF" ]; then
        echo -e "${MAGENTA}[17]${NC} Enable CSV Export  ${WHITE}(Auto-save scan results as CSV)${NC}"
    else
        echo -e "${MAGENTA}[17]${NC} Disable CSV Export ${GREEN}(Currently ON)${NC}"
    fi
    echo -e "${MAGENTA}[18]${NC} View CSV Files       ${WHITE}(Manage saved scans)${NC}"
    echo -e "${CYAN}[19]${NC} Change Output Directory ${WHITE}(Scans, reports, exports)${NC}"
    echo -e "       ${WHITE}Current: ${CYAN}$OUTPUT_DIR${NC}"
    echo ""
    echo -e "${RED}[0]${NC}  Exit"
    echo ""
}

################################################################################
# Input Functions
################################################################################

get_target_input() {
    show_banner
    echo -e "${YELLOW}${BOLD}═══ Target Configuration ═══${NC}\n"
    
    # Get IP address
    while true; do
        echo -e "${CYAN}Enter target (IP, hostname, subnet, or range):${NC}"
        echo -e "${YELLOW}Examples:${NC}"
        echo -e "  ${WHITE}192.168.1.1${NC}         - Single IP"
        echo -e "  ${WHITE}192.168.1.0/24${NC}      - Subnet (CIDR)"
        echo -e "  ${WHITE}192.168.1.1-50${NC}      - Range"
        echo -e "  ${WHITE}scanme.nmap.org${NC}     - Hostname"
        read -p "> " TARGET_IP
        
        if [ -z "$TARGET_IP" ]; then
            echo -e "${RED}Error: Target cannot be empty!${NC}\n"
            continue
        fi
        
        # Accept various formats: IP, subnet, range, hostname
        if [[ $TARGET_IP =~ ^[0-9a-zA-Z./\-]+$ ]] || [[ $TARGET_IP =~ ^[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?)*$ ]]; then
            echo -e "${GREEN}✓ Target set: $TARGET_IP${NC}\n"
            break
        else
            echo -e "${RED}Error: Invalid target format!${NC}\n"
        fi
    done
    
    # Get optional port
    echo -e "${CYAN}Enter specific port(s) (optional, press Enter to skip):${NC}"
    echo -e "${YELLOW}Examples: 80, 80-443, 22,80,443${NC}"
    read -p "> " TARGET_PORT
    
    if [ ! -z "$TARGET_PORT" ]; then
        echo -e "${GREEN}✓ Port(s) set: $TARGET_PORT${NC}\n"
    else
        echo -e "${YELLOW}No specific port set (will use scan defaults)${NC}\n"
    fi
    
    sleep 1
}

################################################################################
# Standard Scans Functions
################################################################################

show_standard_scans() {
    while true; do
        show_banner
        echo -e "${YELLOW}${BOLD}═══ Standard Scans ═══${NC}\n"
        echo -e "${CYAN}Target: ${WHITE}$TARGET_IP${NC}"
        if [ ! -z "$TARGET_PORT" ]; then
            echo -e "${CYAN}Port(s): ${WHITE}$TARGET_PORT${NC}"
        fi
        echo ""
        
        echo -e "${RED}${BOLD}PRO SCANS (Most Comprehensive)${NC}"
        echo -e "${RED}[1]${NC}  Aggressive Scan with OS Detection"
        echo -e "${RED}[2]${NC}  Full TCP Port Scan with Service Detection"
        echo -e "${RED}[3]${NC}  Comprehensive Vulnerability Scan"
        echo -e "${RED}[4]${NC}  Stealth SYN Scan with Script Scanning"
        echo -e "${RED}[5]${NC}  Full UDP and TCP Combined Scan"
        echo -e "${RED}[6]${NC}  Intense Scan with All Probes"
        echo -e "${RED}[7]${NC}  Comprehensive Exploit Detection"
        echo -e "${RED}[8]${NC}  Full Port Range with Max Scripts"
        echo ""
        
        echo -e "${YELLOW}${BOLD}⚡ GOOD SCANS (Balanced)${NC}"
        echo -e "${YELLOW}[9]${NC}  Service Version Detection"
        echo -e "${YELLOW}[10]${NC} OS Detection with Traceroute"
        echo -e "${YELLOW}[11]${NC} Top 1000 Ports Fast Scan"
        echo -e "${YELLOW}[12]${NC} Default Script Scan"
        echo -e "${YELLOW}[13]${NC} TCP SYN Scan with OS Detection"
        echo -e "${YELLOW}[14]${NC} Version Intense with Scripts"
        echo -e "${YELLOW}[15]${NC} Stealth Scan with Service Detection"
        echo -e "${YELLOW}[16]${NC} Network Discovery and Analysis"
        echo ""
        
        echo -e "${BLUE}${BOLD}MID SCANS (Standard)${NC}"
        echo -e "${BLUE}[17]${NC} Basic Port Scan"
        echo -e "${BLUE}[18]${NC} TCP Connect Scan"
        echo -e "${BLUE}[19]${NC} Service and Version Detection"
        echo -e "${BLUE}[20]${NC} Top 100 Ports Quick Scan"
        echo -e "${BLUE}[21]${NC} UDP Top Ports Scan"
        echo -e "${BLUE}[22]${NC} ACK Scan for Firewall Detection"
        echo -e "${BLUE}[23]${NC} FIN Scan (Stealthy Alternative)"
        echo -e "${BLUE}[24]${NC} NULL Scan for Firewall Bypass"
        echo ""
        
        echo -e "${GREEN}${BOLD}FAST SCANS (Quick)${NC}"
        echo -e "${GREEN}[25]${NC} Ping Scan (Host Discovery)"
        echo -e "${GREEN}[26]${NC} Quick Scan Top 20 Ports"
        echo -e "${GREEN}[27]${NC} Fast SYN Scan"
        echo -e "${GREEN}[28]${NC} Single Port Quick Check"
        echo -e "${GREEN}[29]${NC} Fast TCP Connect"
        echo -e "${GREEN}[30]${NC} Rapid Host Discovery"
        echo -e "${GREEN}[31]${NC} Top 10 Ports Lightning Fast"
        echo -e "${GREEN}[32]${NC} Quick Web Ports Scan"
        echo ""
        
        echo -e "${WHITE}${BOLD}BASIC SCANS (Beginner Friendly)${NC}"
        echo -e "${WHITE}[33]${NC} Simple Scan (Default)"
        echo -e "${WHITE}[34]${NC} Check if Host is Up"
        echo -e "${WHITE}[35]${NC} List Open Ports"
        echo -e "${WHITE}[36]${NC} Scan Common Ports"
        echo -e "${WHITE}[37]${NC} Basic Service Detection"
        echo -e "${WHITE}[38]${NC} Polite Scan (Slow and Careful)"
        echo -e "${WHITE}[39]${NC} Top 50 Ports Basic"
        echo -e "${WHITE}[40]${NC} Simple Web Server Check"
        echo ""
        
        echo -e "${MAGENTA}[41]${NC} Show Descriptions for All Scans"
        echo -e "${CYAN}[0]${NC}  Back to Main Menu"
        echo ""
        
        read -p "Select scan type: " scan_choice
        
        case $scan_choice in
            # PRO SCANS (1-8)
            1) execute_scan "nmap -A -T4" "Aggressive Scan with OS Detection" ;;
            2) execute_scan "nmap -p- -sV -T4" "Full TCP Port Scan with Service Detection" ;;
            3) execute_scan "nmap -sV --script vuln" "Comprehensive Vulnerability Scan" ;;
            4) execute_scan "nmap -sS -sC -T4" "Stealth SYN Scan with Script Scanning" ;;
            5) execute_scan "nmap -sU -sT -p-" "Full UDP and TCP Combined Scan" ;;
            6) execute_scan "nmap -A -sV --version-intensity 9 -T4" "Intense Scan with All Probes" ;;
            7) execute_scan "nmap -sV --script exploit,vuln -T4" "Comprehensive Exploit Detection" ;;
            8) execute_scan "nmap -p- -A -sC --script discovery,auth -T4" "Full Port Range with Max Scripts" ;;
            
            # GOOD SCANS (9-16)
            9) execute_scan "nmap -sV" "Service Version Detection" ;;
            10) execute_scan "nmap -O --traceroute" "OS Detection with Traceroute" ;;
            11) execute_scan "nmap --top-ports 1000 -T4" "Top 1000 Ports Fast Scan" ;;
            12) execute_scan "nmap -sC" "Default Script Scan" ;;
            13) execute_scan "nmap -sS -O" "TCP SYN Scan with OS Detection" ;;
            14) execute_scan "nmap -sV --version-intensity 7 -sC" "Version Intense with Scripts" ;;
            15) execute_scan "nmap -sS -sV -T3" "Stealth Scan with Service Detection" ;;
            16) execute_scan "nmap -sn --traceroute -PE -PP -PM" "Network Discovery and Analysis" ;;
            
            # MID SCANS (17-24)
            17) execute_scan "nmap" "Basic Port Scan" ;;
            18) execute_scan "nmap -sT" "TCP Connect Scan" ;;
            19) execute_scan "nmap -sV -sC" "Service and Version Detection" ;;
            20) execute_scan "nmap --top-ports 100" "Top 100 Ports Quick Scan" ;;
            21) execute_scan "nmap -sU --top-ports 20" "UDP Top Ports Scan" ;;
            22) execute_scan "nmap -sA" "ACK Scan for Firewall Detection" ;;
            23) execute_scan "nmap -sF" "FIN Scan (Stealthy Alternative)" ;;
            24) execute_scan "nmap -sN" "NULL Scan for Firewall Bypass" ;;
            
            # FAST SCANS (25-32)
            25) execute_scan "nmap -sn" "Ping Scan (Host Discovery)" ;;
            26) execute_scan "nmap --top-ports 20 -T5" "Quick Scan Top 20 Ports" ;;
            27) execute_scan "nmap -sS -T5" "Fast SYN Scan" ;;
            28) execute_scan "nmap -p 80" "Single Port Quick Check" ;;
            29) execute_scan "nmap -sT -T5 --top-ports 10" "Fast TCP Connect" ;;
            30) execute_scan "nmap -sn -T5 -n" "Rapid Host Discovery" ;;
            31) execute_scan "nmap --top-ports 10 -T5 -n" "Top 10 Ports Lightning Fast" ;;
            32) execute_scan "nmap -p 80,443,8080,8443 -T5" "Quick Web Ports Scan" ;;
            
            # BASIC SCANS (33-40)
            33) execute_scan "nmap -F" "Simple Scan (Default)" ;;
            34) execute_scan "nmap -sn -T4" "Check if Host is Up" ;;
            35) execute_scan "nmap --open" "List Open Ports" ;;
            36) execute_scan "nmap -p 21,22,23,25,53,80,443,445,3389" "Scan Common Ports" ;;
            37) execute_scan "nmap -sV -F" "Basic Service Detection" ;;
            38) execute_scan "nmap -T2" "Polite Scan (Slow and Careful)" ;;
            39) execute_scan "nmap --top-ports 50" "Top 50 Ports Basic" ;;
            40) execute_scan "nmap -p 80,443 -sV" "Simple Web Server Check" ;;
            
            41) show_scan_descriptions ;;
            0) return ;;
            *) 
                echo -e "${RED}Invalid option! Please try again.${NC}"
                sleep 2
                ;;
        esac
    done
}

################################################################################
# Post-Scan: ExploitFinder Analysis Menu
# Called after every scan with the temp XML file path
################################################################################

post_scan_exploitfinder_menu() {
    local xml_file="$1"
    local scan_target="$2"

    echo ""
    echo -e "${CYAN}${BOLD}── Analyze Results with ExploitFinder? ──${NC}"
    read -p "Would you like to analyze scan results with ExploitFinder? (y/n): " analyze_choice

    if [[ ! $analyze_choice =~ ^[Yy]$ ]]; then
        # User doesn't want analysis - delete the temp XML
        rm -f "$xml_file" 2>/dev/null
        return
    fi

    # Show ExploitFinder analysis menu (loop so user can run multiple actions)
    while true; do
        echo ""
        echo -e "${RED}${BOLD}── ExploitFinder Analysis Menu ──${NC}"
        echo ""
        echo -e "${GREEN}[1]${NC} Auto-Search Exploits (ExploitDB + Metasploit commands)"
        echo -e "${GREEN}[2]${NC} Auto-Search + CVE Data Enhancement"
        echo -e "${GREEN}[3]${NC} Metasploit Modules Only"
        echo -e "${GREEN}[4]${NC} Generate PDF Vulnerability Report"
        echo -e "${GREEN}[5]${NC} Generate HTML Report"
        echo -e "${GREEN}[6]${NC} Full Analysis (Exploits + CVE + Metasploit)"
        echo -e "${YELLOW}[7]${NC} Keep XML file (save to $OUTPUT_DIR)"
        echo -e "${RED}[0]${NC} Done (delete temporary XML)"
        echo ""
        read -p "Select: " ef_choice

        case $ef_choice in
            1)
                echo -e "\n${YELLOW}Running Auto-Search...${NC}\n"
                run_exploitfinder_cmd "nmap-xml" "$xml_file" "--auto-search" "--show-msf-commands" "--no-banner" "--target-ip" "$scan_target"
                ;;
            2)
                echo -e "\n${YELLOW}Running Auto-Search with CVE Enhancement...${NC}\n"
                run_exploitfinder_cmd "nmap-xml" "$xml_file" "--auto-search" "--with-cve" "--show-msf-commands" "--no-banner" "--target-ip" "$scan_target"
                ;;
            3)
                echo -e "\n${YELLOW}Searching Metasploit Modules...${NC}\n"
                run_exploitfinder_cmd "nmap-xml" "$xml_file" "--auto-search" "--metasploit" "--show-msf-commands" "--no-banner" "--target-ip" "$scan_target"
                ;;
            4)
                echo -e "\n${YELLOW}Generating PDF Report...${NC}\n"
                mkdir -p "$OUTPUT_DIR"
                local _pdf_out="$OUTPUT_DIR/nmap_exploits_${scan_target//[.\/]/_}_$(date +%Y%m%d_%H%M%S).pdf"
                run_exploitfinder_cmd "nmap-xml" "$xml_file" "--auto-search" "--show-msf-commands" "--format" "pdf" "--output" "$_pdf_out" "--no-banner" "--target-ip" "$scan_target"
                echo -e "\n${GREEN}✓ PDF saved to: $_pdf_out${NC}"
                ;;
            5)
                echo -e "\n${YELLOW}Generating HTML Report...${NC}\n"
                mkdir -p "$OUTPUT_DIR"
                local _html_out="$OUTPUT_DIR/nmap_exploits_${scan_target//[.\/]/_}_$(date +%Y%m%d_%H%M%S).html"
                run_exploitfinder_cmd "nmap-xml" "$xml_file" "--auto-search" "--format" "html" "--output" "$_html_out" "--no-banner" "--target-ip" "$scan_target"
                echo -e "\n${GREEN}✓ HTML saved to: $_html_out${NC}"
                echo -e "${CYAN}Open with: xdg-open $_html_out${NC}"
                ;;
            6)
                echo -e "\n${YELLOW}Running Full Analysis...${NC}\n"
                run_exploitfinder_cmd "nmap-xml" "$xml_file" "--auto-search" "--with-cve" "--show-msf-commands" "--verbose" "--no-banner" "--target-ip" "$scan_target"
                ;;
            7)
                mkdir -p "$OUTPUT_DIR"
                if [[ "$xml_file" != "$OUTPUT_DIR"/* ]]; then
                    cp "$xml_file" "$OUTPUT_DIR/"
                    echo -e "${GREEN}✓ XML saved to: $OUTPUT_DIR/$(basename $xml_file)${NC}"
                else
                    echo -e "${GREEN}✓ XML already in output directory: $xml_file${NC}"
                fi
                ;;
            0)
                rm -f "$xml_file" 2>/dev/null
                echo -e "${YELLOW}Temporary XML cleaned up.${NC}"
                return
                ;;
            *)
                echo -e "${RED}Invalid option!${NC}"
                ;;
        esac
    done
}

execute_scan() {
    local base_command="$1"
    local scan_name="$2"
    
    # Build full command
    local full_command="$base_command $TARGET_IP"
    
    # Add port if specified
    if [ ! -z "$TARGET_PORT" ] && [[ ! $base_command =~ "-p" ]] && [[ ! $base_command =~ "top-ports" ]] && [[ ! $base_command =~ "-sn" ]]; then
        full_command="$base_command -p $TARGET_PORT $TARGET_IP"
    fi
    
    # Always create temp XML behind the scenes for ExploitFinder integration
    mkdir -p "$OUTPUT_DIR"
    local xml_temp_file="/tmp/hymapper2o_scan_${TARGET_IP//[.\/]/_}_$(date +%Y%m%d_%H%M%S).xml"
    full_command="$full_command -oX $xml_temp_file"
    
    show_banner
    echo -e "${YELLOW}${BOLD}═══ Executing Scan ═══${NC}\n"
    echo -e "${CYAN}Scan Type: ${WHITE}$scan_name${NC}"
    echo -e "${CYAN}Command:   ${WHITE}${base_command} ${TARGET_IP}${NC}\n"
    echo -e "${GREEN}Starting scan...${NC}\n"
    echo "═══════════════════════════════════════════════════════════════════"

    # Execute the scan and capture output for CSV
    if [ "$CSV_MODE" = "ON" ]; then
        scan_output=$(eval "$full_command" 2>&1 | tee /dev/tty)
        parse_and_save_nmap_output "$scan_output" "$TARGET_IP" "$scan_name"
        echo -e "\n${GREEN}✓ Results saved to CSV: $CSV_FILE${NC}"
    else
        eval $full_command
    fi
    
    echo ""
    echo "═══════════════════════════════════════════════════════════════════"
    echo -e "\n${GREEN}Scan completed!${NC}\n"

    # Offer ExploitFinder analysis on the XML, or clean up
    if [ -f "$xml_temp_file" ]; then
        post_scan_exploitfinder_menu "$xml_temp_file" "$TARGET_IP"
    fi
    
    read -p "Press Enter to continue..."
}

show_scan_descriptions() {
    show_banner
    echo -e "${YELLOW}${BOLD}═══ All 40 Standard Scans with Commands ═══${NC}\n"
    echo -e "${WHITE}Press SPACE to scroll down, Q to quit the descriptions${NC}\n"
    
    (
    echo -e "${RED}${BOLD}PRO SCANS (Most Comprehensive):${NC}"
    echo -e "${RED}[1]${NC} Aggressive Scan with OS Detection"
    echo -e "    ${CYAN}Command:${NC} nmap -A -T4 <target>"
    echo -e "    ${WHITE}Description:${NC} OS detection, version detection, script scanning, and traceroute"
    echo ""
    echo -e "${RED}[2]${NC} Full TCP Port Scan with Service Detection"
    echo -e "    ${CYAN}Command:${NC} nmap -p- -sV -T4 <target>"
    echo -e "    ${WHITE}Description:${NC} Scans all 65535 TCP ports with service version detection"
    echo ""
    echo -e "${RED}[3]${NC} Comprehensive Vulnerability Scan"
    echo -e "    ${CYAN}Command:${NC} nmap -sV --script vuln <target>"
    echo -e "    ${WHITE}Description:${NC} Uses NSE scripts to detect common vulnerabilities"
    echo ""
    echo -e "${RED}[4]${NC} Stealth SYN Scan with Script Scanning"
    echo -e "    ${CYAN}Command:${NC} nmap -sS -sC -T4 <target>"
    echo -e "    ${WHITE}Description:${NC} SYN scan with default NSE scripts for enumeration"
    echo ""
    echo -e "${RED}[5]${NC} Full UDP and TCP Combined Scan"
    echo -e "    ${CYAN}Command:${NC} nmap -sU -sT -p- <target>"
    echo -e "    ${WHITE}Description:${NC} Scans all UDP and TCP ports (very slow)"
    echo ""
    echo -e "${RED}[6]${NC} Intense Scan with All Probes"
    echo -e "    ${CYAN}Command:${NC} nmap -A -sV --version-intensity 9 -T4 <target>"
    echo -e "    ${WHITE}Description:${NC} Maximum version detection intensity with aggressive options"
    echo ""
    echo -e "${RED}[7]${NC} Comprehensive Exploit Detection"
    echo -e "    ${CYAN}Command:${NC} nmap -sV --script exploit,vuln -T4 <target>"
    echo -e "    ${WHITE}Description:${NC} Runs exploit and vulnerability detection scripts"
    echo ""
    echo -e "${RED}[8]${NC} Full Port Range with Max Scripts"
    echo -e "    ${CYAN}Command:${NC} nmap -p- -A -sC --script discovery,auth -T4 <target>"
    echo -e "    ${WHITE}Description:${NC} Complete port scan with discovery and authentication scripts"
    echo ""
    
    echo -e "${YELLOW}${BOLD}⚡ GOOD SCANS (Balanced):${NC}"
    echo -e "${YELLOW}[9-16]${NC} Service Version Detection, OS Detection, Script Scans..."
    echo ""
    
    echo -e "${BLUE}${BOLD}MID SCANS (Standard):${NC}"
    echo -e "${BLUE}[17-24]${NC} Basic Port, TCP Connect, UDP, ACK, FIN, NULL Scans..."
    echo ""
    
    echo -e "${GREEN}${BOLD}FAST SCANS (Quick):${NC}"
    echo -e "${GREEN}[25-32]${NC} Ping, Quick Top 20, SYN, Single Port, Web Ports..."
    echo ""
    
    echo -e "${WHITE}${BOLD}BASIC SCANS (Beginner Friendly):${NC}"
    echo -e "${WHITE}[33-40]${NC} Simple Scan, Host Check, Open Ports, Common Ports..."
    echo ""
    
    echo -e "${YELLOW}═══════════════════════════════════════════════${NC}"
    echo -e "${WHITE}Press ${YELLOW}Q${WHITE} to quit the descriptions${NC}"
    echo -e "${YELLOW}═══════════════════════════════════════════════${NC}"
    echo ""
    ) | less -R
    
    if [ $? -ne 0 ]; then
        read -p "Press Enter to continue..."
    fi
}

################################################################################
# Source Module Files (Hymapper originals)
################################################################################

if [ -f "$SCRIPT_DIR/custom_scan_builder.sh" ]; then
    source "$SCRIPT_DIR/custom_scan_builder.sh"
fi

if [ -f "$SCRIPT_DIR/flag_categories.sh" ]; then
    source "$SCRIPT_DIR/flag_categories.sh"
fi

if [ -f "$SCRIPT_DIR/descriptions.sh" ]; then
    source "$SCRIPT_DIR/descriptions.sh"
fi

################################################################################
# CSV Export Functions
################################################################################

toggle_csv_mode() {
    if [ "$CSV_MODE" = "OFF" ]; then
        CSV_MODE="ON"
        
        mkdir -p "$OUTPUT_DIR"
        
        timestamp=$(date +"%Y%m%d_%H%M%S")
        CSV_FILE="$OUTPUT_DIR/hymapper2o_scan_${timestamp}.csv"
        
        echo "Timestamp,Target,Scan_Type,IP_Address,Port,Protocol,State,Service,Version,Hostname,Latency_ms,Additional_Info" > "$CSV_FILE"
        
        echo -e "\n${GREEN}✓ CSV Export enabled!${NC}"
        echo -e "${WHITE}Output directory: ${CYAN}$OUTPUT_DIR${NC}"
        echo -e "${WHITE}Current file: ${CYAN}$(basename $CSV_FILE)${NC}"
        echo -e "${YELLOW}All scan results will be saved automatically.${NC}\n"
        sleep 2
    else
        CSV_MODE="OFF"
        echo -e "\n${YELLOW}CSV Export disabled.${NC}"
        if [ -f "$CSV_FILE" ]; then
            echo -e "${WHITE}Last file saved: ${CYAN}$CSV_FILE${NC}"
            echo -e "${GREEN}$(wc -l < "$CSV_FILE") lines written.${NC}\n"
        fi
        sleep 2
    fi
}

save_to_csv() {
    if [ "$CSV_MODE" = "ON" ]; then
        local timestamp=$(date +"%Y-%m-%d %H:%M:%S")
        local target="$1"
        local scan_type="$2"
        local ip="$3"
        local port="${4:-N/A}"
        local protocol="${5:-N/A}"
        local state="${6:-N/A}"
        local service="${7:-N/A}"
        local version="${8:-N/A}"
        local hostname="${9:-N/A}"
        local latency="${10:-N/A}"
        local additional="${11:-N/A}"
        
        ip=$(echo "$ip" | tr -d ',')
        service=$(echo "$service" | tr -d ',')
        version=$(echo "$version" | tr -d ',' | tr -d '"')
        hostname=$(echo "$hostname" | tr -d ',')
        additional=$(echo "$additional" | tr -d ',')
        
        echo "$timestamp,$target,$scan_type,$ip,$port,$protocol,$state,$service,$version,$hostname,$latency,$additional" >> "$CSV_FILE"
    fi
}

parse_and_save_nmap_output() {
    if [ "$CSV_MODE" = "ON" ]; then
        local output="$1"
        local target="$2"
        local scan_type="$3"
        
        echo "$output" | grep -E "^[0-9]+/|Host is up|Nmap scan report" | while read -r line; do
            if [[ "$line" =~ "Nmap scan report for" ]]; then
                ip=$(echo "$line" | grep -oP '\d+\.\d+\.\d+\.\d+' | head -1)
                hostname=$(echo "$line" | sed 's/Nmap scan report for //' | sed 's/ (.*)//')
                if [ -z "$ip" ]; then
                    ip="$hostname"
                    hostname="N/A"
                fi
                current_ip="$ip"
                current_hostname="$hostname"
            elif [[ "$line" =~ "Host is up" ]]; then
                latency=$(echo "$line" | grep -oP '\d+\.\d+s' | sed 's/s/000/' | head -1)
                if [ -z "$latency" ]; then
                    latency=$(echo "$line" | grep -oP '\(.*?\)' | tr -d '()' | head -1)
                fi
                save_to_csv "$target" "$scan_type" "${current_ip:-N/A}" "N/A" "N/A" "up" "N/A" "N/A" "${current_hostname:-N/A}" "${latency:-N/A}" "Host_Discovery"
            elif [[ "$line" =~ ^[0-9]+/ ]]; then
                port=$(echo "$line" | awk '{print $1}' | cut -d'/' -f1)
                protocol=$(echo "$line" | awk '{print $1}' | cut -d'/' -f2)
                state=$(echo "$line" | awk '{print $2}')
                service=$(echo "$line" | awk '{print $3}')
                version=$(echo "$line" | cut -d' ' -f4-)
                
                save_to_csv "$target" "$scan_type" "${current_ip:-$target}" "$port" "$protocol" "$state" "$service" "$version" "${current_hostname:-N/A}" "N/A" "Port_Scan"
            fi
        done
    fi
}

view_csv_files() {
    show_banner
    echo -e "${YELLOW}${BOLD}═══ CSV Export Files ═══${NC}\n"
    
    if [ ! -d "$OUTPUT_DIR" ] || [ -z "$(ls -A $OUTPUT_DIR/*.csv 2>/dev/null)" ]; then
        echo -e "${YELLOW}No CSV files found.${NC}"
        echo -e "${WHITE}Directory: $OUTPUT_DIR${NC}\n"
        echo -e "${CYAN}Enable CSV export and run scans to generate files.${NC}"
    else
        echo -e "${WHITE}Output directory: ${CYAN}$OUTPUT_DIR${NC}\n"
        echo -e "${BOLD}Available CSV files:${NC}\n"
        
        ls -lh "$OUTPUT_DIR"/*.csv 2>/dev/null | awk '{print $9, "(" $5 ")"}'  | nl -w2 -s'. '
        
        echo ""
        echo -e "${GREEN}[1]${NC} Open directory in file manager"
        echo -e "${GREEN}[2]${NC} View latest file"
        echo -e "${GREEN}[3]${NC} Delete all CSV files"
        echo -e "${RED}[0]${NC} Back"
        echo ""
        
        read -p "Select option: " csv_option
        
        case $csv_option in
            1)
                if command -v xdg-open &> /dev/null; then
                    xdg-open "$OUTPUT_DIR" 2>/dev/null &
                elif command -v nautilus &> /dev/null; then
                    nautilus "$OUTPUT_DIR" 2>/dev/null &
                else
                    echo -e "${YELLOW}Opening: $OUTPUT_DIR${NC}"
                fi
                ;;
            2)
                latest=$(ls -t "$OUTPUT_DIR"/*.csv 2>/dev/null | head -1)
                if [ -f "$latest" ]; then
                    echo -e "\n${CYAN}Showing: $(basename $latest)${NC}\n"
                    head -20 "$latest"
                    echo -e "\n${WHITE}(Showing first 20 lines)${NC}"
                fi
                read -p "Press Enter to continue..."
                ;;
            3)
                read -p "Delete all CSV files? (y/n): " confirm
                if [[ $confirm =~ ^[Yy]$ ]]; then
                    rm -f "$OUTPUT_DIR"/*.csv
                    echo -e "${GREEN}All CSV files deleted.${NC}"
                    sleep 1
                fi
                ;;
        esac
    fi
}

################################################################################
# Change Output Directory
################################################################################

change_output_dir() {
    show_banner
    echo -e "${CYAN}${BOLD}\u2550\u2550\u2550 Output Directory \u2550\u2550\u2550${NC}\n"
    echo -e "${WHITE}All scans, CSV exports, PDF/HTML/JSON reports, and XML files${NC}"
    echo -e "${WHITE}are saved to a single output directory.${NC}\n"
    echo -e "${WHITE}Current output directory:${NC}"
    echo -e "  ${CYAN}$OUTPUT_DIR${NC}\n"

    echo -e "${GREEN}[1]${NC} Enter a custom path"
    echo -e "${GREEN}[2]${NC} Use default  ${WHITE}($HOME/hymapper2o_scans)${NC}"
    echo -e "${GREEN}[3]${NC} Use Desktop  ${WHITE}($HOME/Desktop/hymapper2o_scans)${NC}"
    echo -e "${GREEN}[4]${NC} Use current directory  ${WHITE}($(pwd)/hymapper2o_scans)${NC}"
    echo -e "${RED}[0]${NC} Cancel"
    echo ""
    read -p "Select option: " dir_opt

    local new_dir=""
    case $dir_opt in
        1)
            echo -e "\n${CYAN}Enter the full path for the output directory:${NC}"
            read -p "> " new_dir
            if [ -z "$new_dir" ]; then
                echo -e "${RED}No path entered. Keeping current directory.${NC}"
                sleep 1
                return
            fi
            ;;
        2) new_dir="$HOME/hymapper2o_scans" ;;
        3) new_dir="$HOME/Desktop/hymapper2o_scans" ;;
        4) new_dir="$(pwd)/hymapper2o_scans" ;;
        0) return ;;
        *)
            echo -e "${RED}Invalid option.${NC}"
            sleep 1
            return
            ;;
    esac

    # Expand ~ if user typed it manually
    new_dir="${new_dir/#\~/$HOME}"

    # Try to create the directory
    if mkdir -p "$new_dir" 2>/dev/null; then
        OUTPUT_DIR="$new_dir"
        # If CSV is active, move the active CSV file to the new location
        if [ "$CSV_MODE" = "ON" ] && [ -f "$CSV_FILE" ]; then
            local new_csv="$OUTPUT_DIR/$(basename "$CSV_FILE")"
            mv "$CSV_FILE" "$new_csv" 2>/dev/null && CSV_FILE="$new_csv"
        fi
        echo -e "\n${GREEN}\u2713 Output directory updated:${NC}"
        echo -e "  ${CYAN}$OUTPUT_DIR${NC}"
        echo -e "\n${WHITE}All future saves (scans, reports, exports) will go here.${NC}"
    else
        echo -e "\n${RED}\u2717 Could not create directory: $new_dir${NC}"
        echo -e "${YELLOW}Check permissions and try again. Keeping current directory.${NC}"
    fi
    sleep 2
}

################################################################################
# System Check Functions
################################################################################

check_requirements() {
    if ! command -v nmap &> /dev/null; then
        echo -e "${RED}Error: Nmap is not installed!${NC}"
        echo -e "${YELLOW}Install it with: sudo apt install nmap${NC}"
        exit 1
    fi
    
    if [ "$EUID" -ne 0 ]; then
        echo -e "${YELLOW}Warning: Not running as root. Some scan types may not work.${NC}"
        echo -e "${YELLOW}Run with sudo for full functionality.${NC}\n"
        sleep 2
    fi
}

################################################################################
# Host Discovery Functions
################################################################################

show_host_discovery() {
    while true; do
        show_banner
        echo -e "${YELLOW}${BOLD}═══ Host Discovery Scans ═══${NC}\n"
        echo -e "${CYAN}Current Target: ${WHITE}$TARGET_IP${NC}\n"
        
        echo -e "${BOLD}${WHITE}Select a host discovery scan:${NC}\n"
        
        echo -e "${GREEN}[1]${NC} Ping Scan (ICMP Only)"
        echo -e "    ${CYAN}Command:${NC} nmap -sn -PE --send-ip <target>"
        echo ""
        echo -e "${GREEN}[2]${NC} Default Discovery (Auto)"
        echo -e "    ${CYAN}Command:${NC} nmap -sn <target>"
        echo ""
        echo -e "${GREEN}[3]${NC} ARP Scan (Local Network Only)"
        echo -e "    ${CYAN}Command:${NC} nmap -PR -sn <target>"
        echo ""
        echo -e "${GREEN}[4]${NC} TCP SYN Discovery"
        echo -e "    ${CYAN}Command:${NC} nmap -PS80,443,22 -sn <target>"
        echo ""
        echo -e "${GREEN}[5]${NC} TCP ACK Discovery"
        echo -e "    ${CYAN}Command:${NC} nmap -PA80,443,3389 -sn <target>"
        echo ""
        echo -e "${GREEN}[6]${NC} UDP Discovery"
        echo -e "    ${CYAN}Command:${NC} nmap -PU53,161 -sn <target>"
        echo ""
        echo -e "${GREEN}[7]${NC} Aggressive Discovery"
        echo -e "    ${CYAN}Command:${NC} nmap -sn -PE -PS80,443 -PA3389 -PU40125 <target>"
        echo ""
        echo -e "${GREEN}[8]${NC} List Scan (No Ping)"
        echo -e "    ${CYAN}Command:${NC} nmap -sL <target>"
        echo ""
        echo -e "${GREEN}[9]${NC} No Ping + Port Scan"
        echo -e "    ${CYAN}Command:${NC} nmap -Pn -F <target>"
        echo ""
        echo -e "${GREEN}[10]${NC} Fast Network Sweep"
        echo -e "    ${CYAN}Command:${NC} nmap -sn -T4 <target>"
        echo ""
        echo -e "${MAGENTA}[11]${NC} Alternative Tools (arp-scan, netdiscover, fping)"
        echo ""
        echo -e "${CYAN}[12]${NC} Change Target (For subnet/range)"
        echo -e "${RED}[0]${NC} Back to Main Menu"
        echo ""
        
        read -p "Select scan [0-12]: " scan_choice
        
        case $scan_choice in
            1) execute_discovery_scan "nmap -sn -PE --send-ip" ;;
            2) execute_discovery_scan "nmap -sn" ;;
            3) execute_discovery_scan "nmap -PR -sn" ;;
            4) execute_discovery_scan "nmap -PS80,443,22 -sn" ;;
            5) execute_discovery_scan "nmap -PA80,443,3389 -sn" ;;
            6) execute_discovery_scan "nmap -PU53,161 -sn" ;;
            7) execute_discovery_scan "nmap -sn -PE -PS80,443 -PA3389 -PU40125" ;;
            8) execute_discovery_scan "nmap -sL" ;;
            9) 
                echo -e "${RED}⚠️  WARNING: This will assume ALL IPs in range are online!${NC}"
                read -p "Continue anyway? (y/n): " confirm
                if [[ $confirm =~ ^[Yy]$ ]]; then
                    execute_discovery_scan "nmap -Pn -F"
                fi
                ;;
            10) execute_discovery_scan "nmap -sn -T4" ;;
            11) show_alternative_tools ;;
            12) get_target_input ;;
            0) return ;;
            *) echo -e "${RED}Invalid option!${NC}"; sleep 1 ;;
        esac
    done
}

show_alternative_tools() {
    show_banner
    echo -e "${YELLOW}${BOLD}═══ Alternative Discovery Tools ═══${NC}\n"
    echo -e "${CYAN}Current Target: ${WHITE}$TARGET_IP${NC}\n"
    
    echo -e "${GREEN}[1]${NC} arp-scan (Local Network)"
    echo -e "${GREEN}[2]${NC} netdiscover (Interactive)"
    echo -e "${GREEN}[3]${NC} fping (Fast Ping with Details)"
    echo -e "${GREEN}[4]${NC} masscan (Ultra Fast)"
    echo -e "${GREEN}[5]${NC} ping (Manual Check)"
    echo -e "${RED}[0]${NC} Back to Discovery Menu"
    echo ""
    
    read -p "Select tool [0-5]: " tool_choice
    
    case $tool_choice in
        1)
            if command -v arp-scan &> /dev/null; then
                echo -e "\n${YELLOW}Running arp-scan...${NC}\n"
                sudo arp-scan -l
                echo -e "\n${GREEN}Scan completed!${NC}"
            else
                echo -e "\n${RED}arp-scan not installed! Install with: sudo apt install arp-scan${NC}"
            fi
            read -p "Press Enter to continue..."
            ;;
        2)
            if command -v netdiscover &> /dev/null; then
                echo -e "\n${YELLOW}Starting netdiscover (Press Ctrl+C to stop)...${NC}\n"
                sudo netdiscover -r "$TARGET_IP"
            else
                echo -e "\n${RED}netdiscover not installed! Install with: sudo apt install netdiscover${NC}"
                read -p "Press Enter to continue..."
            fi
            ;;
        3)
            if command -v fping &> /dev/null; then
                echo -e "\n${YELLOW}${BOLD}═══ Enhanced fping Discovery ═══${NC}\n"
                LIVE_HOSTS=$(fping -a -g "$TARGET_IP" 2>/dev/null)
                if [ -z "$LIVE_HOSTS" ]; then
                    echo -e "${RED}No hosts responded to ping!${NC}"
                else
                    HOST_COUNT=$(echo "$LIVE_HOSTS" | wc -l)
                    echo -e "${GREEN}✓ Found $HOST_COUNT live host(s)!${NC}\n"
                    echo -e "${WHITE}${BOLD}IP Address       Latency    Hostname${NC}"
                    echo -e "${WHITE}──────────────────────────────────────────────${NC}"
                    echo "$LIVE_HOSTS" | while read -r ip; do
                        latency=$(fping -c 1 -q "$ip" 2>&1 | grep -oP '\d+\.\d+/\d+\.\d+/\d+\.\d+' | cut -d'/' -f2)
                        if command -v host &> /dev/null; then
                            hostname=$(host "$ip" 2>/dev/null | grep "domain name pointer" | awk '{print $NF}' | sed 's/\.$//')
                            [ -z "$hostname" ] && hostname="${CYAN}(no hostname)${NC}" || hostname="${GREEN}$hostname${NC}"
                        else
                            hostname="${CYAN}(host tool not available)${NC}"
                        fi
                        if [ ! -z "$latency" ]; then
                            printf "${WHITE}%-16s ${YELLOW}%-10s ${NC}%b\n" "$ip" "${latency}ms" "$hostname"
                        else
                            printf "${WHITE}%-16s ${YELLOW}%-10s ${NC}%b\n" "$ip" "N/A" "$hostname"
                        fi
                    done
                    echo -e "\n${GREEN}${BOLD}Total: $HOST_COUNT hosts${NC}"
                fi
                echo -e "\n${GREEN}Scan completed!${NC}"
            else
                echo -e "\n${RED}fping not installed! Install with: sudo apt install fping${NC}"
            fi
            read -p "Press Enter to continue..."
            ;;
        4)
            if command -v masscan &> /dev/null; then
                echo -e "\n${YELLOW}Running masscan...${NC}\n"
                sudo masscan "$TARGET_IP" -p80,443,22 --rate 1000
                echo -e "\n${GREEN}Scan completed!${NC}"
            else
                echo -e "\n${RED}masscan not installed! Install with: sudo apt install masscan${NC}"
            fi
            read -p "Press Enter to continue..."
            ;;
        5)
            echo -e "\n${CYAN}Enter single IP to ping:${NC}"
            read -p "> " ping_target
            if [ ! -z "$ping_target" ]; then
                ping -c 4 "$ping_target"
                echo -e "\n${GREEN}Ping completed!${NC}"
            fi
            read -p "Press Enter to continue..."
            ;;
        0) return ;;
        *) echo -e "${RED}Invalid option!${NC}"; sleep 1 ;;
    esac
    
    show_alternative_tools
}

execute_discovery_scan() {
    local base_cmd="$1"
    local full_cmd="$base_cmd $TARGET_IP"
    
    # Always create temp XML behind the scenes for ExploitFinder integration
    local xml_temp_file="/tmp/hymapper2o_discovery_${TARGET_IP//[.\/]/_}_$(date +%Y%m%d_%H%M%S).xml"
    full_cmd="$full_cmd -oX $xml_temp_file"
    
    echo ""
    echo -e "${YELLOW}Executing:${NC} ${WHITE}${base_cmd} ${TARGET_IP}${NC}\n"
    sleep 1

    scan_output=$(eval "$full_cmd" 2>&1 | tee /dev/tty)
    
    if [ "$CSV_MODE" = "ON" ]; then
        parse_and_save_nmap_output "$scan_output" "$TARGET_IP" "Discovery_Scan"
        echo -e "\n${GREEN}✓ Results saved to CSV: $CSV_FILE${NC}"
    fi
    
    echo ""
    echo -e "${GREEN}Scan completed!${NC}"

    # Offer ExploitFinder analysis on the XML, or clean up
    if [ -f "$xml_temp_file" ]; then
        post_scan_exploitfinder_menu "$xml_temp_file" "$TARGET_IP"
    fi

    read -p "Press Enter to continue..."
}

################################################################################
# NSE Scripts Guide
################################################################################

show_nse_scripts_guide() {
    show_banner
    echo -e "${YELLOW}${BOLD}═══ Nmap Scripting Engine (NSE) Guide ═══${NC}\n"
    
    echo -e "${WHITE}[1]${NC} What are NSE Scripts?"
    echo -e "${WHITE}[2]${NC} How to Find NSE Scripts"
    echo -e "${WHITE}[3]${NC} How to Use NSE Scripts"
    echo -e "${WHITE}[4]${NC} Built-in Script Examples"
    echo -e "${WHITE}[5]${NC} How to Write Your Own Scripts"
    echo -e "${WHITE}[6]${NC} Useful Script Resources"
    echo -e "${RED}[0]${NC} Back to Main Menu"
    echo ""
    
    read -p "Select option: " nse_choice
    
    case $nse_choice in
        1) show_nse_what ;;
        2) show_nse_find ;;
        3) show_nse_use ;;
        4) show_nse_examples ;;
        5) show_nse_write ;;
        6) show_nse_resources ;;
        0) return ;;
        *) echo -e "${RED}Invalid option!${NC}"; sleep 1 ;;
    esac
    
    show_nse_scripts_guide
}

show_nse_what() {
    show_banner
    echo -e "${YELLOW}${BOLD}═══ What are NSE Scripts? ═══${NC}\n"
    (
    echo -e "${CYAN}${BOLD}Nmap Scripting Engine (NSE)${NC}"
    echo "NSE is one of Nmap's most powerful features. It allows users to write"
    echo "and share scripts that automate various networking tasks."
    echo ""
    echo -e "${GREEN}${BOLD}What can NSE scripts do?${NC}"
    echo "  • Advanced version detection"
    echo "  • Vulnerability detection and exploitation"
    echo "  • Backdoor detection"
    echo "  • Brute force authentication"
    echo "  • Network discovery"
    echo "  • Malware detection"
    echo ""
    echo -e "${YELLOW}${BOLD}Script Categories:${NC}"
    echo "  auth, broadcast, brute, default, discovery, dos,"
    echo "  exploit, external, fuzzer, intrusive, malware,"
    echo "  safe, version, vuln"
    echo ""
    ) | less -R
    read -p "Press Enter to return to NSE menu..."
}

show_nse_find() {
    show_banner
    echo -e "${YELLOW}${BOLD}═══ How to Find NSE Scripts ═══${NC}\n"
    (
    echo "Scripts are stored in: /usr/share/nmap/scripts/"
    echo ""
    echo "List all scripts:   ls /usr/share/nmap/scripts/"
    echo "Search HTTP scripts: ls /usr/share/nmap/scripts/ | grep http"
    echo "Search vuln scripts: ls /usr/share/nmap/scripts/ | grep vuln"
    echo ""
    echo "Get script help:     nmap --script-help http*"
    echo "Update database:     sudo nmap --script-updatedb"
    echo ""
    echo "Official docs: https://nmap.org/nsedoc/"
    echo ""
    ) | less -R
    read -p "Press Enter to return to NSE menu..."
}

show_nse_use() {
    show_banner
    echo -e "${YELLOW}${BOLD}═══ How to Use NSE Scripts ═══${NC}\n"
    (
    echo "Basic usage: nmap --script <script-name> <target>"
    echo ""
    echo "Examples:"
    echo "  nmap --script http-title 192.168.1.1"
    echo "  nmap --script http-title,http-headers 192.168.1.1"
    echo "  nmap --script vuln 192.168.1.1"
    echo "  nmap -sC 192.168.1.1  (= --script=default)"
    echo "  nmap --script \"http-*\" 192.168.1.1"
    echo "  nmap --script \"http-* and not http-brute\" 192.168.1.1"
    echo ""
    echo "Script arguments: --script-args userdb=users.txt,passdb=pass.txt"
    echo ""
    ) | less -R
    read -p "Press Enter to return to NSE menu..."
}

show_nse_examples() {
    show_banner
    echo -e "${YELLOW}${BOLD}═══ Built-in Script Examples ═══${NC}\n"
    (
    echo "VULNERABILITY DETECTION:"
    echo "  nmap -p 80,443 --script http-vuln-* <target>"
    echo "  nmap -p 445 --script smb-vuln-* <target>"
    echo "  nmap -p 443 --script ssl-heartbleed,ssl-poodle <target>"
    echo ""
    echo "INFORMATION GATHERING:"
    echo "  nmap -p 80 --script http-title,http-headers,http-enum <target>"
    echo "  nmap -p 53 --script dns-brute <target>"
    echo "  nmap -p 445 --script smb-enum-shares,smb-enum-users <target>"
    echo ""
    echo "AUTHENTICATION TESTING:"
    echo "  nmap -p 22 --script ssh-auth-methods <target>"
    echo "  nmap -p 21 --script ftp-anon <target>"
    echo ""
    echo "WEB APPLICATION:"
    echo "  nmap -p 80 --script http-sql-injection <target>"
    echo "  nmap -p 80 --script http-wordpress-* <target>"
    echo ""
    ) | less -R
    read -p "Press Enter to return to NSE menu..."
}

show_nse_write() {
    show_banner
    echo -e "${YELLOW}${BOLD}═══ Writing Your Own NSE Scripts ═══${NC}\n"
    (
    echo "NSE scripts are written in Lua."
    echo ""
    echo "Basic Template:"
    echo "  description = [[ Your script description ]]"
    echo "  author = \"Your Name\""
    echo "  categories = {\"discovery\", \"safe\"}"
    echo "  portrule = shortport.http"
    echo "  action = function(host, port)"
    echo "    local response = http.get(host, port, \"/\")"
    echo "    return \"Result: \" .. response.status"
    echo "  end"
    echo ""
    echo "Save to: /usr/share/nmap/scripts/your-script.nse"
    echo "Update DB: sudo nmap --script-updatedb"
    echo "Test: nmap --script your-script <target>"
    echo ""
    echo "Resources: https://nmap.org/book/nse-tutorial.html"
    echo ""
    ) | less -R
    read -p "Press Enter to return to NSE menu..."
}

show_nse_resources() {
    show_banner
    echo -e "${YELLOW}${BOLD}═══ NSE Resources ═══${NC}\n"
    (
    echo "OFFICIAL DOCUMENTATION:"
    echo "  https://nmap.org/book/nse.html"
    echo "  https://nmap.org/nsedoc/"
    echo ""
    echo "GITHUB:"
    echo "  https://github.com/nmap/nmap/tree/master/scripts"
    echo "  https://github.com/vulnersCom/nmap-vulners"
    echo "  https://github.com/scipag/vulscan"
    echo ""
    echo "LOCAL SCRIPTS: /usr/share/nmap/scripts/"
    echo "SCRIPT DB: /usr/share/nmap/scripts/script.db"
    echo ""
    ) | less -R
    read -p "Press Enter to return to NSE menu..."
}

################################################################################
# ExploitFinder Integration Functions
################################################################################

check_python_deps() {
    if ! command -v python3 &> /dev/null; then
        echo -e "${RED}Error: Python3 is not installed!${NC}"
        echo -e "${YELLOW}Install it with: sudo apt install python3 python3-pip${NC}"
        return 1
    fi
    return 0
}

run_exploitfinder_cmd() {
    if ! check_python_deps; then
        read -p "Press Enter to continue..."
        return 1
    fi
    
    local ef_main="$EXPLOITFINDER_DIR/main.py"
    if [ ! -f "$ef_main" ]; then
        echo -e "${RED}ExploitFinder not found at: $ef_main${NC}"
        echo -e "${YELLOW}Run the install script to set up dependencies.${NC}"
        read -p "Press Enter to continue..."
        return 1
    fi
    
    # Check if venv exists and use it
    local python_cmd="python3"
    if [ -f "$EXPLOITFINDER_DIR/venv/bin/python" ]; then
        python_cmd="$EXPLOITFINDER_DIR/venv/bin/python"
    fi
    
    # Run the command
    cd "$EXPLOITFINDER_DIR"
    $python_cmd "$ef_main" "$@"
    local exit_code=$?
    cd "$SCRIPT_DIR"
    
    return $exit_code
}

################################################################################
# ExploitFinder Menu Functions
################################################################################

ef_search_exploits() {
    show_banner
    echo -e "${RED}${BOLD}═══ Search Exploits (ExploitDB) ═══${NC}\n"
    
    echo -e "${CYAN}Enter search term (e.g., vsftpd 2.3.4, apache, ssh):${NC}"
    read -p "> " search_query
    
    if [ -z "$search_query" ]; then
        echo -e "${RED}No search term provided!${NC}"
        read -p "Press Enter to continue..."
        return
    fi
    
    echo ""
    echo -e "${YELLOW}Options:${NC}"
    echo -e "${GREEN}[1]${NC} Basic search"
    echo -e "${GREEN}[2]${NC} Search with Metasploit modules"
    echo -e "${GREEN}[3]${NC} Search with MSF exploitation commands"
    echo -e "${GREEN}[4]${NC} Search + export to JSON"
    echo -e "${GREEN}[5]${NC} Search + export to HTML"
    echo -e "${GREEN}[6]${NC} Search + export to PDF"
    echo ""
    
    read -p "Select [1-6]: " search_opt
    
    local extra_args=""
    case $search_opt in
        1) extra_args="" ;;
        2) extra_args="--metasploit" ;;
        3) 
            extra_args="--show-msf-commands"
            if [ ! -z "$TARGET_IP" ]; then
                extra_args="$extra_args --target-ip $TARGET_IP"
            fi
            ;;
        4) 
            mkdir -p "$OUTPUT_DIR"
            extra_args="--format json --output $OUTPUT_DIR/exploits_$(date +%Y%m%d_%H%M%S).json"
            ;;
        5) 
            mkdir -p "$OUTPUT_DIR"
            extra_args="--format html --output $OUTPUT_DIR/exploits_$(date +%Y%m%d_%H%M%S).html"
            ;;
        6) 
            mkdir -p "$OUTPUT_DIR"
            extra_args="--format pdf --output $OUTPUT_DIR/exploits_$(date +%Y%m%d_%H%M%S).pdf"
            ;;
        *) extra_args="" ;;
    esac
    
    echo ""
    run_exploitfinder_cmd "search" "$search_query" "--no-banner" $extra_args
    
    echo ""
    read -p "Press Enter to continue..."
}

ef_cve_search() {
    show_banner
    echo -e "${RED}${BOLD}═══ CVE Database Lookup ═══${NC}\n"
    
    echo -e "${YELLOW}Search by:${NC}"
    echo -e "${GREEN}[1]${NC} CVE ID (e.g., CVE-2023-1234)"
    echo -e "${GREEN}[2]${NC} Keyword (e.g., apache, buffer overflow)"
    echo -e "${GREEN}[3]${NC} Product name (e.g., openssh)"
    echo ""
    
    read -p "Select [1-3]: " cve_opt
    
    local cve_args=""
    case $cve_opt in
        1)
            echo -e "${CYAN}Enter CVE ID:${NC}"
            read -p "> " cve_id
            [ -z "$cve_id" ] && return
            cve_args="--id $cve_id"
            ;;
        2)
            echo -e "${CYAN}Enter keyword:${NC}"
            read -p "> " keyword
            [ -z "$keyword" ] && return
            cve_args="--keyword $keyword"
            ;;
        3)
            echo -e "${CYAN}Enter product name:${NC}"
            read -p "> " product
            [ -z "$product" ] && return
            cve_args="--product $product"
            echo -e "${CYAN}Enter vendor (optional, press Enter to skip):${NC}"
            read -p "> " vendor
            [ ! -z "$vendor" ] && cve_args="$cve_args --vendor $vendor"
            ;;
        *) return ;;
    esac
    
    echo ""
    echo -e "${YELLOW}Additional filters (press Enter to skip):${NC}"
    echo -e "${CYAN}Minimum CVSS score (0-10):${NC}"
    read -p "> " cvss_min
    [ ! -z "$cvss_min" ] && cve_args="$cve_args --cvss-min $cvss_min"
    
    echo -e "${CYAN}Severity (none/low/medium/high/critical):${NC}"
    read -p "> " severity
    [ ! -z "$severity" ] && cve_args="$cve_args --severity $severity"
    
    echo ""
    run_exploitfinder_cmd "cve-search" "--no-banner" $cve_args
    
    echo ""
    read -p "Press Enter to continue..."
}

ef_nmap_xml() {
    show_banner
    echo -e "${RED}${BOLD}═══ Parse Nmap XML & Find Exploits ═══${NC}\n"
    
    echo -e "${CYAN}Enter path to Nmap XML file:${NC}"
    echo -e "${YELLOW}Tip: Use Standard Scans option [42] to scan + auto-search${NC}"
    echo ""
    
    # Show recent XML files if any
    if [ -d "$OUTPUT_DIR" ]; then
        local xml_files=$(ls -t "$OUTPUT_DIR"/*.xml 2>/dev/null | head -5)
        if [ ! -z "$xml_files" ]; then
            echo -e "${WHITE}Recent XML files in $OUTPUT_DIR:${NC}"
            echo "$xml_files" | nl -w2 -s'. '
            echo ""
        fi
    fi
    
    read -p "> " xml_path
    
    if [ -z "$xml_path" ] || [ ! -f "$xml_path" ]; then
        echo -e "${RED}File not found: $xml_path${NC}"
        read -p "Press Enter to continue..."
        return
    fi
    
    echo ""
    echo -e "${YELLOW}Options:${NC}"
    echo -e "${GREEN}[1]${NC} Parse services only"
    echo -e "${GREEN}[2]${NC} Parse + auto-search exploits"
    echo -e "${GREEN}[3]${NC} Parse + search + Metasploit commands"
    echo -e "${GREEN}[4]${NC} Parse + search + export PDF report"
    echo ""
    
    read -p "Select [1-4]: " xml_opt
    
    local xml_args=""
    case $xml_opt in
        1) xml_args="" ;;
        2) xml_args="--auto-search" ;;
        3) 
            xml_args="--auto-search --show-msf-commands"
            [ ! -z "$TARGET_IP" ] && xml_args="$xml_args --target-ip $TARGET_IP"
            ;;
        4) 
            mkdir -p "$OUTPUT_DIR"
            xml_args="--auto-search --format pdf --output $OUTPUT_DIR/nmap_report_$(date +%Y%m%d_%H%M%S).pdf"
            ;;
        *) xml_args="--auto-search" ;;
    esac
    
    echo ""
    run_exploitfinder_cmd "nmap-xml" "$xml_path" "--no-banner" $xml_args
    
    echo ""
    read -p "Press Enter to continue..."
}

ef_vulners_search() {
    show_banner
    echo -e "${RED}${BOLD}═══ Vulners Database Search ═══${NC}\n"
    
    echo -e "${CYAN}Enter search term:${NC}"
    read -p "> " vulners_query
    
    if [ -z "$vulners_query" ]; then
        echo -e "${RED}No search term provided!${NC}"
        read -p "Press Enter to continue..."
        return
    fi
    
    echo -e "${CYAN}Max results (default 20):${NC}"
    read -p "> " max_results
    [ -z "$max_results" ] && max_results="20"
    
    echo ""
    run_exploitfinder_cmd "vulners-search" "$vulners_query" "--no-banner" "--max" "$max_results"
    
    echo ""
    read -p "Press Enter to continue..."
}

ef_generate_pdf() {
    show_banner
    echo -e "${RED}${BOLD}═══ Generate PDF Vulnerability Report ═══${NC}\n"
    
    echo -e "${YELLOW}Report sources:${NC}"
    echo -e "${GREEN}[1]${NC} From search term"
    echo -e "${GREEN}[2]${NC} From CVE ID"
    echo -e "${GREEN}[3]${NC} From Nmap XML file"
    echo -e "${GREEN}[4]${NC} Combined (search + Vulners)"
    echo ""
    
    read -p "Select [1-4]: " pdf_opt
    
    mkdir -p "$OUTPUT_DIR"
    local output_file="$OUTPUT_DIR/vuln_report_$(date +%Y%m%d_%H%M%S).pdf"
    local pdf_args="--output $output_file"
    
    case $pdf_opt in
        1)
            echo -e "${CYAN}Enter search term:${NC}"
            read -p "> " search_term
            [ -z "$search_term" ] && return
            pdf_args="$pdf_args --search $search_term"
            ;;
        2)
            echo -e "${CYAN}Enter CVE ID:${NC}"
            read -p "> " cve_id
            [ -z "$cve_id" ] && return
            pdf_args="$pdf_args --cve $cve_id"
            ;;
        3)
            echo -e "${CYAN}Enter Nmap XML file path:${NC}"
            read -p "> " xml_file
            [ -z "$xml_file" ] || [ ! -f "$xml_file" ] && { echo -e "${RED}File not found!${NC}"; read -p "Press Enter..."; return; }
            pdf_args="$pdf_args --xml $xml_file"
            ;;
        4)
            echo -e "${CYAN}Enter search term:${NC}"
            read -p "> " search_term
            [ -z "$search_term" ] && return
            pdf_args="$pdf_args --search $search_term --vulners"
            ;;
        *) return ;;
    esac
    
    echo ""
    run_exploitfinder_cmd "generate-pdf" "--no-banner" $pdf_args
    
    echo ""
    read -p "Press Enter to continue..."
}

ef_metasploit_finder() {
    show_banner
    echo -e "${RED}${BOLD}═══ Metasploit Module Finder ═══${NC}\n"
    
    echo -e "${WHITE}Search for exploits with real Metasploit modules.${NC}\n"
    
    echo -e "${CYAN}Enter search term (service or software name):${NC}"
    read -p "> " msf_query
    
    if [ -z "$msf_query" ]; then
        echo -e "${RED}No search term provided!${NC}"
        read -p "Press Enter to continue..."
        return
    fi
    
    local msf_args="--metasploit --show-msf-commands --no-banner"
    if [ ! -z "$TARGET_IP" ]; then
        msf_args="$msf_args --target-ip $TARGET_IP"
    fi
    
    echo ""
    run_exploitfinder_cmd "search" "$msf_query" $msf_args
    
    echo ""
    read -p "Press Enter to continue..."
}

ef_advanced_filter() {
    show_banner
    echo -e "${RED}${BOLD}═══ Advanced Exploit Filter (Presets) ═══${NC}\n"
    
    echo -e "${WHITE}Available filter presets:${NC}\n"
    echo -e "${RED}[1]${NC} Critical    - CVSS 9.0+ vulnerabilities with exploits"
    echo -e "${RED}[2]${NC} RCE         - Remote Code Execution vulnerabilities"
    echo -e "${RED}[3]${NC} Web         - Web application vulnerabilities"
    echo -e "${RED}[4]${NC} Metasploit  - Only exploits with MSF modules"
    echo -e "${RED}[5]${NC} Recent      - Last 30 days vulnerabilities"
    echo -e "${RED}[6]${NC} PrivEsc     - Privilege escalation exploits"
    echo -e "${GREEN}[7]${NC} Custom      - Enter your own filters"
    echo ""
    
    read -p "Select [1-7]: " preset_opt
    
    echo -e "\n${CYAN}Enter search term:${NC}"
    read -p "> " filter_query
    [ -z "$filter_query" ] && return
    
    local filter_args=""
    case $preset_opt in
        1) filter_args="--preset critical" ;;
        2) filter_args="--preset rce" ;;
        3) filter_args="--preset web" ;;
        4) filter_args="--preset metasploit" ;;
        5) filter_args="--preset recent" ;;
        6) filter_args="--preset privesc" ;;
        7)
            echo -e "${CYAN}Min CVSS score (0-10, or Enter to skip):${NC}"
            read -p "> " cvss_min
            [ ! -z "$cvss_min" ] && filter_args="$filter_args --cvss-min $cvss_min"
            
            echo -e "${CYAN}Severity (none/low/medium/high/critical, or Enter to skip):${NC}"
            read -p "> " severity
            [ ! -z "$severity" ] && filter_args="$filter_args --severity $severity"
            
            echo -e "${CYAN}Recent days (show only last N days, or Enter to skip):${NC}"
            read -p "> " recent
            [ ! -z "$recent" ] && filter_args="$filter_args --recent $recent"
            
            echo -e "${CYAN}Show only verified? (y/n):${NC}"
            read -p "> " verified
            [[ "$verified" =~ ^[Yy]$ ]] && filter_args="$filter_args --verified"
            ;;
        *) return ;;
    esac
    
    echo ""
    run_exploitfinder_cmd "search" "$filter_query" "--no-banner" $filter_args
    
    echo ""
    read -p "Press Enter to continue..."
}

ef_api_management() {
    show_banner
    echo -e "${RED}${BOLD}═══ API Key Management ═══${NC}\n"
    
    echo -e "${GREEN}[1]${NC} Setup/Add API key (interactive wizard)"
    echo -e "${GREEN}[2]${NC} List stored API keys"
    echo -e "${GREEN}[3]${NC} Delete an API key"
    echo -e "${GREEN}[4]${NC} Show Vulners setup guide"
    echo -e "${RED}[0]${NC} Back"
    echo ""
    
    read -p "Select [0-4]: " api_opt
    
    case $api_opt in
        1) run_exploitfinder_cmd "api-setup" "--no-banner" ;;
        2) run_exploitfinder_cmd "api-list" "--no-banner" ;;
        3)
            echo -e "${CYAN}Enter service name to delete (vulners/shodan/censys):${NC}"
            read -p "> " service
            [ ! -z "$service" ] && run_exploitfinder_cmd "api-delete" "$service" "--yes"
            ;;
        4) run_exploitfinder_cmd "api-guide" "vulners" ;;
        0) return ;;
    esac
    
    echo ""
    read -p "Press Enter to continue..."
}

ef_system_check() {
    show_banner
    echo -e "${RED}${BOLD}═══ System & Dependency Check ═══${NC}\n"
    
    echo -e "${WHITE}${BOLD}── System Tools ──${NC}"
    
    # Check nmap
    if command -v nmap &> /dev/null; then
        nmap_ver=$(nmap --version | head -n1 | awk '{print $3}')
        echo -e "${GREEN}✓ Nmap installed${NC} (v$nmap_ver)"
    else
        echo -e "${RED}✗ Nmap not installed${NC}"
    fi
    
    # Check searchsploit
    if command -v searchsploit &> /dev/null; then
        echo -e "${GREEN}✓ searchsploit installed${NC}"
    else
        echo -e "${RED}✗ searchsploit not installed${NC} (apt install exploitdb)"
    fi
    
    # Check msfconsole
    if command -v msfconsole &> /dev/null; then
        echo -e "${GREEN}✓ Metasploit Framework installed${NC}"
    else
        echo -e "${YELLOW}✗ Metasploit Framework not installed${NC} (optional)"
    fi
    
    # Check Python
    if command -v python3 &> /dev/null; then
        py_ver=$(python3 --version 2>&1)
        echo -e "${GREEN}✓ $py_ver${NC}"
    else
        echo -e "${RED}✗ Python3 not installed${NC}"
    fi
    
    # Check optional tools
    echo ""
    echo -e "${WHITE}${BOLD}── Optional Discovery Tools ──${NC}"
    for tool in arp-scan netdiscover fping masscan; do
        if command -v "$tool" &> /dev/null; then
            echo -e "${GREEN}✓ $tool installed${NC}"
        else
            echo -e "${YELLOW}✗ $tool not installed${NC}"
        fi
    done
    
    # Check Python dependencies
    echo ""
    echo -e "${WHITE}${BOLD}── Python Dependencies ──${NC}"
    if command -v python3 &> /dev/null; then
        for pkg in typer rich requests bs4 lxml reportlab cryptography; do
            if python3 -c "import $pkg" 2>/dev/null; then
                echo -e "${GREEN}✓ $pkg${NC}"
            else
                echo -e "${RED}✗ $pkg not installed${NC}"
            fi
        done
    fi
    
    # Check privileges
    echo ""
    echo -e "${WHITE}${BOLD}── Privileges ──${NC}"
    if [ "$EUID" -eq 0 ]; then
        echo -e "${GREEN}✓ Running as root - full functionality${NC}"
    else
        echo -e "${YELLOW}⚠ Running as user - some features limited${NC}"
        echo -e "${CYAN}  Run with: sudo hymapper2o${NC}"
    fi
    
    # Run ExploitFinder system check too
    echo ""
    echo -e "${WHITE}${BOLD}── ExploitFinder System Check ──${NC}"
    run_exploitfinder_cmd "system-check" 2>/dev/null
    
    echo ""
    read -p "Press Enter to continue..."
}

################################################################################
# About
################################################################################

show_about() {
    show_banner
    echo -e "${YELLOW}${BOLD}═══ About Hymapper 2.0 ═══${NC}\n"
    
    echo -e "${CYAN}${BOLD}Hymapper 2.0${NC}"
    echo -e "${WHITE}Creator: ${GREEN}Dhype7${NC}\n"
    
    echo -e "${WHITE}Description:${NC}"
    echo "Hymapper 2.0 is the ultimate all-in-one network security toolkit."
    echo "It combines the ease-of-use of Hymapper's Nmap interface with the"
    echo "powerful vulnerability discovery capabilities of ExploitFinder."
    echo ""
    
    echo -e "${WHITE}NMAP Features (from Hymapper):${NC}"
    echo "✓ 40 pre-configured standard scans categorized by effectiveness"
    echo "✓ 12 advanced host discovery methods"
    echo "✓ Alternative discovery tools (arp-scan, netdiscover, fping, masscan)"
    echo "✓ Custom scan builder with categorized flags (80+ options)"
    echo "✓ NSE scripts guide with categorized script examples"
    echo "✓ CSV export functionality for scan results"
    echo "✓ Detailed descriptions for every flag and scan type"
    echo ""
    
    echo -e "${WHITE}EXPLOIT Features (from ExploitFinder):${NC}"
    echo "✓ ExploitDB search with advanced filtering"
    echo "✓ CVE database lookup (NIST NVD API)"
    echo "✓ Nmap XML parsing → automatic exploit discovery"
    echo "✓ Vulners API integration for enhanced data"
    echo "✓ Real-time Metasploit module mapping"
    echo "✓ Ready-to-use Metasploit exploitation commands"
    echo "✓ Professional PDF vulnerability reports"
    echo "✓ HTML/JSON/PDF export formats"
    echo "✓ Secure API key management (encrypted)"
    echo "✓ Advanced filtering presets (critical, RCE, web, privesc)"
    echo ""
    
    echo -e "${WHITE}NEW in 2.0:${NC}"
    echo "✓ Scan & Auto-Search: Nmap scan → auto exploit search"
    echo "✓ Unified menu system for all features"
    echo "✓ Single installation for everything"
    echo ""
    
    echo -e "${WHITE}Requirements:${NC}"
    echo "• Nmap (required)"
    echo "• Python 3.8+ (required for exploit features)"
    echo "• searchsploit / exploit-db (required for exploit search)"
    echo "• Root/sudo privileges (recommended)"
    echo "• Optional: arp-scan, netdiscover, fping, masscan, metasploit"
    echo ""
    
    echo -e "${WHITE}Usage:${NC}"
    echo "  sudo hymapper2o       - Run from anywhere (after install)"
    echo "  sudo bash hymapper2o.sh - Run from script directory"
    echo ""
    
    echo -e "${YELLOW}Always ensure you have permission before scanning any target!${NC}"
    echo -e "${RED}Unauthorized scanning may be illegal in your jurisdiction.${NC}"
    echo ""
    
    read -p "Press Enter to continue..."
}

################################################################################
# Main Program Flow
################################################################################

main() {
    check_requirements
    
    # Get target configuration first
    get_target_input
    
    # Main menu loop
    while true; do
        show_banner
        echo -e "${CYAN}Target: ${WHITE}$TARGET_IP${NC}"
        if [ ! -z "$TARGET_PORT" ]; then
            echo -e "${CYAN}Port(s): ${WHITE}$TARGET_PORT${NC}"
        fi
        echo ""
        show_menu
        
        read -p "Enter your choice: " choice
        
        case $choice in
            # Nmap Scanning
            1) show_standard_scans ;;
            2) show_host_discovery ;;
            3) show_custom_scan_builder ;;
            4) show_all_flag_descriptions ;;
            5) show_about ;;
            6) show_nse_scripts_guide ;;

            # ExploitFinder
            7)  ef_search_exploits ;;
            8)  ef_cve_search ;;
            9)  ef_nmap_xml ;;
            10) ef_vulners_search ;;
            11) ef_generate_pdf ;;
            12) ef_metasploit_finder ;;
            13) ef_advanced_filter ;;
            14) ef_api_management ;;
            15) ef_system_check ;;

            # Settings
            16) get_target_input ;;
            17) toggle_csv_mode ;;
            18) view_csv_files ;;
            19) change_output_dir ;;
            
            0) 
                echo -e "\n${GREEN}Thank you for using Hymapper 2.0!${NC}"
                echo -e "${CYAN}Creator: Nurunim-Co | lead developer: Dhype7${NC}\n"
                if [ "$CSV_MODE" = "ON" ] && [ -f "$CSV_FILE" ]; then
                    echo -e "${GREEN}CSV file saved: $CSV_FILE${NC}"
                fi
                echo -e "${YELLOW}Remember: Always scan responsibly and legally!${NC}\n"
                exit 0
                ;;
            *) 
                echo -e "${RED}Invalid option! Please try again.${NC}"
                sleep 2
                ;;
        esac
    done
}

# Run the main program
main
