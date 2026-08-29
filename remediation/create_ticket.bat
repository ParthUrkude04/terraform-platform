@echo off
echo ==========================================
echo Terraform Platform - Remediation Ticket
echo ==========================================
echo.

set RESOURCE=%1
set POLICY=%2
set STATUS=%3

echo Resource: %RESOURCE%
echo Violated Policy: %POLICY%
echo Status: %STATUS%
echo Detection Time: %date% %time%
echo.
echo Recommended Fix:
echo Remove 0.0.0.0/0 access from SSH port 22.
echo Restrict SSH access to an approved IP address.
echo.
echo Remediation ticket generated successfully.
echo.
pause