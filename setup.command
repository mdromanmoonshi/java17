#!/bin/bash

set -u

SCRIPT_NAME="Java 17 Auto Setup"
BREW_PREFIX=""

pause_and_exit() {
    local code="${1:-0}"
    echo
    read -r -p "Press Enter to exit..." _
    exit "$code"
}

print_header() {
    echo "======================================"
    echo "       ${SCRIPT_NAME}"
    echo "======================================"
    echo
}

add_line_if_missing() {
    local line="$1"
    local file="$2"

    touch "$file"
    if ! grep -Fqx "$line" "$file" 2>/dev/null; then
        printf '%s\n' "$line" >> "$file"
    fi
}

find_homebrew() {
    if command -v brew >/dev/null 2>&1; then
        BREW_PREFIX="$(brew --prefix)"
        return 0
    fi

    if [ -x "/opt/homebrew/bin/brew" ]; then
        BREW_PREFIX="/opt/homebrew"
        return 0
    fi

    if [ -x "/usr/local/bin/brew" ]; then
        BREW_PREFIX="/usr/local"
        return 0
    fi

    return 1
}

configure_homebrew() {
    if [ -n "$BREW_PREFIX" ] && [ -x "$BREW_PREFIX/bin/brew" ]; then
        eval "$("$BREW_PREFIX/bin/brew" shellenv)"
        add_line_if_missing 'eval "$(/opt/homebrew/bin/brew shellenv)"' "$HOME/.zprofile"
        if [ "$BREW_PREFIX" = "/usr/local" ]; then
            # Replace the Apple Silicon line if it was previously added by mistake.
            sed -i '' '\|^eval "$(/opt/homebrew/bin/brew shellenv)"$|d' "$HOME/.zprofile" 2>/dev/null || true
            add_line_if_missing 'eval "$(/usr/local/bin/brew shellenv)"' "$HOME/.zprofile"
        fi
        return 0
    fi

    return 1
}

install_homebrew() {
    echo "[!] Homebrew not found."
    echo "[*] Installing Homebrew..."
    echo

    if ! /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; then
        echo
        echo "[✗] Homebrew installation failed."
        pause_and_exit 1
    fi

    if ! find_homebrew; then
        echo
        echo "[✗] Homebrew installation completed, but Homebrew could not be located."
        echo "    Please open a new Terminal window and run this setup again."
        pause_and_exit 1
    fi

    configure_homebrew || {
        echo
        echo "[✗] Could not configure Homebrew PATH."
        pause_and_exit 1
    }

    echo "[✓] Homebrew installed and configured."
}

setup_java17() {
    echo
    echo "[*] Checking Java 17..."

    local java17_home=""
    java17_home=$(/usr/libexec/java_home -v 17 2>/dev/null || true)

    if [ -n "$java17_home" ] && [ -x "$java17_home/bin/java" ]; then
        echo "[✓] Java 17 is already installed."
    else
        echo "[!] Java 17 not found."
        echo "[*] Installing Java 17 with Homebrew..."
        echo

        if ! brew install openjdk@17; then
            echo
            echo "[✗] Java 17 installation failed."
            pause_and_exit 1
        fi

        # Register Homebrew OpenJDK with macOS so /usr/libexec/java_home can find it.
        local jdk_source
        jdk_source="$(brew --prefix openjdk@17)/libexec/openjdk.jdk"

        if [ -d "$jdk_source" ]; then
            echo "[*] Registering Java 17 with macOS..."
            sudo mkdir -p /Library/Java/JavaVirtualMachines
            sudo ln -sfn "$jdk_source" \
                /Library/Java/JavaVirtualMachines/openjdk-17.jdk
        fi

        java17_home=$(/usr/libexec/java_home -v 17 2>/dev/null || true)

        if [ -z "$java17_home" ] || [ ! -x "$java17_home/bin/java" ]; then
            echo
            echo "[✗] Java 17 was installed, but macOS could not detect the JDK."
            echo "    Try opening a new Terminal window and run this setup again."
            pause_and_exit 1
        fi

        echo "[✓] Java 17 installed successfully."
    fi

    export JAVA_HOME="$java17_home"
    export PATH="$JAVA_HOME/bin:$PATH"

    # Persist Java 17 for future zsh login shells without creating duplicates.
    add_line_if_missing 'export JAVA_HOME=$(/usr/libexec/java_home -v 17)' "$HOME/.zprofile"
    add_line_if_missing 'export PATH="$JAVA_HOME/bin:$PATH"' "$HOME/.zprofile"

    # Apply the profile settings to this setup process as well.
    export JAVA_HOME="$java17_home"
    export PATH="$JAVA_HOME/bin:$PATH"
}

verify_java17() {
    echo
    echo "======================================"
    echo "        Setup Completed!"
    echo "======================================"
    echo

    echo "Java version:"
    java -version

    echo
    echo "Javac version:"
    javac -version

    echo
    echo "JAVA_HOME:"
    echo "$JAVA_HOME"

    echo
    echo "[✓] Java 17 setup is complete."
}

main() {
    print_header

    if find_homebrew; then
        configure_homebrew || {
            echo "[✗] Homebrew was found but could not be configured."
            pause_and_exit 1
        }
        echo "[✓] Homebrew is already installed."
    else
        install_homebrew
    fi

    setup_java17
    verify_java17
    pause_and_exit 0
}

main "$@"
