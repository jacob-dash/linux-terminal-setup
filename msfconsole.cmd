@echo off
wsl.exe -d Ubuntu -u root -- /usr/local/sbin/msf-tor-run %*
