#!/usr/bin/env bash
exec python3 - "$0" "$@" <<'PY'
import os, sys, tty, termios, shutil, subprocess
from pathlib import Path

REPO = Path(sys.argv[1]).resolve().parent
HOME = Path.home()
PK, CY, PU, GR, BD, IT, NC = "\033[38;2;255;116;198m", "\033[38;2;114;236;255m", "\033[38;2;179;136;255m", "\033[38;2;145;125;175m", "\033[1m", "\033[3m", "\033[0m"

def get_key():
    with open("/dev/tty", "rb", buffering=0) as f:
        fd = f.fileno()
        old = termios.tcgetattr(fd)
        try:
            tty.setraw(fd)
            ch = f.read(1).decode("utf-8", "ignore")
            if ch == "\x1b":
                ch += f.read(2).decode("utf-8", "ignore")
            return ch
        finally:
            termios.tcsetattr(fd, termios.TCSADRAIN, old)

def draw_chibi():
    img = REPO / ".local/share/windose-jine/calm.png"
    if os.environ.get("KITTY_WINDOW_ID") and img.exists():
        cols, rows = shutil.get_terminal_size((100, 30))
        subprocess.run(["kitty", "+kitten", "icat", "--place", f"14x7@{max(1, cols-16)}x{max(1, rows-8)}", str(img)], stderr=subprocess.DEVNULL)

def draw_ui(say, title, body, opts, sel):
    sys.stdout.write("\033[2J\033[H")
    print(f"\n  {PK}{BD}♡  W I N D O S E   O S{NC}")
    print(f"     {PK}• LIVE{NC} {GR}dotfiles installer ♡{NC}\n")
    print(f"  {CY}{BD}kangel_chan:{NC} {PK}{IT}{say}{NC}\n")
    w = 64
    print(f"  {PU}┌{'─'*(w-2)}┐{NC}")
    print(f"  {PU}│{NC} {PK}♡ {BD}{title:<{w-6}}{NC} {PU}│{NC}")
    for line in body:
        print(f"  {PU}│{NC} {GR}{line:<{w-4}}{NC} {PU}│{NC}")
    print(f"  {PU}└{'─'*(w-2)}┘{NC}\n  ", end="")
    for i, opt in enumerate(opts):
        if i == sel:
            print(f"{PK}\033[7m {opt} ♡ {NC}  ", end="")
        else:
            print(f"{GR}[ {opt} ]{NC}  ", end="")
    print(f"\n\n  {GR}←→ выбор • enter подтвердить • q выход{NC}")
    sys.stdout.flush()
    draw_chibi()

def ask(say, title, body, opts):
    sel = 0
    while True:
        draw_ui(say, title, body, opts, sel)
        k = get_key()
        if k in ("\x1b[D", "a", "A"): sel = (sel - 1) % len(opts)
        elif k in ("\x1b[C", "d", "D"): sel = (sel + 1) % len(opts)
        elif k in ("\r", "\n"): return sel
        elif k in ("q", "Q", "\x03"): sys.exit(0)

if (HOME / ".local/share/windose-bar/shell.qml").exists():
    if ask("ой, ты уже со мной~ хочешь переустановить?", "Переустановка", ["Я уже живу в твоей системе.", "Обновить конфиги с бэкапом?"], ["Yes", "No"]) == 1:
        sys.exit(0)

os_idx = ask("выбирай свою систему, не стесняйся~", "Пакеты и зависимости", ["Arch (pacman) или Gentoo (emerge + guru)", "Можно пропустить и поставить только конфиги"], ["Arch", "Gentoo", "Skip"])
th_idx = ask("какой вайб включим первым?", "Стартовая тема", ["KAngel Day: пастель и облака", "Ame Night: неон, луна и звёзды"], ["KAngel Day", "Ame Night"])

draw_ui("ценю и целую твой выбор~ ставлю файлы!", "Установка WINDOSE OS", ["Создаю бэкап и разворачиваю виджеты...", "Подожди пару секунд~"], ["Working..."], 0)
bak = HOME / f".windose-backup-{os.getpid()}"
bak.mkdir(exist_ok=True)
for d in ("hypr", "kitty", "zsh", "wofi", "fastfetch"):
    if (HOME / ".config" / d).exists(): shutil.copytree(HOME / ".config" / d, bak / d, dirs_exist_ok=True)

for sub in (".config", ".local/share", ".local/bin"):
    shutil.copytree(REPO / sub, HOME / sub, dirs_exist_ok=True)
for f in (HOME / ".local/bin").iterdir():
    f.chmod(0o755)

theme = "light" if th_idx == 0 else "dark"
subprocess.run([str(HOME / ".local/bin/windose-theme"), theme], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
subprocess.Popen(["setsid", "-f", "qs", "-p", str(HOME / ".local/share/windose-start/boot.qml")], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
PY
