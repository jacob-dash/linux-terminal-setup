@echo off
rem CMD AutoRun hook (installed by Set-LinuxOnly.ps1).
rem A bare interactive "cmd" jumps into Linux. Anything started with /c or /k
rem (scripts, programs, "cmd /c ...") is left alone. Real CMD: run "cmd /d".
setlocal EnableDelayedExpansion
set "l=!CMDCMDLINE!"
set "t=!l:/c=!"
if not "!t!"=="!l!" exit /b 0
set "t=!l:/k=!"
if not "!t!"=="!l!" exit /b 0
if defined CMD_NO_LINUX exit /b 0
if defined CMD_LINUX_DRYRUN (echo WOULD-SWITCH-TO-LINUX& exit /b 0)
endlocal
rem Run Linux right here in this window. (Handing off to a new wt.exe window and
rem closing this one raced Terminal's shutdown and sometimes opened nothing.)
rem cls wipes the Microsoft banner; title replaces "Command Prompt".
cls
title __DISTRO__
wsl.exe -d __DISTRO__ --cd "__DESKTOP__"
exit
