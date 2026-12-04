#!/usr/bin/env bash

# Move to project root (parent of SQL/)
cd "$(dirname "$0")/.." || exit 1

echo "============================================"
echo "  Oracle Database - Create Schema (Linux)"
echo "============================================"

if ! command -v java >/dev/null 2>&1; then
    echo "[ERROR] 'java' is not installed or not in your PATH."
    exit 1
fi

DRIVER_JAR="lib/ojdbc8.jar"
DRIVER_URL="https://repo1.maven.org/maven2/com/oracle/database/jdbc/ojdbc8/21.9.0.0/ojdbc8-21.9.0.0.jar"

if [ ! -d "lib" ]; then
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
fi

if command -v javac >/dev/null 2>&1; then
    mkdir -p bin
    javac -cp "lib/*" -d bin src/SchemaInitializer.java || exit 1
    java -cp "bin:lib/*" SchemaInitializer
else
    java -cp "lib/*" src/SchemaInitializer.java
fi
