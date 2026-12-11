#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[WINDOSE] Копирую конфиги, скрипты и ассеты..."
mkdir -p "$HOME/.config" "$HOME/.local/share" "$HOME/.local/bin"
cp -r "$REPO_DIR/.config/"* "$HOME/.config/"
cp -r "$REPO_DIR/.local/share/"* "$HOME/.local/share/"
cp -r "$REPO_DIR/.local/bin/"* "$HOME/.local/bin/"

chmod +x "$HOME/.local/bin/"*

echo "[WINDOSE] Включаю systemd-таймеры и сервисы..."
systemctl --user daemon-reload
systemctl --user enable --now windose-start.service 2>/dev/null || true
systemctl --user enable --now windose-say.timer 2>/dev/null || true
systemctl --user enable --now windose-tip.timer 2>/dev/null || true

echo "[WINDOSE] Готово! Перезапусти Hyprland (Super+Shift+R) для применения."
