@echo off
rem CMD AutoRun hook (installed by Set-LinuxOnly.ps1).
rem A bare interactive "cmd" jumps into Ubuntu. Anything started with /c or /k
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
rem Open a real Linux Terminal window (default profile) and close this CMD one,
rem so there is no "Command Prompt" title or Microsoft banner.
cls
start "" wt.exe
exit
