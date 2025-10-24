#!/bin/bash

# Persistence Mechanism Scanner
# Scans for various persistence techniques used by backdoors

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║          PERSISTENCE MECHANISM SCANNER                    ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${GREEN}[1] Checking cron jobs...${NC}"
echo ""

echo -e "${YELLOW}    System crontabs:${NC}"
for cron_dir in /etc/cron.d /etc/cron.daily /etc/cron.hourly /etc/cron.weekly /etc/cron.monthly; do
    if [ -d "$cron_dir" ]; then
        files=$(ls -la "$cron_dir" 2>/dev/null)
        if [ -n "$files" ]; then
            echo "      $cron_dir:"
            echo "$files" | tail -n +2 | awk '{print "        " $0}'
        fi
    fi
done

echo ""
echo -e "${YELLOW}    User crontabs:${NC}"
for user in $(cut -d: -f1 /etc/passwd); do
    crontab=$(crontab -l -u "$user" 2>/dev/null)
    if [ -n "$crontab" ]; then
        echo "      User: $user"
        echo "$crontab" | while read line; do
            echo "        $line"
            
            # Check for suspicious patterns
            if echo "$line" | grep -qE "(curl|wget|nc|bash.*-i|/dev/tcp)"; then
                echo -e "${RED}          ⚠ SUSPICIOUS CRON JOB!${NC}"
            fi
        done
    fi
done

echo ""
echo -e "${GREEN}[2] Checking systemd services...${NC}"
echo ""

systemd_services=$(systemctl list-unit-files --type=service 2>/dev/null | grep enabled)

if [ -n "$systemd_services" ]; then
    echo -e "${YELLOW}    Enabled services:${NC}"
    echo "$systemd_services" | while read service state; do
        echo "      $service - $state"
        
        # Check for suspicious service names
        if echo "$service" | grep -qE "(backdoor|shell|update.*service|system.*monitor)"; then
            echo -e "${RED}        ⚠ SUSPICIOUS SERVICE NAME!${NC}"
            
            # Show service file content
            service_file=$(systemctl cat "$service" 2>/dev/null)
            if [ -n "$service_file" ]; then
                echo "        Service file:"
                echo "$service_file" | grep -E "(ExecStart|ExecStartPre)" | awk '{print "          " $0}'
            fi
        fi
    done | head -30
    echo "    [showing first 30 results]"
fi

echo ""
echo -e "${GREEN}[3] Checking startup scripts...${NC}"
echo ""

startup_dirs=("/etc/rc.local" "/etc/init.d" "/etc/rc*.d")

for location in "${startup_dirs[@]}"; do
    if [ -e "$location" ]; then
        echo -e "${YELLOW}    Checking: $location${NC}"
        
        if [ -f "$location" ]; then
            content=$(cat "$location" 2>/dev/null | grep -v "^#" | grep -v "^$")
            if [ -n "$content" ]; then
                echo "$content" | while read line; do
                    echo "      $line"
                    
                    if echo "$line" | grep -qE "(curl|wget|nc|bash.*-i)"; then
                        echo -e "${RED}        ⚠ SUSPICIOUS COMMAND!${NC}"
                    fi
                done
            fi
        elif [ -d "$location" ]; then
            ls -la "$location" 2>/dev/null | tail -n +2 | awk '{print "      " $0}' | head -10
        fi
    fi
done

echo ""
echo -e "${GREEN}[4] Checking SSH authorized_keys...${NC}"
echo ""

for user_home in /home/* /root; do
    auth_keys="$user_home/.ssh/authorized_keys"
    
    if [ -f "$auth_keys" ]; then
        username=$(basename "$user_home")
        echo -e "${YELLOW}    User: $username${NC}"
        echo "    Keys:"
        
        cat "$auth_keys" | while read key; do
            echo "      $key" | cut -c1-80
            
            # Check for suspicious key comments
            if echo "$key" | grep -qE "(backdoor|root@|attacker)"; then
                echo -e "${RED}        ⚠ SUSPICIOUS SSH KEY!${NC}"
            fi
        done
        echo ""
    fi
done

echo ""
echo -e "${GREEN}[5] Checking bashrc and profile files...${NC}"
echo ""

profile_files=(
    "/etc/profile"
    "/etc/bash.bashrc"
    "/root/.bashrc"
    "/root/.profile"
)

for file in "${profile_files[@]}"; do
    if [ -f "$file" ]; then
        echo -e "${YELLOW}    Checking: $file${NC}"
        
        suspicious=$(grep -E "(curl|wget|nc|bash.*-i|/dev/tcp)" "$file" 2>/dev/null)
        
        if [ -n "$suspicious" ]; then
            echo -e "${RED}      ⚠ SUSPICIOUS CONTENT FOUND:${NC}"
            echo "$suspicious" | while read line; do
                echo -e "${RED}        $line${NC}"
            done
        else
            echo -e "${GREEN}      ✓ Clean${NC}"
        fi
    fi
done

echo ""
echo -e "${GREEN}[6] Checking LD_PRELOAD and library injection...${NC}"
echo ""

if [ -f "/etc/ld.so.preload" ]; then
    echo -e "${YELLOW}    /etc/ld.so.preload exists:${NC}"
    content=$(cat /etc/ld.so.preload 2>/dev/null)
    
    if [ -n "$content" ]; then
        echo -e "${RED}      ⚠ PRELOAD LIBRARIES DETECTED:${NC}"
        echo "$content" | while read lib; do
            echo -e "${RED}        $lib${NC}"
        done
    fi
else
    echo -e "${GREEN}    ✓ No LD_PRELOAD file${NC}"
fi

echo ""
echo -e "${GREEN}[7] Checking kernel modules...${NC}"
echo ""

loaded_modules=$(lsmod 2>/dev/null | tail -n +2)

if [ -n "$loaded_modules" ]; then
    echo -e "${YELLOW}    Loaded kernel modules:${NC}"
    echo "$loaded_modules" | while read module rest; do
        echo "      $module"
        
        # Check for suspicious module names
        if echo "$module" | grep -qE "(backdoor|rootkit|hidden)"; then
            echo -e "${RED}        ⚠ SUSPICIOUS MODULE NAME!${NC}"
        fi
    done | head -20
    echo "    [showing first 20 results]"
fi

echo ""
echo -e "${GREEN}[8] Checking Docker containers...${NC}"
echo ""

if command -v docker &> /dev/null; then
    containers=$(docker ps -a 2>/dev/null)
    
    if [ -n "$containers" ]; then
        echo -e "${YELLOW}    Docker containers:${NC}"
        echo "$containers"
        
        # Check for suspicious container names or images
        suspicious_containers=$(echo "$containers" | grep -iE "(backdoor|shell|hack|exploit)")
        
        if [ -n "$suspicious_containers" ]; then
            echo -e "${RED}      ⚠ SUSPICIOUS CONTAINERS DETECTED!${NC}"
        fi
    fi
else
    echo -e "${GREEN}    ✓ Docker not installed${NC}"
fi

echo ""
echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                    SCAN COMPLETE                          ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${YELLOW}Persistence Mechanisms Checked:${NC}"
echo "  ✓ Cron jobs (system and user)"
echo "  ✓ Systemd services"
echo "  ✓ Startup scripts (rc.local, init.d)"
echo "  ✓ SSH authorized_keys"
echo "  ✓ Profile and bashrc files"
echo "  ✓ LD_PRELOAD injection"
echo "  ✓ Kernel modules"
echo "  ✓ Docker containers"
echo ""
echo -e "${YELLOW}Additional Persistence Locations to Check:${NC}"
echo "  • /etc/cron.d/*"
echo "  • ~/.config/autostart/*"
echo "  • systemd timers"
echo "  • at jobs (atq)"
echo "  • inetd/xinetd configurations"
echo "  • PAM modules"
echo "  • Browser extensions"
echo "  • Compiler backdoors"
echo ""

