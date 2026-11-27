@echo off
wsl.exe -d Ubuntu -- /opt/metasploit-framework/bin/msfconsole %*
