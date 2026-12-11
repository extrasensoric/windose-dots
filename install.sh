#!/usr/bin/env bash
set -euo pipefail
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$HOME/.local/bin" "$HOME/.local/share" "$HOME/.config/hypr"
cp -r "$dir/.local/bin/"* "$HOME/.local/bin/"
chmod +x "$HOME/.local/bin/"*
for d in "$dir/.local/share/windose-"*; do
    [[ -d "$d" ]] && rm -rf "$HOME/.local/share/$(basename "$d")" && cp -r "$d" "$HOME/.local/share/"
done
mkdir -p "$HOME/.config/mako"
cp -r "$dir/.config/mako/"* "$HOME/.config/mako/" 2>/dev/null || true
cp -r "$dir/.config/hypr/"* "$HOME/.config/hypr/"
mkdir -p "$HOME/.config/xdg-desktop-portal" "$HOME/.local/share/fonts"
cp -r "$dir/.config/xdg-desktop-portal/"* "$HOME/.config/xdg-desktop-portal/" 2>/dev/null || true
cp -r "$dir/.local/share/fonts/"* "$HOME/.local/share/fonts/" 2>/dev/null || true
fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
hyprctl reload >/dev/null 2>&1 || true
echo "💖 over // DOSE 1.0 установлен!"
