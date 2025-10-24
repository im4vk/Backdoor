#!/usr/bin/env python3
"""
Simple Directory Brute Force Tool
Similar to dirb/dirbuster
"""

import sys
import requests
from concurrent.futures import ThreadPoolExecutor
import urllib3

# Suppress SSL warnings
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

# Color codes
GREEN = '\033[0;32m'
YELLOW = '\033[1;33m'
RED = '\033[0;31m'
BLUE = '\033[0;34m'
NC = '\033[0m'

# Common web paths wordlist
WORDLIST = [
    'admin', 'admin.php', 'login', 'login.php', 'administrator',
    'upload', 'upload.php', 'uploads', 'files', 'file',
    'backup', 'backups', 'db', 'database', 'sql',
    'config', 'config.php', 'configuration', 'settings',
    'test', 'test.php', 'testing', 'debug', 'dev',
    'api', 'api.php', 'rest', 'webhook',
    'shell', 'shell.php', 'cmd', 'command',
    'backdoor', '.backdoor.php', 'webshell', 'c99',
    'phpmyadmin', 'pma', 'adminer',
    'wp-admin', 'wp-login', 'wordpress',
    'install', 'setup', 'installer',
    'cgi-bin', 'scripts', 'includes',
    'images', 'img', 'css', 'js',
    'assets', 'static', 'public',
    'private', 'secret', 'hidden',
    'old', 'backup', 'temp', 'tmp',
    'logs', 'log', 'access.log',
    '.git', '.svn', '.env', '.htaccess',
    'README', 'readme.txt', 'info.php', 'phpinfo.php',
    'index.html', 'index.php', 'default.php',
    'robots.txt', 'sitemap.xml'
]

def check_path(url, path):
    """Check if a path exists on the target"""
    try:
        target = f"{url}/{path}"
        response = requests.get(target, timeout=5, verify=False, allow_redirects=False)
        
        if response.status_code == 200:
            size = len(response.content)
            print(f"{GREEN}[200] {target:60} [{size} bytes]{NC}")
            return (target, response.status_code, size)
        elif response.status_code == 301 or response.status_code == 302:
            print(f"{YELLOW}[{response.status_code}] {target:60} [Redirect]{NC}")
            return (target, response.status_code, 0)
        elif response.status_code == 403:
            print(f"{BLUE}[403] {target:60} [Forbidden]{NC}")
            return (target, response.status_code, 0)
            
    except requests.exceptions.RequestException:
        pass
    
    return None

def main():
    if len(sys.argv) < 2:
        print(f"Usage: {sys.argv[0]} <target_url>")
        print(f"Example: {sys.argv[0]} http://victim-app:80")
        sys.exit(1)
    
    target_url = sys.argv[1].rstrip('/')
    
    print(f"{BLUE}╔═══════════════════════════════════════════════════════════╗{NC}")
    print(f"{BLUE}║           DIRECTORY ENUMERATION TOOL                     ║{NC}")
    print(f"{BLUE}╚═══════════════════════════════════════════════════════════╝{NC}")
    print()
    print(f"{YELLOW}[*] Target: {target_url}{NC}")
    print(f"{YELLOW}[*] Wordlist size: {len(WORDLIST)} entries{NC}")
    print()
    print(f"{GREEN}[*] Starting scan...{NC}")
    print()
    
    found_paths = []
    
    # Use thread pool for faster scanning
    with ThreadPoolExecutor(max_workers=10) as executor:
        futures = [executor.submit(check_path, target_url, path) for path in WORDLIST]
        
        for future in futures:
            result = future.result()
            if result:
                found_paths.append(result)
    
    print()
    print(f"{BLUE}╔═══════════════════════════════════════════════════════════╗{NC}")
    print(f"{BLUE}║                    SCAN COMPLETE                          ║{NC}")
    print(f"{BLUE}╚═══════════════════════════════════════════════════════════╝{NC}")
    print()
    print(f"{YELLOW}Summary:{NC}")
    print(f"  Total paths tested: {len(WORDLIST)}")
    print(f"  Paths found: {len(found_paths)}")
    print()
    
    if found_paths:
        print(f"{GREEN}Discovered paths:{NC}")
        for path, code, size in found_paths:
            print(f"  [{code}] {path}")

if __name__ == "__main__":
    main()

