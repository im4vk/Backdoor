# Backdoor Security Demonstration

⚠️ **ETHICAL USE ONLY** ⚠️  
This project is for **EDUCATIONAL PURPOSES ONLY**. Unauthorized access to computer systems is illegal. Use this knowledge only in authorized security testing environments or your own systems.

## Overview

This comprehensive backdoor demonstration showcases multiple attack vectors, detection methods, and defense strategies. The entire setup runs in isolated Docker containers for safety.

## What You'll Learn

1. **Attack Vectors**
   - Web-based backdoors (PHP web shells)
   - Reverse shell backdoors (netcat, python)
   - Trojanized binaries and services
   - Persistence mechanisms
   - Privilege escalation techniques

2. **Detection Methods**
   - Network traffic analysis
   - Log file inspection
   - File integrity monitoring
   - Process analysis
   - Behavioral anomaly detection

3. **Defense Strategies**
   - Input validation
   - Least privilege principles
   - Network segmentation
   - Intrusion detection systems

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                   Isolated Docker Network                │
│                                                           │
│  ┌──────────────┐    ┌──────────────┐    ┌───────────┐ │
│  │   Victim     │◄───│   Attacker   │    │ Monitoring│ │
│  │   Web App    │    │    Tools     │───►│   & Logs  │ │
│  │ (Backdoored) │    │              │    │           │ │
│  └──────────────┘    └──────────────┘    └───────────┘ │
│                                                           │
└─────────────────────────────────────────────────────────┘
```

## Quick Start

### Prerequisites
- Docker and Docker Compose installed
- Basic understanding of networking and web security

### Setup

```bash
# Navigate to the demo directory
cd backdoor-demo

# Start all containers
docker-compose up -d

# View logs
docker-compose logs -f
```

### Running the Demo

1. **Access the Vulnerable Web Application**
   ```
   http://localhost:8080
   ```

2. **Access the Attacker Console**
   ```bash
   docker exec -it backdoor-attacker bash
   cd /attacks
   ./menu.sh
   ```

3. **View Monitoring Dashboard**
   ```
   http://localhost:9090
   ```

## Demo Scenarios

### Scenario 1: Web Shell Backdoor
A hidden PHP web shell allows arbitrary command execution through HTTP requests.

**How it works:**
- Backdoor hidden in legitimate-looking file
- Accepts commands via GET/POST parameters
- Returns command output in HTTP response

**Exploitation:**
```bash
# From attacker container
./exploits/01_webshell_attack.sh
```

**Detection:**
```bash
# From detection scripts
./detection/scan_webshell.sh
```

### Scenario 2: Reverse Shell
The application opens a reverse TCP connection to the attacker, providing shell access.

**How it works:**
- Victim initiates connection to attacker
- Bypasses firewall rules (outbound allowed)
- Provides interactive shell access

**Exploitation:**
```bash
# Start listener on attacker
nc -lvp 4444

# Trigger reverse shell
./exploits/02_reverse_shell.sh
```

**Detection:**
```bash
# Monitor suspicious outbound connections
./detection/network_analysis.sh
```

### Scenario 3: Trojanized Binary
A legitimate system binary is replaced with a backdoored version.

**How it works:**
- Malicious binary performs legitimate function
- Also executes hidden backdoor code
- Difficult to detect without integrity checking

**Exploitation:**
```bash
./exploits/03_trojan_binary.sh
```

**Detection:**
```bash
# File integrity check
./detection/integrity_check.sh
```

### Scenario 4: Persistence Mechanisms
Various techniques to maintain access after reboot.

**Techniques demonstrated:**
- Cron jobs
- systemd services
- SSH key injection
- SUID binaries

**Exploitation:**
```bash
./exploits/04_persistence.sh
```

**Detection:**
```bash
# Check all persistence locations
./detection/persistence_scan.sh
```

## Project Structure

```
backdoor-demo/
├── README.md                      # This file
├── docker-compose.yml             # Container orchestration
├── SECURITY_GUIDE.md             # Detailed security analysis
├── victim-app/                   # Vulnerable web application
│   ├── Dockerfile
│   ├── app/                      # Web application code
│   │   ├── index.php            # Main application
│   │   ├── upload.php           # Vulnerable upload
│   │   └── .backdoor.php        # Hidden web shell
│   └── config/                   # Configuration files
├── attacker-tools/               # Exploitation tools
│   ├── Dockerfile
│   ├── exploits/                # Attack scripts
│   │   ├── 01_webshell_attack.sh
│   │   ├── 02_reverse_shell.sh
│   │   ├── 03_trojan_binary.sh
│   │   └── 04_persistence.sh
│   ├── payloads/                # Backdoor payloads
│   └── menu.sh                  # Interactive menu
├── monitoring/                   # Traffic and log monitoring
│   ├── Dockerfile
│   ├── dashboards/              # Web-based dashboards
│   └── scripts/                 # Analysis scripts
├── detection/                    # Detection tools
│   ├── scan_webshell.sh         # Web shell detector
│   ├── network_analysis.sh      # Network anomaly detection
│   ├── integrity_check.sh       # File integrity checker
│   └── persistence_scan.sh      # Persistence mechanism scanner
└── diagrams/                     # Visual explanations
    ├── attack_flow.png
    └── network_topology.png
```

## Key Learning Points

### 1. Attack Surface
- Every input is a potential entry point
- Hidden functionality is security through obscurity (ineffective)
- Outbound connections can be exploited

### 2. Detection Indicators
- Unusual network connections
- Modified system files
- Suspicious processes
- Anomalous log entries
- Unexpected scheduled tasks

### 3. Defense Best Practices
- Input validation and sanitization
- Least privilege principle
- Network segmentation
- File integrity monitoring
- Regular security audits
- Intrusion detection systems

## Clean Up

```bash
# Stop and remove all containers
docker-compose down

# Remove volumes (clean slate)
docker-compose down -v

# Remove images
docker-compose down --rmi all
```

## Advanced Usage

### Custom Backdoor Development
See `SECURITY_GUIDE.md` for detailed explanations of backdoor techniques and how to develop detection rules.

### Integration with Security Tools
- SIEM integration examples
- IDS/IPS rule creation
- Forensic analysis procedures

## Ethical Guidelines

1. **Never** use these techniques on systems you don't own
2. **Always** get written permission before security testing
3. **Understand** the legal implications in your jurisdiction
4. **Use** this knowledge to improve security, not break it
5. **Report** vulnerabilities responsibly

## References

- OWASP Top 10
- MITRE ATT&CK Framework
- SANS Security Resources
- CWE/CVE Databases

## License

MIT License - Educational purposes only

## Author

Security Research & Education

---

**Remember: With great power comes great responsibility. Use this knowledge ethically.**

