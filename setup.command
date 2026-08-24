bash <<'EOF'
set -e

DOWNLOAD_DIR="$(pwd)"
DESKTOP_DIR="$HOME/Desktop"
VENV_DIR="$DOWNLOAD_DIR/.gdown-venv"

echo "======================================"
echo "        Loder Auto Setup"
echo "======================================"
echo ""
echo "Download location:"
echo "$DOWNLOAD_DIR"
echo ""

# --------------------------------------------------
# 1. Check Python 3
# --------------------------------------------------

if command -v python3 >/dev/null 2>&1; then
    echo "[✓] Python 3 is already installed."
    python3 --version
else
    echo "[!] Python 3 not found."
    echo ""

    # --------------------------------------------------
    # 2. Check / Install Homebrew
    # --------------------------------------------------

    if command -v brew >/dev/null 2>&1; then
        echo "[✓] Homebrew is already installed."
    else
        echo "[!] Homebrew not found."
        echo "[*] Installing Homebrew..."
        echo ""

        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

        # Apple Silicon
        if [ -x "/opt/homebrew/bin/brew" ]; then
            eval "$(/opt/homebrew/bin/brew shellenv)"
            export PATH="/opt/homebrew/bin:$PATH"

            if ! grep -q '/opt/homebrew/bin/brew shellenv' "$HOME/.zprofile" 2>/dev/null; then
                echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
            fi

        # Intel
        elif [ -x "/usr/local/bin/brew" ]; then
            eval "$(/usr/local/bin/brew shellenv)"
            export PATH="/usr/local/bin:$PATH"

            if ! grep -q '/usr/local/bin/brew shellenv' "$HOME/.zprofile" 2>/dev/null; then
                echo 'eval "$(/usr/local/bin/brew shellenv)"' >> "$HOME/.zprofile"
            fi
        else
            echo "[✗] Homebrew installation failed."
            exit 1
        fi
    fi

    # --------------------------------------------------
    # 3. Install Python 3
    # --------------------------------------------------

    echo ""
    echo "[*] Installing Python 3..."
    brew install python

    # Refresh PATH
    if [ -x "/opt/homebrew/bin/python3" ]; then
        export PATH="/opt/homebrew/bin:$PATH"
    elif [ -x "/usr/local/bin/python3" ]; then
        export PATH="/usr/local/bin:$PATH"
    fi

    if ! command -v python3 >/dev/null 2>&1; then
        echo "[✗] Python 3 installation failed."
        exit 1
    fi

    echo "[✓] Python 3 installed successfully."
    python3 --version
fi

echo ""

# --------------------------------------------------
# 4. Create isolated Python environment
# --------------------------------------------------

if [ ! -d "$VENV_DIR" ]; then
    echo "[*] Creating Python virtual environment..."
    python3 -m venv "$VENV_DIR"
else
    echo "[✓] Python virtual environment already exists."
fi

# Activate virtual environment
source "$VENV_DIR/bin/activate"

echo "[*] Updating pip..."
python -m pip install --upgrade pip --quiet

# --------------------------------------------------
# 5. Install gdown
# --------------------------------------------------

if python -c "import gdown" >/dev/null 2>&1; then
    echo "[✓] gdown is already installed."
else
    echo "[*] Installing gdown..."
    python -m pip install gdown
fi

echo ""
echo "======================================"
echo "       Downloading Required Files"
echo "======================================"
echo ""

# --------------------------------------------------
# 6. Download File 1
# --------------------------------------------------

echo "[1/3] Downloading Loder.jar..."

"$VENV_DIR/bin/gdown" \
"1bW7DAirK6aGDwa5ejShDbss0OMpm1p-l" \
-O "$DOWNLOAD_DIR/Loder.jar"

if [ ! -f "$DOWNLOAD_DIR/Loder.jar" ]; then
    echo "[✗] Loder.jar download failed."
    exit 1
fi

echo "[✓] Loder.jar downloaded."

# --------------------------------------------------
# 7. Download File 2
# --------------------------------------------------

echo ""
echo "[2/3] Downloading second file..."

"$VENV_DIR/bin/gdown" \
"1wa1dJXukn7ruH10VA8x-icqMyc1DUPgv" \
--output "$DOWNLOAD_DIR"

echo "[✓] Second file downloaded."

# --------------------------------------------------
# 8. Download File 3
# --------------------------------------------------

echo ""
echo "[3/3] Downloading third file..."

"$VENV_DIR/bin/gdown" \
"1lqHu6NF1ePIAbl6pG-QU2rw8w0VsZGSy" \
--output "$DOWNLOAD_DIR"

echo "[✓] Third file downloaded."

# --------------------------------------------------
# 9. Create launcher in download folder
# --------------------------------------------------

echo ""
echo "[*] Creating Run-Loder.command..."

cat > "$DOWNLOAD_DIR/Run-Loder.command" <<'LAUNCHER'
#!/bin/bash

cd "$(dirname "$0")"

echo "======================================"
echo "             Loder"
echo "======================================"
echo ""

# Check Java 17
if ! /usr/libexec/java_home -v 17 >/dev/null 2>&1; then
    echo "[✗] Java 17 is not installed."
    echo ""
    echo "Please install Java 17 first."
    read -p "Press Enter to exit..."
    exit 1
fi

export JAVA_HOME=$(/usr/libexec/java_home -v 17)
export PATH="$JAVA_HOME/bin:$PATH"

echo "[✓] Java 17 detected."
echo ""

java -jar Loder.jar

echo ""
read -p "Press Enter to exit..."
LAUNCHER

chmod +x "$DOWNLOAD_DIR/Run-Loder.command"

# --------------------------------------------------
# 10. Create Desktop launcher
# --------------------------------------------------

echo "[*] Creating Desktop launcher..."

cat > "$DESKTOP_DIR/Run-Loder.command" <<LAUNCHER
#!/bin/bash

cd "$DOWNLOAD_DIR"

echo "======================================"
echo "             Loder"
echo "======================================"
echo ""

if ! /usr/libexec/java_home -v 17 >/dev/null 2>&1; then
    echo "[✗] Java 17 is not installed."
    echo ""
    echo "Please install Java 17 first."
    read -p "Press Enter to exit..."
    exit 1
fi

export JAVA_HOME=\$(/usr/libexec/java_home -v 17)
export PATH="\$JAVA_HOME/bin:\$PATH"

echo "[✓] Java 17 detected."
echo ""

java -jar Loder.jar

echo ""
read -p "Press Enter to exit..."
LAUNCHER

chmod +x "$DESKTOP_DIR/Run-Loder.command"

# --------------------------------------------------
# 11. Final result
# --------------------------------------------------

echo ""
echo "======================================"
echo "          Setup Completed!"
echo "======================================"
echo ""
echo "[✓] Python 3 available"
echo "[✓] gdown installed"
echo "[✓] Loder.jar downloaded"
echo "[✓] All required files downloaded"
echo "[✓] Run-Loder.command created"
echo "[✓] Desktop launcher created"
echo ""
echo "Download folder:"
echo "$DOWNLOAD_DIR"
echo ""
echo "Desktop:"
echo "$DESKTOP_DIR/Run-Loder.command"
echo ""
echo "Double-click 'Run-Loder.command' to start Loder."
echo ""

deactivate 2>/dev/null || true

read -p "Press Enter to exit..."
EOF
