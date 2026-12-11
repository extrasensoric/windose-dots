#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Палитра WINDOSE
PINK='\033[38;2;255;116;198m'
CYAN='\033[38;2;114;236;255m'
PURP='\033[38;2;179;136;255m'
BOLD='\033[1m'
NC='\033[0m'

clear
echo -e "${PINK}${BOLD}"
cat << 'BANNER'
  ♡ -------------------------------------------------- ♡
      _    _ _____ _   _ ______ _____ _____ _____ 

     | |  | |_   _| \ | |  _  \  _  /  ___|  ___|
     | |  | | | | |  \| | | | | | | \ `--.| |__  
     | |/\| | | | | . ` | | | | | | |`--. \  __| 
     \  /\  /_| |_| |\  | |/ /\ \_/ /\__/ / |___ 
      \/  \/ \___/\_| \_/___/  \___/\____/\____/ 
                                                 
          KAngel // Ame Desktop Environment
  ♡ -------------------------------------------------- ♡
BANNER
echo -e "${NC}"

step() { echo -e "${CYAN}[♡]${NC} ${BOLD}$1${NC}"; }
warn() { echo -e "${PINK}[!]${NC} $1"; }

# 1. Определение дистрибутива и установка зависимостей
DISTRO="unknown"
if [[ -f /etc/os-release ]]; then
    . /etc/os-release
    DISTRO="${ID:-unknown}"
fi

read -rp "$(echo -e "${PURP}[?]${NC} Установить системные зависимости автоматически? (y/N): ")" install_deps
if [[ "${install_deps,,}" == "y" ]]; then
    if [[ "$DISTRO" == "arch" || "${ID_LIKE:-}" == *"arch"* ]]; then
        step "Обнаружен Arch Linux. Ставлю пакеты через pacman..."
        sudo pacman -S --needed --noconfirm \
            quickshell hyprland hyprlock hypridle kitty zsh \
            zsh-autosuggestions zsh-syntax-highlighting fastfetch \
            playerctl socat python-pillow ttf-jetbrains-mono-nerd \
            wofi grim slurp tesseract tesseract-data-rus \
            wl-clipboard cliphist pipewire
    elif [[ "$DISTRO" == "gentoo" ]]; then
        step "Обнаружен Gentoo Linux. Ставлю пакеты через emerge..."
        warn "Убедись, что подключены оверлеи (например, guru) для quickshell / hyprland."
        sudo emerge --ask --noreplace \
            gui-wm/hyprland gui-apps/hyprlock gui-apps/hypridle \
            gui-apps/quickshell x11-terms/kitty app-shells/zsh \
            app-shells/zsh-autosuggestions app-shells/zsh-syntax-highlighting \
            app-misc/fastfetch media-sound/playerctl net-misc/socat \
            dev-python/pillow media-fonts/jetbrains-mono \
            gui-apps/wofi gui-apps/grim gui-apps/slurp \
            app-text/tesseract gui-apps/wl-clipboard app-misc/cliphist \
            media-video/pipewire
    else
        warn "Не удалось определить пакетный менеджер ($DISTRO). Установи зависимости вручную из README.md."
    fi
fi

# 2. Резервная копия существующих конфигов
BACKUP_DIR="$HOME/.windose-backup-$(date +%Y%m%d_%H%M%S)"
step "Создаю резервную копию текущих настроек в $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR"
for item in hypr kitty zsh wofi fastfetch; do
    [[ -e "$HOME/.config/$item" ]] && cp -r "$HOME/.config/$item" "$BACKUP_DIR/" 2>/dev/null || true
done

# 3. Копирование файлов
step "Копирую конфиги в ~/.config..."
mkdir -p "$HOME/.config" "$HOME/.local/share" "$HOME/.local/bin"
cp -r "$REPO_DIR/.config/"* "$HOME/.config/"

step "Копирую виджеты, звуки и спрайты в ~/.local/share..."
cp -r "$REPO_DIR/.local/share/"* "$HOME/.local/share/"

step "Устанавливаю исполняемые скрипты в ~/.local/bin..."
cp -r "$REPO_DIR/.local/bin/"* "$HOME/.local/bin/"
chmod +x "$HOME/.local/bin/"*

# 4. Настройка systemd-таймеров
step "Активирую фоновые таймеры и реакции KAngel..."
systemctl --user daemon-reload
systemctl --user enable --now windose-start.service 2>/dev/null || true
systemctl --user enable --now windose-say.timer 2>/dev/null || true
systemctl --user enable --now windose-tip.timer 2>/dev/null || true

# 5. Инициализация темы
[[ -f "$HOME/.config/windose-theme" ]] || echo "light" > "$HOME/.config/windose-theme"

echo ""
echo -e "${PINK}${BOLD}✨ Установка WINDOSE завершена успешно! ✨${NC}"
echo -e "${CYAN}→${NC} Бэкап старых файлов лежит в: ${BOLD}$BACKUP_DIR${NC}"
echo -e "${CYAN}→${NC} Нажми ${BOLD}Super + Shift + R${NC} для перезагрузки Hyprland."
echo -e "${CYAN}→${NC} Кнопка ${BOLD}⚙${NC} в правом верхнем углу переключает дневную и ночную темы."
