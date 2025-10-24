#!/usr/bin/env python3
"""
Log File Analyzer
Analyzes web server logs for suspicious activity
"""

import re
import sys
from datetime import datetime
from collections import Counter

class LogAnalyzer:
    def __init__(self):
        self.suspicious_patterns = {
            'webshell': r'(cmd=|shell\.php|backdoor\.php|c99\.php|r57\.php)',
            'sql_injection': r"('|\"|\bOR\b|\bAND\b|UNION|SELECT|INSERT|UPDATE|DELETE|DROP)",
            'directory_traversal': r'\.\./|\.\.\\',
            'xss': r'(<script|javascript:|onerror=|onload=)',
            'lfi': r'(\/etc\/passwd|\/etc\/shadow|proc\/self)',
            'rce': r'(system\(|exec\(|shell_exec|passthru|eval\()',
            'reverse_shell': r'(\/dev\/tcp|nc\s+-e|bash\s+-i)',
            'sensitive_file': r'(\.env|config\.php|wp-config|database\.yml)',
        }
        
        self.stats = {
            'total_lines': 0,
            'suspicious_requests': 0,
            'unique_ips': set(),
            'attack_types': Counter(),
            'suspicious_ips': Counter()
        }
    
    def analyze_line(self, line):
        """Analyze a single log line"""
        self.stats['total_lines'] += 1
        
        # Extract IP address
        ip_match = re.match(r'(\d+\.\d+\.\d+\.\d+)', line)
        if ip_match:
            ip = ip_match.group(1)
            self.stats['unique_ips'].add(ip)
        else:
            ip = 'unknown'
        
        # Check for suspicious patterns
        alerts = []
        for attack_type, pattern in self.suspicious_patterns.items():
            if re.search(pattern, line, re.IGNORECASE):
                alerts.append(attack_type)
                self.stats['attack_types'][attack_type] += 1
                self.stats['suspicious_ips'][ip] += 1
        
        if alerts:
            self.stats['suspicious_requests'] += 1
            return {
                'ip': ip,
                'line': line.strip(),
                'attack_types': alerts
            }
        
        return None
    
    def analyze_file(self, log_file):
        """Analyze entire log file"""
        print("╔═══════════════════════════════════════════════════════════╗")
        print("║              LOG FILE ANALYSIS                            ║")
        print("╚═══════════════════════════════════════════════════════════╝")
        print()
        print(f"Analyzing: {log_file}")
        print()
        
        suspicious_entries = []
        
        try:
            with open(log_file, 'r', errors='ignore') as f:
                for line in f:
                    result = self.analyze_line(line)
                    if result:
                        suspicious_entries.append(result)
        except FileNotFoundError:
            print(f"[!] Error: File not found: {log_file}")
            return
        except Exception as e:
            print(f"[!] Error reading file: {e}")
            return
        
        # Print results
        self.print_results(suspicious_entries)
    
    def print_results(self, suspicious_entries):
        """Print analysis results"""
        print("═══════════════════════════════════════════════════════════")
        print("ANALYSIS RESULTS")
        print("═══════════════════════════════════════════════════════════")
        print()
        
        print(f"Total lines analyzed: {self.stats['total_lines']}")
        print(f"Suspicious requests: {self.stats['suspicious_requests']}")
        print(f"Unique IP addresses: {len(self.stats['unique_ips'])}")
        print()
        
        if self.stats['attack_types']:
            print("Attack Types Detected:")
            for attack_type, count in self.stats['attack_types'].most_common():
                print(f"  • {attack_type}: {count} attempts")
            print()
        
        if self.stats['suspicious_ips']:
            print("Top Suspicious IP Addresses:")
            for ip, count in self.stats['suspicious_ips'].most_common(10):
                print(f"  • {ip}: {count} suspicious requests")
            print()
        
        if suspicious_entries:
            print("Sample Suspicious Requests:")
            print()
            for i, entry in enumerate(suspicious_entries[:10], 1):
                print(f"{i}. IP: {entry['ip']}")
                print(f"   Attack Types: {', '.join(entry['attack_types'])}")
                print(f"   Log: {entry['line'][:150]}...")
                print()

def main():
    if len(sys.argv) < 2:
        print("Usage: python3 log_analyzer.py <log_file>")
        print("Example: python3 log_analyzer.py /var/log/apache2/access.log")
        sys.exit(1)
    
    log_file = sys.argv[1]
    analyzer = LogAnalyzer()
    analyzer.analyze_file(log_file)

if __name__ == '__main__':
    main()

