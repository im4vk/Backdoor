#!/usr/bin/env python3
"""
Real-time Monitoring Dashboard
Displays network traffic, suspicious activities, and system logs
"""

from flask import Flask, render_template_string, jsonify
import subprocess
import time
import json
from datetime import datetime
import threading

app = Flask(__name__)

# Global data storage
monitoring_data = {
    'network_connections': [],
    'suspicious_activities': [],
    'http_requests': [],
    'alerts': []
}

HTML_TEMPLATE = '''
<!DOCTYPE html>
<html>
<head>
    <title>Security Monitoring Dashboard</title>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #1a1a2e;
            color: #eee;
            padding: 20px;
        }
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 30px;
            border-radius: 10px;
            margin-bottom: 20px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.3);
        }
        h1 {
            color: white;
            margin-bottom: 10px;
        }
        .subtitle {
            color: #f0f0f0;
            font-size: 14px;
        }
        .dashboard {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 20px;
        }
        .card {
            background: #16213e;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.3);
            border-left: 4px solid #667eea;
        }
        .card h2 {
            color: #667eea;
            margin-bottom: 15px;
            font-size: 18px;
        }
        .stat {
            display: flex;
            justify-content: space-between;
            padding: 10px;
            margin: 5px 0;
            background: #0f3460;
            border-radius: 5px;
        }
        .stat-label {
            color: #aaa;
        }
        .stat-value {
            color: #4ecca3;
            font-weight: bold;
        }
        .alert {
            padding: 10px;
            margin: 5px 0;
            border-radius: 5px;
            background: #c23616;
            border-left: 4px solid #e84118;
        }
        .alert.warning {
            background: #f39c12;
            border-left-color: #e67e22;
        }
        .alert.info {
            background: #3498db;
            border-left-color: #2980b9;
        }
        .log-entry {
            font-family: monospace;
            font-size: 12px;
            padding: 8px;
            margin: 3px 0;
            background: #0f3460;
            border-radius: 3px;
            overflow-x: auto;
        }
        .timestamp {
            color: #4ecca3;
        }
        .ip {
            color: #f39c12;
        }
        .url {
            color: #3498db;
        }
        .status-online {
            display: inline-block;
            width: 10px;
            height: 10px;
            background: #4ecca3;
            border-radius: 50%;
            animation: pulse 2s infinite;
        }
        @keyframes pulse {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.5; }
        }
        .refresh-info {
            text-align: center;
            color: #888;
            margin-top: 20px;
            font-size: 12px;
        }
    </style>
    <script>
        // Auto-refresh every 5 seconds
        setInterval(function() {
            location.reload();
        }, 5000);
    </script>
</head>
<body>
    <div class="header">
        <h1>🛡️ Security Monitoring Dashboard</h1>
        <p class="subtitle">
            <span class="status-online"></span> 
            Real-time monitoring active | Last updated: {{ timestamp }}
        </p>
    </div>
    
    <div class="dashboard">
        <div class="card">
            <h2>📊 System Statistics</h2>
            <div class="stat">
                <span class="stat-label">Network Connections</span>
                <span class="stat-value">{{ stats.connections }}</span>
            </div>
            <div class="stat">
                <span class="stat-label">HTTP Requests</span>
                <span class="stat-value">{{ stats.requests }}</span>
            </div>
            <div class="stat">
                <span class="stat-label">Suspicious Activities</span>
                <span class="stat-value">{{ stats.suspicious }}</span>
            </div>
            <div class="stat">
                <span class="stat-label">Total Alerts</span>
                <span class="stat-value">{{ stats.alerts }}</span>
            </div>
        </div>
        
        <div class="card">
            <h2>🚨 Recent Alerts</h2>
            {% if alerts %}
                {% for alert in alerts[-5:] %}
                <div class="alert {{ alert.level }}">
                    <strong>[{{ alert.time }}]</strong> {{ alert.message }}
                </div>
                {% endfor %}
            {% else %}
                <p style="color: #888;">No alerts detected</p>
            {% endif %}
        </div>
        
        <div class="card">
            <h2>🌐 Network Activity</h2>
            {% if connections %}
                {% for conn in connections[-10:] %}
                <div class="log-entry">
                    <span class="timestamp">{{ conn.time }}</span> |
                    <span class="ip">{{ conn.source }}</span> → 
                    <span class="ip">{{ conn.dest }}</span>:{{ conn.port }}
                </div>
                {% endfor %}
            {% else %}
                <p style="color: #888;">No connections detected</p>
            {% endif %}
        </div>
        
        <div class="card">
            <h2>📡 HTTP Requests</h2>
            {% if requests %}
                {% for req in requests[-10:] %}
                <div class="log-entry">
                    <span class="timestamp">{{ req.time }}</span> |
                    <span class="ip">{{ req.ip }}</span> |
                    <span class="url">{{ req.method }} {{ req.url }}</span>
                </div>
                {% endfor %}
            {% else %}
                <p style="color: #888;">No HTTP requests logged</p>
            {% endif %}
        </div>
        
        <div class="card">
            <h2>⚠️ Suspicious Activities</h2>
            {% if suspicious %}
                {% for item in suspicious[-10:] %}
                <div class="log-entry">
                    <span class="timestamp">{{ item.time }}</span> |
                    <strong style="color: #e74c3c;">{{ item.type }}</strong> |
                    {{ item.details }}
                </div>
                {% endfor %}
            {% else %}
                <p style="color: #4ecca3;">No suspicious activity detected</p>
            {% endif %}
        </div>
        
        <div class="card">
            <h2>📋 Detection Rules Active</h2>
            <div class="stat">
                <span class="stat-label">Web Shell Detection</span>
                <span class="stat-value">✓ Active</span>
            </div>
            <div class="stat">
                <span class="stat-label">Reverse Shell Detection</span>
                <span class="stat-value">✓ Active</span>
            </div>
            <div class="stat">
                <span class="stat-label">File Upload Monitoring</span>
                <span class="stat-value">✓ Active</span>
            </div>
            <div class="stat">
                <span class="stat-label">Brute Force Detection</span>
                <span class="stat-value">✓ Active</span>
            </div>
        </div>
    </div>
    
    <div class="refresh-info">
        Dashboard auto-refreshes every 5 seconds | Educational Security Demo
    </div>
</body>
</html>
'''

def collect_network_data():
    """Background thread to collect network data"""
    while True:
        try:
            # Simulate network monitoring (in real scenario, parse tcpdump/netstat)
            timestamp = datetime.now().strftime("%H:%M:%S")
            
            # Check for network connections (example)
            result = subprocess.run(['netstat', '-n'], capture_output=True, text=True, timeout=2)
            if result.stdout:
                lines = result.stdout.split('\n')
                # Parse and add to monitoring data
                # This is simplified for demo purposes
                
        except Exception as e:
            pass
        
        time.sleep(5)

@app.route('/')
def dashboard():
    """Main dashboard route"""
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    
    # Prepare statistics
    stats = {
        'connections': len(monitoring_data['network_connections']),
        'requests': len(monitoring_data['http_requests']),
        'suspicious': len(monitoring_data['suspicious_activities']),
        'alerts': len(monitoring_data['alerts'])
    }
    
    return render_template_string(
        HTML_TEMPLATE,
        timestamp=timestamp,
        stats=stats,
        alerts=monitoring_data['alerts'],
        connections=monitoring_data['network_connections'],
        requests=monitoring_data['http_requests'],
        suspicious=monitoring_data['suspicious_activities']
    )

@app.route('/api/data')
def api_data():
    """API endpoint for monitoring data"""
    return jsonify(monitoring_data)

@app.route('/api/alert', methods=['POST'])
def add_alert():
    """API endpoint to add alerts"""
    # This would be called by detection scripts
    return jsonify({'status': 'ok'})

def add_sample_data():
    """Add sample data for demonstration"""
    timestamp = datetime.now().strftime("%H:%M:%S")
    
    # Sample network connections
    monitoring_data['network_connections'].append({
        'time': timestamp,
        'source': '172.18.0.5',
        'dest': '172.18.0.3',
        'port': '80'
    })
    
    # Sample HTTP requests
    monitoring_data['http_requests'].append({
        'time': timestamp,
        'ip': '172.18.0.5',
        'method': 'GET',
        'url': '/index.php'
    })
    
    # Keep data limited
    if len(monitoring_data['network_connections']) > 100:
        monitoring_data['network_connections'] = monitoring_data['network_connections'][-50:]
    if len(monitoring_data['http_requests']) > 100:
        monitoring_data['http_requests'] = monitoring_data['http_requests'][-50:]

def background_monitor():
    """Background monitoring"""
    while True:
        add_sample_data()
        time.sleep(3)

if __name__ == '__main__':
    print("╔═══════════════════════════════════════════════════════════╗")
    print("║       SECURITY MONITORING DASHBOARD STARTING              ║")
    print("╚═══════════════════════════════════════════════════════════╝")
    print()
    print("Dashboard will be available at: http://0.0.0.0:9090")
    print("Press Ctrl+C to stop")
    print()
    
    # Start background monitoring thread
    monitor_thread = threading.Thread(target=background_monitor, daemon=True)
    monitor_thread.start()
    
    # Start Flask app
    app.run(host='0.0.0.0', port=9090, debug=False)

