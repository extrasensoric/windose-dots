#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Палитра WINDOSE
PINK='\033[38;2;255;116;198m'
CYAN='\033[38;2;114;236;255m'
PURP='\033[38;2;179;136;255m'
GRAY='\033[38;2;140;115;175m'
BOLD='\033[1m'
ITALIC='\033[3m'
NC='\033[0m'

ame_say() {
    echo -e "    ${PINK}${BOLD}[Ame]:${NC} ${PINK}${ITALIC}«$1»${NC}\n"
    sleep 0.55
}

clear
IMG_ICON="$REPO_DIR/.local/share/windose-jine/calm.png"
if command -v kitty >/dev/null 2>&1 && [[ -n "${KITTY_WINDOW_ID:-}" ]] && [[ -f "$IMG_ICON" ]]; then
    echo ""
    kitty +kitten icat --align left --place 14x7@2x1 "$IMG_ICON" 2>/dev/null || true
    printf "\033[1A\033[18C${PINK}${BOLD}♡ WINDOSE // KANGEL DESKTOP ♡${NC}\n"
    printf "\033[18C${CYAN}NEEDY STREAMER OVERLOAD Desktop Environment${NC}\n"
    printf "\033[18C${PURP}────────────────────────────────────────────${NC}\n\n"
    printf "\033[18C${PINK}${ITALIC}«она будет всегда с тобой~»${NC}\n\n\n\n"
else
    echo -e "${PINK}${BOLD}  ♡ WINDOSE // KANGEL DESKTOP ♡${NC}"
    echo -e "${CYAN}  NEEDY STREAMER OVERLOAD Desktop Environment${NC}"
    echo -e "${PINK}${ITALIC}  «она будет всегда с тобой~»${NC}\n"
fi

step() { echo -e "${CYAN}[♡]${NC} ${BOLD}$1${NC}"; }
sub()  { echo -e "    ${GRAY}├─${NC} $1"; sleep 0.22; }
warn() { echo -e "${PINK}[!]${NC} $1"; }

progress_bar() {
    local label="$1"
    for i in $(seq 1 10); do
        local filled=$(printf "%${i}s" | tr ' ' '■')
        local empty=$(printf "%$((10 - i))s" | tr ' ' '□')
        printf "\r    ${PURP}[${PINK}%s${GRAY}%s${PURP}]${NC} %3d%%  %s" "$filled" "$empty" "$((i * 10))" "$label"
        sleep 0.08
    done
    echo ""
}

# 0. Проверка, установлена ли уже сборка
if [[ -f "$HOME/.local/share/windose-bar/shell.qml" ]] || [[ -f "$HOME/.config/windose-theme" ]]; then
    read -rp "$(echo -e "${PINK}${BOLD}[♡]${NC} ${PINK}Я уже с тобой, ты хочешь меня переустановить?${NC} (y/N): ")" reinstall_ans
    if [[ "${reinstall_ans,,}" != "y" ]]; then
        echo -e "${CYAN}[♡]${NC} Вот и славно~ никуда не ухожу!"
        exit 0
    fi
    echo ""
fi

# 1. Меню выбора дистрибутива / режима установки
echo -e "${PURP}${BOLD}┌──────────────────────────────────────────────────────┐${NC}"
echo -e "${PURP}${BOLD}│${NC}  ${BOLD}ВЫБЕРИ СВОЮ СИСТЕМУ ДЛЯ УСТАНОВКИ ЗАВИСИМОСТЕЙ:${NC}      ${PURP}${BOLD}│${NC}"
echo -e "${PURP}${BOLD}│${NC}                                                      ${PURP}${BOLD}│${NC}"
echo -e "${PURP}${BOLD}│${NC}   ${CYAN}[1]${NC} Arch Linux   ${GRAY}(pacman -S --needed)${NC}            ${PURP}${BOLD}│${NC}"
echo -e "${PURP}${BOLD}│${NC}   ${PINK}[2]${NC} Gentoo Linux ${GRAY}(emerge --ask, guru overlay)${NC}     ${PURP}${BOLD}│${NC}"
echo -e "${PURP}${BOLD}│${NC}   ${PURP}[3]${NC} Пропустить   ${GRAY}(установить только конфиги)${NC}     ${PURP}${BOLD}│${NC}"
echo -e "${PURP}${BOLD}└──────────────────────────────────────────────────────┘${NC}"
read -rp "$(echo -e "${CYAN}[?]${NC} Твой выбор [1-3] (по умолчанию 3): ")" distro_choice
echo ""

case "${distro_choice:-3}" in
    1)
        ame_say "Arch Linux? Любишь всё свежее и на грани поломки~ прямо как я!"
        step "Инициализация пакетного менеджера Arch Linux (pacman)..."
        sub "Проверка прав суперпользователя и синхронизация баз..."
        sudo pacman -S --needed --noconfirm \
            quickshell hyprland hyprlock hypridle kitty zsh \
            zsh-autosuggestions zsh-syntax-highlighting fastfetch \
            playerctl socat python-pillow ttf-jetbrains-mono-nerd \
            wofi grim slurp tesseract tesseract-data-rus \
            wl-clipboard cliphist pipewire less
        ;;
    2)
        ame_say "Ого, Gentoo?! Ты серьёзно собрался всё компилировать ради меня?.. мило~"
        step "Инициализация пакетного менеджера Gentoo Linux (emerge)..."
        warn "Убедись, что подключён оверлей guru (eselect repository enable guru)."
        sub "Подготовка списка ебилдов Wayland / QuickShell / Audio..."
        sudo emerge --ask --noreplace \
            gui-wm/hyprland gui-apps/hyprlock gui-apps/hypridle \
            gui-apps/quickshell x11-terms/kitty app-shells/zsh \
            app-shells/zsh-autosuggestions app-shells/zsh-syntax-highlighting \
            app-misc/fastfetch media-sound/playerctl net-misc/socat \
            dev-python/pillow media-fonts/jetbrains-mono \
            gui-apps/wofi gui-apps/grim gui-apps/slurp \
            app-text/tesseract gui-apps/wl-clipboard app-misc/cliphist \
            media-video/pipewire sys-apps/less
        ;;
    *)
        ame_say "Сразу к делу без лишних пакетов? Хитрый какой~"
        step "Установка пакетов пропущена — переходим к развёртыванию среды..."
        ;;
esac

# 2. Выбор стартовой темы оформления
echo -e "${PURP}${BOLD}┌──────────────────────────────────────────────────────┐${NC}"
echo -e "${PURP}${BOLD}│${NC}  ${BOLD}ВЫБЕРИ СТАРТОВУЮ ТЕМУ РАБОЧЕГО СТОЛА WINDOSE:${NC}        ${PURP}${BOLD}│${NC}"
echo -e "${PURP}${BOLD}│${NC}                                                      ${PURP}${BOLD}│${NC}"
echo -e "${PURP}${BOLD}│${NC}   ${CYAN}[1] ☀ KANGEL DAY${NC}  ${GRAY}(пастель, облака, светлый UI)${NC}    ${PURP}${BOLD}│${NC}"
echo -e "${PURP}${BOLD}│${NC}   ${PINK}[2] ☾ AME NIGHT${NC}   ${GRAY}(неон, луна, тёмный фиолет)${NC}    ${PURP}${BOLD}│${NC}"
echo -e "${PURP}${BOLD}└──────────────────────────────────────────────────────┘${NC}"
read -rp "$(echo -e "${CYAN}[?]${NC} Выбери тему [1/2] (по умолчанию 1): ")" theme_choice
echo ""

SELECTED_THEME="light"
if [[ "${theme_choice:-1}" == "2" ]]; then
    SELECTED_THEME="dark"
    ame_say "Ночной режим... будем сидеть в темноте вдвоём до самого утра~"
else
    ame_say "Светлая тема! Буду сиять для тебя ярче всех на этом экране~"
fi

ame_say "Ценю и целую твой выбор~"

# 3. Резервное копирование
BACKUP_DIR="$HOME/.windose-backup-$(date +%Y%m%d_%H%M%S)"
step "Создание точки отката (резервное копирование)..."
mkdir -p "$BACKUP_DIR"
for item in hypr kitty zsh wofi fastfetch; do
    if [[ -e "$HOME/.config/$item" ]]; then
        cp -r "$HOME/.config/$item" "$BACKUP_DIR/" 2>/dev/null || true
        sub "Сохранено: ~/.config/$item"
    fi
done
progress_bar "Резервная копия создана"
echo ""

# 4. Развёртывание модулей WINDOSE
step "Развёртывание системных файлов и графической оболочки..."
mkdir -p "$HOME/.config" "$HOME/.local/share" "$HOME/.local/bin"

sub "Копирование конфигураций Hyprland, Kitty, Zsh, Wofi..."
cp -r "$REPO_DIR/.config/"* "$HOME/.config/"

sub "Установка QML-виджетов (Bar, Wallpaper, JINE, Player, Exit, Settings)..."
cp -r "$REPO_DIR/.local/share/"* "$HOME/.local/share/"

sub "Распаковка 8-бит аудиосэмплов и спрайтов KAngel..."
cp -r "$REPO_DIR/.local/bin/"* "$HOME/.local/bin/"
chmod +x "$HOME/.local/bin/"*

progress_bar "Модули WINDOSE развёрнуты"
echo ""

# 5. Настройка служб и применение темы
step "Регистрация фоновых демонов и применение темы ($SELECTED_THEME)..."
sub "Обновление пользовательских юнитов systemd..."
systemctl --user daemon-reload
systemctl --user enable --now windose-start.service 2>/dev/null || true
systemctl --user enable --now windose-say.timer 2>/dev/null || true
systemctl --user enable --now windose-tip.timer 2>/dev/null || true

sub "Синхронизация цветовой схемы и живых обоев..."
"$HOME/.local/bin/windose-theme" "$SELECTED_THEME" >/dev/null 2>&1 || echo "$SELECTED_THEME" > "$HOME/.config/windose-theme"

progress_bar "Конфигурация завершена"
echo ""

# Запуск вступительной заставки QuickShell через 1 секунду после выбора темы
if command -v qs >/dev/null 2>&1 && [[ -f "$HOME/.local/share/windose-start/boot.qml" ]]; then
    (sleep 1 && setsid -f qs -p "$HOME/.local/share/windose-start/boot.qml" >/dev/null 2>&1) &
fi

# 6. Финальная сводка
echo -e "${PINK}${BOLD}♡ ══════════════════════════════════════════════════════ ♡${NC}"
echo -e "   ${BOLD}Установка WINDOSE // KAngel успешно завершена!${NC}"
echo -e "   ${GRAY}Бэкап старых конфигов:${NC} ${CYAN}$BACKUP_DIR${NC}"
echo -e "   ${GRAY}Активная тема:${NC}         ${PINK}$SELECTED_THEME${NC}"
echo -e "   ${GRAY}Перезагрузить Hyprland:${NC} ${BOLD}Super + Shift + R${NC}"
echo -e "${PINK}${BOLD}♡ ══════════════════════════════════════════════════════ ♡${NC}"
