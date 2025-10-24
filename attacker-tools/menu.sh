#!/bin/bash

# Color codes for better UX
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Banner
clear
echo -e "${RED}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║                                                           ║"
echo "║          BACKDOOR EXPLOITATION FRAMEWORK v1.0             ║"
echo "║               Educational Purposes Only                   ║"
echo "║                                                           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

TARGET_HOST="${TARGET_HOST:-victim-app}"
TARGET_PORT="${TARGET_PORT:-80}"

echo -e "${CYAN}Target Configuration:${NC}"
echo -e "  Host: ${GREEN}$TARGET_HOST${NC}"
echo -e "  Port: ${GREEN}$TARGET_PORT${NC}"
echo ""

# Main menu
while true; do
    echo -e "${YELLOW}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${PURPLE}ATTACK SCENARIOS:${NC}"
    echo ""
    echo -e "  ${GREEN}1)${NC} Web Shell Exploitation"
    echo -e "  ${GREEN}2)${NC} Reverse Shell Attack"
    echo -e "  ${GREEN}3)${NC} File Upload Bypass"
    echo -e "  ${GREEN}4)${NC} Admin Panel Bruteforce"
    echo -e "  ${GREEN}5)${NC} Persistence Mechanism"
    echo ""
    echo -e "${PURPLE}RECONNAISSANCE:${NC}"
    echo ""
    echo -e "  ${GREEN}6)${NC} Port Scan Target"
    echo -e "  ${GREEN}7)${NC} Web Vulnerability Scan"
    echo -e "  ${GREEN}8)${NC} Directory Enumeration"
    echo ""
    echo -e "${PURPLE}POST-EXPLOITATION:${NC}"
    echo ""
    echo -e "  ${GREEN}9)${NC} Data Exfiltration"
    echo -e "  ${GREEN}10)${NC} Privilege Escalation Check"
    echo ""
    echo -e "  ${GREEN}11)${NC} Interactive Shell"
    echo -e "  ${GREEN}0)${NC} Exit"
    echo ""
    echo -e "${YELLOW}═══════════════════════════════════════════════════════════${NC}"
    echo -n -e "${CYAN}Select option: ${NC}"
    read option
    
    case $option in
        1)
            echo -e "${GREEN}[*] Launching Web Shell Exploitation...${NC}"
            ./exploits/01_webshell_attack.sh
            ;;
        2)
            echo -e "${GREEN}[*] Launching Reverse Shell Attack...${NC}"
            ./exploits/02_reverse_shell.sh
            ;;
        3)
            echo -e "${GREEN}[*] Launching File Upload Bypass...${NC}"
            ./exploits/03_file_upload.sh
            ;;
        4)
            echo -e "${GREEN}[*] Launching Admin Panel Bruteforce...${NC}"
            ./exploits/04_bruteforce.sh
            ;;
        5)
            echo -e "${GREEN}[*] Setting up Persistence...${NC}"
            ./exploits/05_persistence.sh
            ;;
        6)
            echo -e "${GREEN}[*] Scanning target ports...${NC}"
            nmap -sV -p- $TARGET_HOST
            ;;
        7)
            echo -e "${GREEN}[*] Running web vulnerability scan...${NC}"
            nikto -h http://$TARGET_HOST:$TARGET_PORT
            ;;
        8)
            echo -e "${GREEN}[*] Enumerating directories...${NC}"
            ./tools/dirb_simple.py http://$TARGET_HOST:$TARGET_PORT
            ;;
        9)
            echo -e "${GREEN}[*] Initiating data exfiltration...${NC}"
            ./exploits/06_exfiltration.sh
            ;;
        10)
            echo -e "${GREEN}[*] Checking privilege escalation vectors...${NC}"
            ./exploits/07_privesc_check.sh
            ;;
        11)
            echo -e "${GREEN}[*] Opening interactive shell...${NC}"
            /bin/bash
            ;;
        0)
            echo -e "${RED}[!] Exiting...${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}[!] Invalid option${NC}"
            ;;
    esac
    
    echo ""
    echo -e "${CYAN}Press Enter to continue...${NC}"
    read
    clear
    echo -e "${RED}"
    echo "╔═══════════════════════════════════════════════════════════╗"
    echo "║          BACKDOOR EXPLOITATION FRAMEWORK v1.0             ║"
    echo "╚═══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
done

