@echo off
REM ============================================================
REM  Customer Loyalty Rewards Engine - run the console application
REM  Usage:  run.bat                 normal start
REM          run.bat --seed-demo     also load 3 demo customers
REM          run.bat --db my.db      use another SQLite file
REM ============================================================
setlocal
cd /d "%~dp0"

where java >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Java was not found. Install JDK 17 or newer and make sure "java" is on the PATH.
    pause
    exit /b 1
)
where mvn >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Maven was not found. Install Apache Maven and make sure "mvn" is on the PATH.
    pause
    exit /b 1
)

echo Building and starting the application ^(the first run downloads dependencies - please wait^)...
mvn -q -DskipTests compile exec:java "-Dexec.args=%*"
set EXITCODE=%ERRORLEVEL%
if not "%EXITCODE%"=="0" (
    echo.
    echo [ERROR] The application exited with code %EXITCODE%.
    pause
)
exit /b %EXITCODE%
