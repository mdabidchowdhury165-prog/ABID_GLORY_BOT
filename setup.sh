#!/data/data/com.termux/files/usr/bin/env bash
set -o pipefail

# ANSI Colors
CYAN="\033[96m"
GREEN="\033[92m"
YELLOW="\033[93m"
RED="\033[91m"
MAGENTA="\033[95m"
WHITE="\033[97m"
BOLD="\033[1m"
RESET="\033[0m"

REPO_URL="https://github.com/mdabidchowdhury165-prog/ABID-BR-RANK-GLORY-BOT-.git"
RAW_BASE="https://raw.githubusercontent.com/mdabidchowdhury165-prog/ABID-BR-RANK-GLORY-BOT-/refs/heads/main"
APP_DIR="ABID-BR-RANK-GLORY-BOT-"
WHATSAPP_CHANNEL="https://whatsapp.com/channel/0029VbEJujo0gcfHvCPAbV0t"
COLORS=("$CYAN" "$MAGENTA" "$GREEN" "$YELLOW" "$WHITE")

show_banner() {
    local tick="${1:-0}"
    local b_idx=$((tick % ${#COLORS[@]}))
    local t_idx=$(((tick + 2) % ${#COLORS[@]}))
    local b_col="${COLORS[$b_idx]}"
    local t_col="${COLORS[$t_idx]}"

    clear
    echo -e "${b_col}${BOLD}╔══════════════════════════════════════════════╗"
    echo -e "║        █████╗ ██████╗ ██╗██████╗             ║"
    echo -e "║       ██╔══██╗██╔══██╗██║██╔══██╗            ║"
    echo -e "║       ███████║██████╔╝██║██║  ██║            ║"
    echo -e "║       ██╔══██║██╔══██╗██║██║  ██║            ║"
    echo -e "║       ██║  ██║██████╔╝██║██████╔╝            ║"
    echo -e "║       ╚═╝  ╚═╝╚═════╝ ╚═╝╚═════╝             ║"
    echo -e "║                ${t_col}VIP GLORY BOT${b_col}                 ║"
    echo -e "╚══════════════════════════════════════════════╝"
    echo -e "${WHITE}      ABID VIP  |  DEVELOPED BY ABID VIP"
    echo -e "${GREEN}  WhatsApp: ${WHITE}${WHATSAPP_CHANNEL}${RESET}"
    echo ""
}

spinner_bar() {
    local duration="${1:-1}"
    local label="$2"
    local frames=("⠋" "⠙" "⠹" "⠸" "⠼" "⠴" "⠦" "⠧" "⠇" "⠏")
    local steps=$((duration * 10))
    [ "$steps" -lt 5 ] && steps=5

    for ((i = 1; i <= steps; i++)); do
        local f_idx=$(((i - 1) % ${#frames[@]}))
        local filled=$((i * 24 / steps))
        local empty=$((24 - filled))
        local bar=""
        for ((f = 0; f < filled; f++)); do bar="${bar}█"; done
        for ((e = 0; e < empty; e++)); do bar="${bar}░"; done
        printf "\r${CYAN}${frames[$f_idx]}${RESET} %b ${GREEN}[%s]${RESET}" "$label" "$bar"
        sleep 0.08
    done
    echo ""
}

install_system_deps() {
    if [ -d "/data/data/com.termux" ] || [[ "$PREFIX" == *"com.termux"* ]]; then
        echo -e "${YELLOW}[*] Termux detected. Checking system packages...${RESET}"
        pkg update -y >/dev/null 2>&1 || true
        pkg install -y git curl python clang openssl libffi make >/dev/null 2>&1 || true
        echo -e "${GREEN}[✓] Termux system packages ready.${RESET}"
    fi
}

get_python_cmd() {
    if command -v python >/dev/null 2>&1; then
        echo "python"
    elif command -v python3 >/dev/null 2>&1; then
        echo "python3"
    else
        echo ""
    fi
}

prepare_repo_dir() {
    if [ -f "app.py" ] && [ -d ".git" ]; then
        echo -e "${GREEN}[✓] Repository directory detected. Updating safely...${RESET}"
        git pull --ff-only >/dev/null 2>&1 || true
        return 0
    fi

    if [ -d "$APP_DIR" ]; then
        echo -e "${YELLOW}[*] Folder '$APP_DIR' exists. Updating files...${RESET}"
        cd "$APP_DIR" || return 1
        git pull --ff-only >/dev/null 2>&1 || true
        return 0
    fi

    echo -e "${CYAN}[*] Cloning VIP GLORY BOT repository...${RESET}"
    if git clone "$REPO_URL" "$APP_DIR" >/dev/null 2>&1; then
        cd "$APP_DIR" || return 1
        echo -e "${GREEN}[✓] Repository cloned successfully.${RESET}"
    else
        echo -e "${YELLOW}[!] Git clone unavailable. Fetching core files directly...${RESET}"
        mkdir -p "$APP_DIR" && cd "$APP_DIR" || return 1
        curl -fsSL "$RAW_BASE/app.py" -o app.py 2>/dev/null || true
        curl -fsSL "$RAW_BASE/br_engine.py" -o br_engine.py 2>/dev/null || true
        curl -fsSL "$RAW_BASE/requirements.txt" -o requirements.txt 2>/dev/null || true
    fi
}

install_python_deps() {
    local py_cmd
    py_cmd="$(get_python_cmd)"
    if [ -z "$py_cmd" ]; then
        echo -e "${RED}[✗] Python not found! Please install Python first.${RESET}"
        exit 1
    fi

    if [ ! -f "requirements.txt" ]; then
        curl -fsSL "$RAW_BASE/requirements.txt" -o requirements.txt 2>/dev/null || true
    fi

    local default_pkgs=(
        "aiohttp"
        "httpx"
        "pycryptodome"
        "protobuf"
        "protobuf-decoder"
        "requests"
        "urllib3"
        "google-play-scraper"
    )
    local pkgs=()

    if [ -f "requirements.txt" ]; then
        while IFS= read -r line || [ -n "$line" ]; do
            line="${line%%#*}"
            line="${line%%;*}"
            line="$(echo "$line" | xargs)"
            [ -n "$line" ] && pkgs+=("$line")
        done < "requirements.txt"
    fi

    [ "${#pkgs[@]}" -eq 0 ] && pkgs=("${default_pkgs[@]}")

    local total="${#pkgs[@]}"
    echo -e "\n${MAGENTA}${BOLD}[*] Installing ${total} Python modules safely...${RESET}\n"
    "$py_cmd" -m pip install --upgrade pip >/dev/null 2>&1 || true

    local idx=0
    for pkg in "${pkgs[@]}"; do
        idx=$((idx + 1))
        local pct=$((idx * 100 / total))
        show_banner "$idx"
        echo -e "${WHITE}${BOLD}Progress: ${idx}/${total} (${pct}%)${RESET}\n"
        spinner_bar 1 "Installing ${YELLOW}${pkg}${RESET}"

        if "$py_cmd" -m pip install --no-cache-dir "$pkg" >/dev/null 2>&1; then
            echo -e "${GREEN}[✓] Installed: ${pkg}${RESET}"
        elif "$py_cmd" -m pip install --no-cache-dir --break-system-packages "$pkg" >/dev/null 2>&1; then
            echo -e "${GREEN}[✓] Installed: ${pkg}${RESET}"
        else
            echo -e "${RED}[✗] Failed to install: ${pkg}${RESET}"
        fi
        sleep 0.2
    done
}

launch_app() {
    local py_cmd
    py_cmd="$(get_python_cmd)"
    show_banner 3
    echo -e "${GREEN}${BOLD}[✓] All checks passed! Starting VIP GLORY BOT...${RESET}\n"
    sleep 1

    if [ -f "app.py" ] && [ -n "$py_cmd" ]; then
        exec "$py_cmd" app.py
    else
        echo -e "${RED}[✗] app.py not found in $(pwd)!${RESET}"
        exit 1
    fi
}

show_banner 0
spinner_bar 1 "Initializing VIP GLORY BOT"
install_system_deps
prepare_repo_dir
install_python_deps
launch_app
