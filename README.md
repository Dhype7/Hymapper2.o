# Hymapper 2.0

> **The Ultimate Network Security Toolkit** — Nmap + ExploitFinder combined into one powerful tool.

Created by **Dhype7**

---

## What is Hymapper 2.0?

Hymapper 2.0 merges **Hymapper** (an interactive Nmap wrapper with 40+ pre-configured scans) and **ExploitFinder** (a Python-based exploit/CVE discovery engine) into a single unified toolkit. Everything is accessible from one menu.

## Features

### Nmap Scanning (from Hymapper)
- **40 standard scans** categorized: Pro, Good, Mid, Fast, Basic
- **12 host discovery methods** (ICMP, ARP, TCP SYN/ACK, UDP, aggressive)
- **Custom scan builder** with 80+ categorized flags
- **Alternative tools**: arp-scan, netdiscover, fping, masscan
- **NSE scripting guide** with examples and templates
- **CSV export** for all scan results
- **Flag descriptions** for every Nmap option

### Exploit Discovery (from ExploitFinder)
- **ExploitDB search** via searchsploit with advanced filtering
- **CVE database lookup** using NIST NVD API (by ID, keyword, product)
- **Nmap XML parsing** → automatic exploit discovery for found services
- **Vulners API** integration for enhanced vulnerability data
- **Metasploit module mapping** with ready-to-use `msfconsole` commands
- **Advanced filter presets**: Critical, RCE, Web, Metasploit, Recent, PrivEsc
- **PDF/HTML/JSON** vulnerability report generation
- **Encrypted API key** management

### New in 2.0
- **Scan & Auto-Search**: Run Nmap scan → automatically search exploits for found services
- **Unified menu** — all features from one interface
- **Single install script** for everything

## Installation

```bash
git clone <repo> && cd Hymapper2.o
sudo bash install.sh
```

The installer handles:
- Nmap and system tools
- Python 3 virtual environment
- All Python dependencies (typer, rich, lxml, requests, reportlab, etc.)
- searchsploit / exploit-db
- Optional tools (arp-scan, netdiscover, fping, masscan)
- System-wide `hymapper2o` command

## Usage

```bash
# From anywhere (after install)
sudo hymapper2o

# From the project directory
sudo bash hymapper2o.sh
```

## Menu Overview

```
── NMAP SCANNING ──
[1]  Standard Scans (40 scans)
[2]  Host Discovery
[3]  Build Your Own Scan
[4]  View Flag Descriptions
[5]  About
[6]  NSE Scripts Guide

── EXPLOIT FINDER ──
[10] Search Exploits (ExploitDB)
[11] CVE Database Lookup
[12] Parse Nmap XML & Find Exploits
[13] Vulners Database Search
[14] Generate PDF Vulnerability Report
[15] Metasploit Module Finder
[16] Advanced Exploit Filter (Presets)
[17] API Key Management
[18] System & Dependency Check

── SETTINGS ──
[7]  Change Target
[8]  Toggle CSV Export
[9]  View CSV Files
[0]  Exit
```

## Highlight: Scan & Auto-Search

Option **[42]** inside Standard Scans runs an Nmap scan with XML output, then automatically feeds the results to ExploitFinder to find matching exploits and Metasploit modules for every discovered service.

## Requirements

| Tool | Required | Purpose |
|------|----------|---------|
| nmap | Yes | Port scanning & service detection |
| python3 | Yes | ExploitFinder engine |
| searchsploit | Yes | ExploitDB searches |
| metasploit | Optional | Live MSF module lookups |
| arp-scan | Optional | Local network discovery |
| netdiscover | Optional | Passive network discovery |
| fping | Optional | Fast ping sweeps |
| masscan | Optional | Ultra-fast port scanning |

## Project Structure

```
Hymapper2.o/
├── hymapper2o.sh          # Main unified script
├── install.sh             # Installation script
├── README.md              # This file
├── descriptions.sh        # Nmap flag descriptions
├── flag_categories.sh     # Categorized flag menus
├── custom_scan_builder.sh # Custom scan builder
└── exploitfinder/         # ExploitFinder Python package
    ├── main.py            # Python entry point
    ├── requirements.txt   # Python dependencies
    └── src/
        ├── main.py        # Core CLI commands
        ├── core/
        │   ├── cve.py            # CVE/NVD API
        │   ├── exploitdb.py      # ExploitDB/searchsploit
        │   ├── nmap.py           # Nmap XML parser
        │   ├── vulners.py        # Vulners API
        │   ├── advanced_filter.py # Filter engine
        │   ├── metasploit_mapper.py   # MSF mapping
        │   └── real_metasploit_db.py  # Live MSF search
        ├── exporters/
        │   ├── json.py   # JSON export
        │   ├── html.py   # HTML report
        │   └── pdf.py    # PDF report (reportlab)
        └── utils/
            ├── banner.py       # ASCII banner
            ├── api_manager.py  # Encrypted API storage
            └── system_check.py # Dependency checker
```

## License

MIT License — See LICENSE file.

## Credits

- **Nmap** — https://nmap.org
- **ExploitDB** — https://www.exploit-db.com
- **Vulners** — https://vulners.com
- **Metasploit** — https://www.metasploit.com
- **NIST NVD** — https://nvd.nist.gov

---

*Hymapper 2.0 — Scan. Discover. Exploit. All in one.*
