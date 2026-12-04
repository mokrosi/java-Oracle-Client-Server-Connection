#!/usr/bin/env bash

echo "============================================"
echo "  Oracle JDBC CLI Client - Setup & Launch"
echo "============================================"

# 1. Environment Check (java)
if ! command -v java >/dev/null 2>&1; then
    echo "[ERROR] 'java' is not installed or not in your PATH."
    exit 1
fi
echo "[OK] Java runtime found."

# 2. Dependency Check & Auto-Download
DRIVER_JAR="lib/ojdbc8.jar"
DRIVER_URL="https://repo1.maven.org/maven2/com/oracle/database/jdbc/ojdbc8/21.9.0.0/ojdbc8-21.9.0.0.jar"

if [ ! -d "lib" ]; then
    echo "[INFO] Creating lib folder..."
    mkdir -p lib
fi

if [ ! -f "$DRIVER_JAR" ]; then
    echo "[INFO] Oracle JDBC driver not found. Downloading ojdbc8.jar..."
    if command -v curl >/dev/null 2>&1; then
        curl -L -f -o "$DRIVER_JAR" "$DRIVER_URL"
    elif command -v wget >/dev/null 2>&1; then
        wget -O "$DRIVER_JAR" "$DRIVER_URL"
    else
        echo "[ERROR] Neither curl nor wget is available to download the driver."
        exit 1
    fi

    if [ ! -f "$DRIVER_JAR" ]; then
        echo "[ERROR] Failed to download Oracle JDBC driver."
        exit 1
    fi
    echo "[OK] Downloaded ojdbc8.jar successfully."
else
    echo "[OK] Oracle JDBC driver found in lib/."
fi

# 3. Compile & 4. Run CLI Application
if command -v javac >/dev/null 2>&1; then
    mkdir -p bin
    echo "[INFO] Compiling Java source files..."
    javac -cp "lib/*" -d bin src/*.java || {
        echo "[ERROR] Compilation failed."
        exit 1
    }
    echo "[OK] Compilation successful."
    echo "[INFO] Starting Oracle CLI Client..."
    echo ""
    java -cp "bin:lib/*" OracleCliClient
else
    echo "[INFO] 'javac' not found; running single-file source directly with 'java'..."
    echo "[INFO] Starting Oracle CLI Client..."
    echo ""
    java -cp "lib/*" src/OracleCliClient.java
fi
