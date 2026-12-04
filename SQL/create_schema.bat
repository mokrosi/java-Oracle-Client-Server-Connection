@echo off
setlocal

REM Move to project root (parent of SQL\)
cd /d "%~dp0.."

echo ============================================
echo   Oracle Database - Create Schema (Windows)
echo ============================================

where java >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] 'java' is not installed or not in your system PATH.
    pause
    exit /b 1
)

where javac >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] 'javac' is not installed or not in your system PATH.
    pause
    exit /b 1
)

set "DRIVER_JAR=lib\ojdbc8.jar"
set "DRIVER_URL=https://repo1.maven.org/maven2/com/oracle/database/jdbc/ojdbc8/21.9.0.0/ojdbc8-21.9.0.0.jar"

if not exist "lib" mkdir lib

if not exist "%DRIVER_JAR%" (
    echo [INFO] Oracle JDBC driver not found. Downloading ojdbc8.jar...
    curl -L -f -o "%DRIVER_JAR%" "%DRIVER_URL%" >nul 2>&1
    if %errorlevel% neq 0 (
        powershell -Command "Invoke-WebRequest -Uri '%DRIVER_URL%' -OutFile '%DRIVER_JAR%'"
    )
    if not exist "%DRIVER_JAR%" (
        echo [ERROR] Failed to download Oracle JDBC driver.
        pause
        exit /b 1
    )
)

if not exist "bin" mkdir bin

javac -cp "lib\*" -d bin src\SchemaInitializer.java
if %errorlevel% neq 0 (
    echo [ERROR] Compilation failed.
    pause
    exit /b 1
)

java -cp "bin;lib\*" SchemaInitializer

echo.
pause
endlocal
