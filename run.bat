@echo off
setlocal

echo ============================================
echo   Oracle JDBC CLI Client - Setup ^& Launch
echo ============================================

REM 1. Environment Check (java and javac)
where java >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] 'java' is not installed or not in your system PATH.
    echo Please install JDK 8 or higher and add it to PATH.
    pause
    exit /b 1
)

where javac >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] 'javac' is not installed or not in your system PATH.
    echo Please install JDK 8 or higher and add it to PATH.
    pause
    exit /b 1
)

echo [OK] Java environment found.

REM 2. Dependency Check & Auto-Download
set "DRIVER_JAR=lib\ojdbc8.jar"
set "DRIVER_URL=https://repo1.maven.org/maven2/com/oracle/database/jdbc/ojdbc8/21.9.0.0/ojdbc8-21.9.0.0.jar"

if not exist "lib" (
    echo [INFO] Creating lib folder...
    mkdir lib
)

if not exist "%DRIVER_JAR%" (
    echo [INFO] Oracle JDBC driver not found. Downloading ojdbc8.jar...
    curl -L -f -o "%DRIVER_JAR%" "%DRIVER_URL%" >nul 2>&1
    if %errorlevel% neq 0 (
        echo [INFO] curl failed, trying PowerShell download...
        powershell -Command "Invoke-WebRequest -Uri '%DRIVER_URL%' -OutFile '%DRIVER_JAR%'"
    )

    if not exist "%DRIVER_JAR%" (
        echo [ERROR] Failed to download Oracle JDBC driver.
        echo Please download ojdbc8.jar manually and place it inside the lib\ folder.
        pause
        exit /b 1
    )
    echo [OK] Downloaded ojdbc8.jar successfully.
) else (
    echo [OK] Oracle JDBC driver found in lib\.
)

REM 3. Compile Java Source Files
if not exist "bin" (
    mkdir bin
)

echo [INFO] Compiling Java source files...
javac -cp "lib\*" -d bin src\*.java
if %errorlevel% neq 0 (
    echo [ERROR] Compilation failed. Please check the errors above.
    pause
    exit /b 1
)
echo [OK] Compilation successful.

REM 4. Run CLI Application
echo [INFO] Starting Oracle CLI Client...
echo.
java -cp "bin;lib\*" OracleCliClient

echo.
pause
endlocal
