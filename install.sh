#!/usr/bin/env bash
set -euo pipefail
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$HOME/.local/bin" "$HOME/.local/share" "$HOME/.config/hypr"
cp -r "$dir/.local/bin/"* "$HOME/.local/bin/"
chmod +x "$HOME/.local/bin/"*
for d in "$dir/.local/share/windose-"*; do
    [[ -d "$d" ]] && rm -rf "$HOME/.local/share/$(basename "$d")" && cp -r "$d" "$HOME/.local/share/"
done
cp -r "$dir/.config/hypr/"* "$HOME/.config/hypr/"
hyprctl reload >/dev/null 2>&1 || true
echo "💖 over // DOSE 1.0 установлен!"
