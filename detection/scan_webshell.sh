#!/bin/bash

# Web Shell Detection Script
# Scans for web shells and backdoors in web directories

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║              WEB SHELL DETECTION SCANNER                  ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""

SCAN_DIR="${1:-/var/www/html}"
echo -e "${YELLOW}[*] Scanning directory: $SCAN_DIR${NC}"
echo ""

# Dangerous PHP functions commonly used in web shells
DANGEROUS_FUNCTIONS=(
    "system"
    "exec"
    "shell_exec"
    "passthru"
    "eval"
    "base64_decode"
    "gzinflate"
    "str_rot13"
    "assert"
    "preg_replace.*\/e"
    "create_function"
    "include.*\$_"
    "require.*\$_"
)

# Suspicious patterns
SUSPICIOUS_PATTERNS=(
    '\$_GET\[.*cmd'
    '\$_POST\[.*cmd'
    '\$_REQUEST\[.*cmd'
    'c99'
    'r57'
    'wso'
    'shell'
    '/bin/sh'
    '/bin/bash'
    'nc -e'
    '/dev/tcp'
)

echo -e "${GREEN}[1] Scanning for dangerous PHP functions...${NC}"
echo ""

found_count=0

for func in "${DANGEROUS_FUNCTIONS[@]}"; do
    echo -e "${YELLOW}    → Searching for: $func${NC}"
    
    results=$(grep -r -i -n "$func" "$SCAN_DIR" --include="*.php" 2>/dev/null)
    
    if [ -n "$results" ]; then
        echo -e "${RED}      ⚠ FOUND:${NC}"
        echo "$results" | while read line; do
            echo -e "${RED}        $line${NC}"
        done
        ((found_count++))
        echo ""
    fi
done

echo ""
echo -e "${GREEN}[2] Scanning for suspicious patterns...${NC}"
echo ""

for pattern in "${SUSPICIOUS_PATTERNS[@]}"; do
    echo -e "${YELLOW}    → Searching for: $pattern${NC}"
    
    results=$(grep -r -E -i -n "$pattern" "$SCAN_DIR" --include="*.php" 2>/dev/null)
    
    if [ -n "$results" ]; then
        echo -e "${RED}      ⚠ FOUND:${NC}"
        echo "$results" | while read line; do
            echo -e "${RED}        $line${NC}"
        done
        ((found_count++))
        echo ""
    fi
done

echo ""
echo -e "${GREEN}[3] Scanning for hidden files (starting with dot)...${NC}"
echo ""

hidden_files=$(find "$SCAN_DIR" -type f -name ".*" 2>/dev/null)

if [ -n "$hidden_files" ]; then
    echo -e "${YELLOW}    Found hidden files:${NC}"
    echo "$hidden_files" | while read file; do
        echo -e "${YELLOW}      • $file${NC}"
        
        # Check if it's a PHP file
        if file "$file" | grep -q "PHP"; then
            echo -e "${RED}        ⚠ This is a PHP file!${NC}"
            ((found_count++))
        fi
    done
else
    echo -e "${GREEN}    ✓ No hidden files found${NC}"
fi

echo ""
echo -e "${GREEN}[4] Checking for recently modified PHP files...${NC}"
echo ""

recent_files=$(find "$SCAN_DIR" -type f -name "*.php" -mtime -7 2>/dev/null)

if [ -n "$recent_files" ]; then
    echo -e "${YELLOW}    PHP files modified in last 7 days:${NC}"
    ls -lah $recent_files | while read line; do
        echo -e "${YELLOW}      $line${NC}"
    done
else
    echo -e "${GREEN}    ✓ No recently modified PHP files${NC}"
fi

echo ""
echo -e "${GREEN}[5] Scanning for obfuscated code...${NC}"
echo ""

# Check for base64 encoded content
base64_files=$(grep -r -l "base64_decode" "$SCAN_DIR" --include="*.php" 2>/dev/null)

if [ -n "$base64_files" ]; then
    echo -e "${YELLOW}    Files with base64_decode:${NC}"
    echo "$base64_files" | while read file; do
        echo -e "${YELLOW}      • $file${NC}"
        
        # Count occurrences
        count=$(grep -c "base64_decode" "$file")
        if [ $count -gt 2 ]; then
            echo -e "${RED}        ⚠ Multiple occurrences ($count) - highly suspicious!${NC}"
            ((found_count++))
        fi
    done
else
    echo -e "${GREEN}    ✓ No base64 obfuscation detected${NC}"
fi

echo ""
echo -e "${GREEN}[6] Checking file permissions...${NC}"
echo ""

writable_files=$(find "$SCAN_DIR" -type f -perm -002 2>/dev/null)

if [ -n "$writable_files" ]; then
    echo -e "${RED}    ⚠ World-writable files found:${NC}"
    echo "$writable_files" | while read file; do
        echo -e "${RED}      • $file${NC}"
    done
    ((found_count++))
else
    echo -e "${GREEN}    ✓ No world-writable files${NC}"
fi

echo ""
echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                    SCAN COMPLETE                          ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""

if [ $found_count -gt 0 ]; then
    echo -e "${RED}[!] WARNING: Found $found_count potential web shells or suspicious files!${NC}"
    echo -e "${YELLOW}[*] Recommended actions:${NC}"
    echo "    1. Review all flagged files"
    echo "    2. Remove unauthorized files"
    echo "    3. Check file integrity against known good copies"
    echo "    4. Review web server access logs"
    echo "    5. Change all passwords"
    echo "    6. Patch vulnerabilities that allowed upload"
else
    echo -e "${GREEN}[✓] No obvious web shells detected${NC}"
    echo -e "${YELLOW}[*] Note: This is a basic scan. Advanced web shells may evade detection.${NC}"
fi

echo ""
echo -e "${YELLOW}Detection Methods Used:${NC}"
echo "  • Dangerous function signatures"
echo "  • Suspicious code patterns"
echo "  • Hidden file detection"
echo "  • Recent modification checks"
echo "  • Obfuscation detection"
echo "  • Permission analysis"
echo ""

