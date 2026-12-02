@echo off
REM ============================================================
REM  Customer Loyalty Rewards Engine - run all JUnit 5 tests
REM ============================================================
setlocal
cd /d "%~dp0"

where mvn >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Maven was not found. Install Apache Maven and make sure "mvn" is on the PATH.
    pause
    exit /b 1
)

echo Running all automated tests ^(first run downloads dependencies - please wait^)...
mvn test
set EXITCODE=%ERRORLEVEL%
echo.
if "%EXITCODE%"=="0" (
    echo ===== ALL TESTS PASSED =====
) else (
    echo ===== TESTS FAILED - see the output above =====
)
echo Detailed reports: target\surefire-reports
pause
exit /b %EXITCODE%
