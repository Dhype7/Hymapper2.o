# Hymapper 2.0

<p align="center">
  <strong>The Ultimate Network Security Toolkit</strong><br>
  Nmap Scanning · Exploit Discovery · CVE Lookup · Metasploit Integration · PDF Reporting
</p>

<p align="center">
  Created by <strong>Nurunim</strong>
  Lead developer <strong>Dhype7</strong>
</p>

---

## Overview

Hymapper 2.0 is a unified, menu-driven network security toolkit that combines two powerful tools into a single interface:

- **Hymapper** — an interactive Nmap front-end with 40+ pre-configured scans, a custom scan builder, host discovery, and NSE script guidance.
- **ExploitFinder** — a Python-based exploit intelligence engine that searches ExploitDB, NIST NVD, Metasploit, and Vulners, and generates professional vulnerability reports.

Everything is accessible from one terminal menu. No manual switching between tools required.

---

## Features

### Nmap Scanning
| Feature | Description |
|---|---|
| 40 Standard Scans | Categorized by depth: Pro, Good, Mid, Fast, Basic |
| 12 Host Discovery Methods | ICMP, ARP, TCP SYN/ACK, UDP, aggressive, and more |
| Custom Scan Builder | Interactive builder with 80+ categorized Nmap flags |
| Alternative Discovery Tools | arp-scan, netdiscover, fping, masscan |
| NSE Scripts Guide | Categorized examples, templates, and reference links |
| Scan & Auto-Search | Run a scan → instantly search exploits for every found service |
| CSV Export | Automatically save scan results to CSV for further analysis |
| Flag Descriptions | Inline descriptions for every Nmap option |

### Exploit Discovery
| Feature | Description |
|---|---|
| ExploitDB Search | Full-text search via searchsploit with advanced filtering |
| CVE Lookup | Query NIST NVD by CVE ID, keyword, or product name |
| Nmap XML Parsing | Feed a scan's XML output directly into exploit search |
| Vulners API | Enhanced vulnerability intelligence from Vulners database |
| Metasploit Module Finder | Map found services to real Metasploit modules |
| Advanced Filter Presets | Critical, RCE, Web, Metasploit, Recent, PrivEsc |
| Report Generation | Export results as PDF, HTML, or JSON |
| Encrypted API Keys | Secure local storage for Vulners and other API keys |

### Settings & Output
| Feature | Description |
|---|---|
| Change Output Directory | Set a custom path for all saves — scans, reports, CSVs, XMLs |
| CSV Toggle | Enable/disable auto-saving of scan results |
| Target Management | Change target IP, hostname, subnet, or range at any time |

---

## Requirements

| Dependency | Required | Purpose |
|---|---|---|
| nmap | ✅ Yes | Port scanning and service detection |
| python3 (3.8+) | ✅ Yes | ExploitFinder engine |
| searchsploit / exploitdb | ✅ Yes | ExploitDB searches |
| metasploit-framework | ⬜ Optional | Live Metasploit module lookups |
| arp-scan | ⬜ Optional | Local ARP-based host discovery |
| netdiscover | ⬜ Optional | Passive network discovery |
| fping | ⬜ Optional | Fast ping sweeps |
| masscan | ⬜ Optional | Ultra-fast port scanning |

---

## Installation

Clone the repository and run the installer as root:

```bash
git clone <repo-url>
cd Hymapper2.o
sudo bash install.sh
```

The installer will:

1. Detect your package manager (apt, dnf, pacman, or brew)
2. Install all required system dependencies with live progress
3. Create an isolated Python virtual environment for ExploitFinder
4. Install all Python packages with per-package percentage tracking
5. Set file permissions on all scripts
6. Create global commands — `hymapper` and `hymapper2o` — accessible from anywhere

---

## Usage

```bash
# Run from anywhere (recommended — requires root for full scan capability)
sudo hymapper

# Equivalent alias
sudo hymapper2o

# Run directly from the project directory
sudo bash hymapper2o.sh
```

---

## Menu Reference

```
─────────────────────────────────────────
  NMAP SCANNING
─────────────────────────────────────────
[1]   Standard Scans          (40 pre-configured scans)
[2]   Host Discovery          (12 discovery methods)
[3]   Build Your Own Scan     (Custom flag builder)
[4]   View Flag Descriptions
[5]   About Hymapper 2.0
[6]   NSE Scripts Guide

─────────────────────────────────────────
  EXPLOIT FINDER
─────────────────────────────────────────
[10]  Search Exploits         (ExploitDB)
[11]  CVE Database Lookup
[12]  Parse Nmap XML & Find Exploits
[13]  Vulners Database Search
[14]  Generate PDF Vulnerability Report
[15]  Metasploit Module Finder
[16]  Advanced Exploit Filter (Presets)
[17]  API Key Management
[18]  System & Dependency Check

─────────────────────────────────────────
  SETTINGS
─────────────────────────────────────────
[7]   Change Target
[8]   Toggle CSV Export
[9]   View CSV Files
[19]  Change Output Directory

[0]   Exit
```

---

## Output Directory

By default all output is saved to `~/hymapper2o_scans/` (or `/root/hymapper2o_scans/` when running as root). This includes:

- Nmap XML files
- CSV scan exports
- PDF vulnerability reports
- HTML reports
- JSON exports

Use **option [19]** in the main menu to change this to any path you prefer. The new directory is created automatically if it does not exist, and all subsequent saves — including any active CSV session — are immediately redirected there.

---

## Scan → Auto-Search Workflow

After every Nmap scan (standard or custom), Hymapper 2.0 offers to pass the results directly to ExploitFinder:

1. Run any scan from the menu.
2. When the scan completes, choose whether to analyze results.
3. Select from: exploit search, CVE enrichment, Metasploit modules, PDF report, or HTML report.
4. Results are saved automatically to the configured output directory.

---

## Project Structure

```
Hymapper2.o/
├── hymapper2o.sh          ← Main unified entry point
├── install.sh             ← Full installer with progress tracking
├── descriptions.sh        ← Nmap flag descriptions
├── flag_categories.sh     ← Categorized flag menus
├── custom_scan_builder.sh ← Interactive scan builder
├── README.md
└── exploitfinder/
    ├── main.py            ← Python launcher / dependency check
    ├── requirements.txt   ← Python dependencies
    └── src/
        ├── main.py        ← CLI command definitions (Typer)
        ├── core/
        │   ├── cve.py              ← NIST NVD API integration
        │   ├── exploitdb.py        ← searchsploit wrapper
        │   ├── nmap.py             ← Nmap XML parser
        │   ├── vulners.py          ← Vulners API integration
        │   ├── advanced_filter.py  ← Filter presets engine
        │   ├── metasploit_mapper.py   ← MSF module mapping
        │   └── real_metasploit_db.py  ← Live MSF search
        ├── exporters/
        │   ├── json.py    ← JSON export
        │   ├── html.py    ← HTML report generator
        │   └── pdf.py     ← PDF report (ReportLab)
        └── utils/
            ├── banner.py       ← ASCII banner
            ├── api_manager.py  ← Encrypted API key storage
            └── system_check.py ← Dependency checker
```

---

## Legal Notice

> **Only scan systems you own or have explicit written permission to test.**
> Unauthorized scanning may violate local, national, or international laws.
> The authors accept no liability for misuse of this tool.

---

## Credits

- [Nmap](https://nmap.org) — Network scanning engine
- [Exploit-DB / searchsploit](https://www.exploit-db.com) — Exploit database
- [Vulners](https://vulners.com) — Vulnerability intelligence platform
- [Metasploit Framework](https://www.metasploit.com) — Exploitation framework
- [NIST NVD](https://nvd.nist.gov) — National Vulnerability Database

---

*Hymapper 2.0 — Scan. Discover. Exploit. All in one.*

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

GNU Affero General Public License v3.0 (AGPL-3.0) — See [LICENSE](LICENSE) file.

Key implication: if you modify this software and run it over a network, you must
make your modified source code available to users of that service.

## Credits

- **Nmap** — https://nmap.org
- **ExploitDB** — https://www.exploit-db.com
- **Vulners** — https://vulners.com
- **Metasploit** — https://www.metasploit.com
- **NIST NVD** — https://nvd.nist.gov

---

*Hymapper 2.0 — Scan. Discover. Exploit. All in one.*
