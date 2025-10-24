#!/bin/bash

# Network Analysis and Backdoor Detection
# Monitors network connections for suspicious activity

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║           NETWORK ANALYSIS & BACKDOOR DETECTION           ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${GREEN}[1] Checking established connections...${NC}"
echo ""

connections=$(netstat -tnp 2>/dev/null | grep ESTABLISHED)

if [ -n "$connections" ]; then
    echo -e "${YELLOW}    Active connections:${NC}"
    echo "$connections" | while read line; do
        echo "      $line"
        
        # Check for suspicious ports
        if echo "$line" | grep -E ":(4444|4443|1337|31337|8080|9001)"; then
            echo -e "${RED}      ⚠ SUSPICIOUS PORT DETECTED!${NC}"
        fi
    done
else
    echo -e "${GREEN}    ✓ No established connections${NC}"
fi

echo ""
echo -e "${GREEN}[2] Checking listening ports...${NC}"
echo ""

listening=$(netstat -tlnp 2>/dev/null | grep LISTEN)

if [ -n "$listening" ]; then
    echo -e "${YELLOW}    Listening ports:${NC}"
    echo "$listening" | while read line; do
        echo "      $line"
        
        # Check for suspicious listeners
        if echo "$line" | grep -E ":(4444|4443|1337|31337|9001)"; then
            echo -e "${RED}      ⚠ SUSPICIOUS LISTENER DETECTED!${NC}"
        fi
    done
fi

echo ""
echo -e "${GREEN}[3] Checking for suspicious processes with network connections...${NC}"
echo ""

# Check for shells with network connections
suspicious_processes=$(ps aux | grep -E "(bash|sh|nc|netcat)" | grep -v grep)

if [ -n "$suspicious_processes" ]; then
    echo -e "${YELLOW}    Shell processes:${NC}"
    echo "$suspicious_processes" | while read line; do
        pid=$(echo "$line" | awk '{print $2}')
        
        # Check if this process has network connections
        connections=$(lsof -p "$pid" 2>/dev/null | grep -i "tcp\|udp")
        
        if [ -n "$connections" ]; then
            echo -e "${RED}      ⚠ SUSPICIOUS: Shell process with network connection!${NC}"
            echo "        PID: $pid"
            echo "        Process: $line"
            echo "        Connections:"
            echo "$connections" | while read conn; do
                echo "          $conn"
            done
            echo ""
        fi
    done
fi

echo ""
echo -e "${GREEN}[4] Checking for reverse shell indicators...${NC}"
echo ""

# Check command lines for reverse shell patterns
reverse_shell_patterns=$(ps aux | grep -E "(/dev/tcp|nc.*-e|bash.*-i.*>&)" | grep -v grep)

if [ -n "$reverse_shell_patterns" ]; then
    echo -e "${RED}    ⚠ REVERSE SHELL DETECTED!${NC}"
    echo "$reverse_shell_patterns"
else
    echo -e "${GREEN}    ✓ No reverse shell patterns detected${NC}"
fi

echo ""
echo -e "${GREEN}[5] Checking outbound connections from web server...${NC}"
echo ""

# Find web server processes
web_processes=$(ps aux | grep -E "(apache2|httpd|nginx|php-fpm)" | grep -v grep | awk '{print $2}')

if [ -n "$web_processes" ]; then
    echo -e "${YELLOW}    Web server processes found, checking connections...${NC}"
    
    for pid in $web_processes; do
        connections=$(lsof -p "$pid" 2>/dev/null | grep -i "tcp.*established")
        
        if [ -n "$connections" ]; then
            # Check if connecting to non-standard ports
            suspicious=$(echo "$connections" | grep -v ":80\|:443\|:3306\|:5432")
            
            if [ -n "$suspicious" ]; then
                echo -e "${RED}      ⚠ Web server (PID $pid) has suspicious outbound connection:${NC}"
                echo "$suspicious"
            fi
        fi
    done
else
    echo -e "${YELLOW}    No web server processes found${NC}"
fi

echo ""
echo -e "${GREEN}[6] DNS query analysis...${NC}"
echo ""

# Check for DNS queries (requires recent DNS cache or monitoring)
echo -e "${YELLOW}    Note: DNS monitoring requires real-time packet capture${NC}"
echo -e "${YELLOW}    Run: tcpdump -i any -n port 53${NC}"

echo ""
echo -e "${GREEN}[7] Firewall rules check...${NC}"
echo ""

# Check iptables rules
rules=$(iptables -L -n 2>/dev/null)

if [ -n "$rules" ]; then
    echo -e "${YELLOW}    Current firewall rules:${NC}"
    echo "$rules" | head -20
    echo "    [truncated...]"
else
    echo -e "${RED}    ⚠ No firewall rules detected${NC}"
    echo -e "${YELLOW}    Recommendation: Configure firewall to block unauthorized connections${NC}"
fi

echo ""
echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                    ANALYSIS COMPLETE                      ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${YELLOW}Network-Based Detection Indicators:${NC}"
echo "  • Outbound connections to unusual ports (4444, 1337, etc.)"
echo "  • Shell processes with network connections"
echo "  • Web server connecting to external IPs"
echo "  • Long-lived connections from web applications"
echo "  • DNS queries with long subdomain names (DNS tunneling)"
echo "  • ICMP packets with unusual payload sizes"
echo ""
echo -e "${YELLOW}Recommended Monitoring:${NC}"
echo "  1. Set up IDS/IPS (Snort, Suricata)"
echo "  2. Monitor egress traffic"
echo "  3. Log all DNS queries"
echo "  4. Alert on connections to suspicious ports"
echo "  5. Baseline normal traffic patterns"
echo ""

