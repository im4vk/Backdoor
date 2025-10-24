#!/usr/bin/env python3
"""
Packet Capture and Analysis
Captures and analyzes network traffic for suspicious patterns
"""

import sys
from scapy.all import sniff, IP, TCP, Raw
from datetime import datetime
import json

class PacketAnalyzer:
    def __init__(self):
        self.suspicious_patterns = [
            b'cmd=',
            b'/bin/sh',
            b'/bin/bash',
            b'shell_exec',
            b'system(',
            b'exec(',
            b'passthru',
            b'base64_decode',
            b'eval(',
            b'/etc/passwd',
            b'/etc/shadow',
            b'SELECT * FROM',
            b"' OR '1'='1",
            b'<script>',
            b'../../../'
        ]
        
        self.alerts = []
    
    def analyze_packet(self, packet):
        """Analyze individual packet for suspicious content"""
        timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        
        if packet.haslayer(IP) and packet.haslayer(TCP):
            src_ip = packet[IP].src
            dst_ip = packet[IP].dst
            src_port = packet[TCP].sport
            dst_port = packet[TCP].dport
            
            # Check for raw payload
            if packet.haslayer(Raw):
                payload = bytes(packet[Raw].load)
                
                # Check for suspicious patterns
                for pattern in self.suspicious_patterns:
                    if pattern in payload:
                        alert = {
                            'timestamp': timestamp,
                            'type': 'SUSPICIOUS_PAYLOAD',
                            'src': f"{src_ip}:{src_port}",
                            'dst': f"{dst_ip}:{dst_port}",
                            'pattern': pattern.decode('utf-8', errors='ignore'),
                            'payload_preview': payload[:100].decode('utf-8', errors='ignore')
                        }
                        
                        print(f"\n[!] ALERT: {alert['type']}")
                        print(f"    Time: {alert['timestamp']}")
                        print(f"    Source: {alert['src']}")
                        print(f"    Destination: {alert['dst']}")
                        print(f"    Pattern: {alert['pattern']}")
                        print(f"    Preview: {alert['payload_preview'][:50]}...")
                        
                        self.alerts.append(alert)
                        break
    
    def start_capture(self, interface='eth0', count=0):
        """Start packet capture"""
        print("╔═══════════════════════════════════════════════════════════╗")
        print("║            PACKET CAPTURE & ANALYSIS                      ║")
        print("╚═══════════════════════════════════════════════════════════╝")
        print()
        print(f"Starting packet capture on interface: {interface}")
        print("Monitoring for suspicious patterns...")
        print("Press Ctrl+C to stop")
        print()
        
        try:
            sniff(
                iface=interface,
                prn=self.analyze_packet,
                store=False,
                count=count
            )
        except KeyboardInterrupt:
            print("\n\n[*] Capture stopped")
            print(f"[*] Total alerts: {len(self.alerts)}")
            
            # Save alerts to file
            if self.alerts:
                with open('/tmp/packet_alerts.json', 'w') as f:
                    json.dump(self.alerts, f, indent=2)
                print(f"[*] Alerts saved to /tmp/packet_alerts.json")
        except PermissionError:
            print("[!] Error: Packet capture requires root privileges")
            print("[!] Run with: sudo python3 packet_capture.py")

if __name__ == '__main__':
    analyzer = PacketAnalyzer()
    
    interface = sys.argv[1] if len(sys.argv) > 1 else 'any'
    
    try:
        analyzer.start_capture(interface=interface)
    except Exception as e:
        print(f"[!] Error: {e}")

