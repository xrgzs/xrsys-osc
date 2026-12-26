@echo off
setlocal
set "state=%SystemDrive%\Windows\Setup\xrsys-firewall-ready.flag"
set "log=%SystemDrive%\Windows\Setup\xrsys-firewall.log"
set "inrule=XRSYS-OSC-Deployment-Block-In-CE9431B2"
set "outrule=XRSYS-OSC-Deployment-Block-Out-CE9431B2"

if /i "%~1"=="block" goto block
if /i "%~1"=="unblock" goto unblock
echo ERROR: Expected block or unblock.
exit /b 1

:block
echo Deployment firewall rules apply only while Windows Firewall is enabled.
if exist "%state%" exit /b 0
call netsh advfirewall firewall add rule name="%inrule%" dir=in action=block profile=any >>"%log%" 2>&1
if errorlevel 1 goto failed
call netsh advfirewall firewall add rule name="%outrule%" dir=out action=block profile=any >>"%log%" 2>&1
if errorlevel 1 goto failed
echo ready>"%state%" || goto failed
exit /b 0

:unblock
if not exist "%state%" exit /b 0
call netsh advfirewall firewall delete rule name="%inrule%" dir=in >>"%log%" 2>&1
if errorlevel 1 goto failed
call netsh advfirewall firewall delete rule name="%outrule%" dir=out >>"%log%" 2>&1
if errorlevel 1 goto failed
del /f /q "%state%" || goto failed
exit /b 0

:failed
echo ERROR: Deployment firewall operation failed; inspect "%log%".
echo ERROR: Deployment firewall operation failed.>>"%log%"
exit /b 1
