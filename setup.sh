#!/bin/bash

# Backdoor Demo Setup Script
# Prepares the environment and makes all scripts executable

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

echo -e "${BLUE}"
cat << "EOF"
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║          BACKDOOR DEMO SETUP                              ║
║          Educational Security Research                    ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

echo ""
echo -e "${YELLOW}⚠️  IMPORTANT SECURITY WARNING ⚠️${NC}"
echo ""
echo "This demo contains REAL vulnerabilities and backdoors."
echo "It should ONLY be run in isolated, controlled environments."
echo ""
echo -e "${RED}DO NOT:${NC}"
echo "  ✗ Expose to the internet"
echo "  ✗ Run on production systems"
echo "  ✗ Use on shared networks"
echo "  ✗ Test against unauthorized systems"
echo ""
echo -e "${GREEN}DO:${NC}"
echo "  ✓ Use in isolated Docker environment"
echo "  ✓ Learn ethical hacking techniques"
echo "  ✓ Practice security skills legally"
echo "  ✓ Use for authorized training only"
echo ""

read -p "Do you understand and agree? (yes/no): " agreement

if [ "$agreement" != "yes" ]; then
    echo -e "${RED}Setup cancelled.${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}[1] Checking prerequisites...${NC}"
echo ""

# Check Docker
if command -v docker &> /dev/null; then
    docker_version=$(docker --version)
    echo -e "${GREEN}  ✓ Docker installed: $docker_version${NC}"
else
    echo -e "${RED}  ✗ Docker not found!${NC}"
    echo "    Please install Docker: https://docs.docker.com/get-docker/"
    exit 1
fi

# Check Docker Compose
if command -v docker-compose &> /dev/null; then
    compose_version=$(docker-compose --version)
    echo -e "${GREEN}  ✓ Docker Compose installed: $compose_version${NC}"
else
    echo -e "${RED}  ✗ Docker Compose not found!${NC}"
    echo "    Please install Docker Compose: https://docs.docker.com/compose/install/"
    exit 1
fi

# Check Docker is running
if docker ps &> /dev/null; then
    echo -e "${GREEN}  ✓ Docker daemon is running${NC}"
else
    echo -e "${RED}  ✗ Docker daemon not running!${NC}"
    echo "    Please start Docker and try again."
    exit 1
fi

echo ""
echo -e "${GREEN}[2] Making scripts executable...${NC}"
echo ""

# Make all shell scripts executable
find . -name "*.sh" -type f -exec chmod +x {} \;
chmod +x attacker-tools/tools/*.py 2>/dev/null || true
chmod +x monitoring/scripts/*.py 2>/dev/null || true
chmod +x monitoring/dashboards/*.py 2>/dev/null || true

echo -e "${GREEN}  ✓ All scripts are now executable${NC}"

echo ""
echo -e "${GREEN}[3] Checking available ports...${NC}"
echo ""

# Check if ports are available
if lsof -Pi :8080 -sTCP:LISTEN -t &> /dev/null; then
    echo -e "${YELLOW}  ⚠ Port 8080 is in use${NC}"
    echo "    Please stop the service using port 8080 or modify docker-compose.yml"
else
    echo -e "${GREEN}  ✓ Port 8080 is available${NC}"
fi

if lsof -Pi :9090 -sTCP:LISTEN -t &> /dev/null; then
    echo -e "${YELLOW}  ⚠ Port 9090 is in use${NC}"
    echo "    Please stop the service using port 9090 or modify docker-compose.yml"
else
    echo -e "${GREEN}  ✓ Port 9090 is available${NC}"
fi

echo ""
echo -e "${GREEN}[4] Checking disk space...${NC}"
echo ""

available_space=$(df -h . | awk 'NR==2 {print $4}')
echo -e "${GREEN}  ✓ Available disk space: $available_space${NC}"

echo ""
echo -e "${GREEN}[5] Setup summary${NC}"
echo ""

echo "Project structure:"
echo "  📁 backdoor-demo/"
echo "  ├── 📄 README.md                  - Main documentation"
echo "  ├── 📄 QUICKSTART.md              - Quick start guide"
echo "  ├── 📄 SECURITY_GUIDE.md          - Security analysis"
echo "  ├── 📄 docker-compose.yml         - Container orchestration"
echo "  ├── 📄 Makefile                   - Convenient commands"
echo "  ├── 📁 victim-app/                - Vulnerable web application"
echo "  ├── 📁 attacker-tools/            - Attack scripts"
echo "  ├── 📁 monitoring/                - Monitoring dashboard"
echo "  ├── 📁 detection/                 - Detection scripts"
echo "  └── 📁 diagrams/                  - Architecture diagrams"
echo ""

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                  SETUP COMPLETE                           ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${GREEN}Next steps:${NC}"
echo ""
echo -e "${YELLOW}1. Read the documentation:${NC}"
echo "     • README.md - Complete overview"
echo "     • QUICKSTART.md - Quick start guide"
echo "     • SECURITY_GUIDE.md - Detailed security info"
echo ""
echo -e "${YELLOW}2. Start the demo:${NC}"
echo "   ${BLUE}make up${NC}         # Start all containers"
echo "   ${BLUE}make demo${NC}       # Full demo workflow"
echo ""
echo -e "${YELLOW}3. Access the interfaces:${NC}"
echo "   • Victim app:  ${BLUE}http://localhost:8080${NC}"
echo "   • Monitoring:  ${BLUE}http://localhost:9090${NC}"
echo ""
echo -e "${YELLOW}4. Run attacks:${NC}"
echo "   ${BLUE}make attack-menu${NC}   # Interactive attack menu"
echo ""
echo -e "${YELLOW}5. Detect backdoors:${NC}"
echo "   ${BLUE}make detect${NC}        # Run detection scripts"
echo ""
echo -e "${YELLOW}6. View logs:${NC}"
echo "   ${BLUE}make logs${NC}          # View all logs"
echo ""
echo -e "${YELLOW}7. Clean up when done:${NC}"
echo "   ${BLUE}make clean${NC}         # Remove all containers"
echo ""

echo -e "${PURPLE}═══════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${GREEN}Quick Start Command:${NC}"
echo ""
echo -e "  ${BLUE}make demo${NC}"
echo ""
echo -e "${PURPLE}═══════════════════════════════════════════════════════════${NC}"
echo ""

echo -e "${YELLOW}For help at any time:${NC}"
echo "  ${BLUE}make help${NC}"
echo ""

echo -e "${GREEN}Happy (ethical) hacking! 🎯${NC}"
echo ""

