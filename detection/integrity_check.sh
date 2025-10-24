#!/bin/bash

# File Integrity Checker
# Detects modified or trojanized system binaries and files

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║              FILE INTEGRITY CHECKER                       ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""

BASELINE_FILE="/tmp/baseline_checksums.txt"
CRITICAL_DIRS=("/bin" "/usr/bin" "/sbin" "/usr/sbin" "/var/www/html")

echo -e "${GREEN}[1] Checking for recently modified system binaries...${NC}"
echo ""

for dir in "${CRITICAL_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo -e "${YELLOW}    Checking: $dir${NC}"
        
        recent=$(find "$dir" -type f -mtime -7 2>/dev/null)
        
        if [ -n "$recent" ]; then
            echo -e "${YELLOW}      Files modified in last 7 days:${NC}"
            echo "$recent" | while read file; do
                ls -lh "$file" | awk '{print "        " $0}'
            done
        else
            echo -e "${GREEN}      ✓ No recent modifications${NC}"
        fi
    fi
    echo ""
done

echo -e "${GREEN}[2] Checking file checksums...${NC}"
echo ""

# Create baseline if doesn't exist
if [ ! -f "$BASELINE_FILE" ]; then
    echo -e "${YELLOW}    Creating baseline checksums...${NC}"
    for dir in "${CRITICAL_DIRS[@]}"; do
        if [ -d "$dir" ]; then
            find "$dir" -type f -exec md5sum {} \; 2>/dev/null >> "$BASELINE_FILE"
        fi
    done
    echo -e "${GREEN}    ✓ Baseline created at $BASELINE_FILE${NC}"
    echo -e "${YELLOW}    Run this script again to check for changes${NC}"
else
    echo -e "${YELLOW}    Comparing against baseline...${NC}"
    
    changes_found=0
    
    for dir in "${CRITICAL_DIRS[@]}"; do
        if [ -d "$dir" ]; then
            current_checksums=$(find "$dir" -type f -exec md5sum {} \; 2>/dev/null)
            
            echo "$current_checksums" | while read checksum file; do
                baseline_checksum=$(grep "$file" "$BASELINE_FILE" | awk '{print $1}')
                
                if [ -n "$baseline_checksum" ] && [ "$baseline_checksum" != "$checksum" ]; then
                    echo -e "${RED}      ⚠ MODIFIED: $file${NC}"
                    echo -e "${RED}        Baseline: $baseline_checksum${NC}"
                    echo -e "${RED}        Current:  $checksum${NC}"
                    ((changes_found++))
                fi
            done
        fi
    done
    
    if [ $changes_found -eq 0 ]; then
        echo -e "${GREEN}    ✓ No unauthorized changes detected${NC}"
    fi
fi

echo ""
echo -e "${GREEN}[3] Checking for SUID/SGID files...${NC}"
echo ""

suid_files=$(find / -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null | head -20)

if [ -n "$suid_files" ]; then
    echo -e "${YELLOW}    SUID/SGID files found:${NC}"
    echo "$suid_files" | while read file; do
        ls -lh "$file" | awk '{print "      " $0}'
        
        # Check if this is a suspicious SUID file
        if echo "$file" | grep -E "/tmp/|/var/tmp/|\.hidden|\.bash"; then
            echo -e "${RED}        ⚠ SUSPICIOUS LOCATION OR NAME!${NC}"
        fi
    done
    echo "    [showing first 20 results]"
fi

echo ""
echo -e "${GREEN}[4] Checking for hidden backdoor files...${NC}"
echo ""

hidden_suspicious=$(find /tmp /var/tmp -type f -name ".*" -o -name "*backdoor*" -o -name "*shell*" 2>/dev/null)

if [ -n "$hidden_suspicious" ]; then
    echo -e "${RED}    ⚠ Suspicious files found:${NC}"
    echo "$hidden_suspicious" | while read file; do
        echo -e "${RED}      • $file${NC}"
        file "$file"
    done
else
    echo -e "${GREEN}    ✓ No suspicious hidden files in /tmp${NC}"
fi

echo ""
echo -e "${GREEN}[5] Checking immutable files (chattr)...${NC}"
echo ""

# Files marked immutable might be hiding rootkits
echo -e "${YELLOW}    Note: Checking for improperly immutable files...${NC}"

critical_files=("/bin/sh" "/bin/bash" "/usr/bin/sudo" "/etc/passwd" "/etc/shadow")

for file in "${critical_files[@]}"; do
    if [ -f "$file" ]; then
        attrs=$(lsattr "$file" 2>/dev/null | awk '{print $1}')
        
        if echo "$attrs" | grep -q "i"; then
            echo -e "${RED}      ⚠ $file is immutable (might hide modifications)${NC}"
        fi
    fi
done

echo ""
echo -e "${GREEN}[6] Comparing file sizes...${NC}"
echo ""

# Check if common binaries have unusual sizes
declare -A expected_sizes
expected_sizes["/bin/ls"]="100-200"
expected_sizes["/bin/ps"]="100-200"
expected_sizes["/usr/bin/sudo"]="100-300"

for binary in "${!expected_sizes[@]}"; do
    if [ -f "$binary" ]; then
        size=$(stat -c%s "$binary" 2>/dev/null || stat -f%z "$binary" 2>/dev/null)
        echo -e "${YELLOW}      $binary: ${size} bytes${NC}"
        
        # This is a simplified check - real systems should have known good sizes
        if [ "$size" -gt 500000 ]; then
            echo -e "${RED}        ⚠ Unusually large for this binary!${NC}"
        fi
    fi
done

echo ""
echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                    CHECK COMPLETE                         ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${YELLOW}File Integrity Monitoring Best Practices:${NC}"
echo "  1. Use dedicated FIM tools (AIDE, Tripwire, OSSEC)"
echo "  2. Create baseline during clean installation"
echo "  3. Store baselines on read-only media or remote system"
echo "  4. Schedule regular integrity checks"
echo "  5. Alert on any unauthorized changes"
echo "  6. Verify digital signatures when available"
echo ""
echo -e "${YELLOW}If modifications detected:${NC}"
echo "  1. Isolate the system"
echo "  2. Collect forensic evidence"
echo "  3. Restore from known good backups"
echo "  4. Investigate root cause"
echo "  5. Apply security patches"
echo ""

