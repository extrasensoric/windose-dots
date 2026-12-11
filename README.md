# ♡ WINDOSE // KAngel Hyprland Rice

Кастомная сборка окружения в эстетике **NEEDY STREAMER OVERLOAD** (*WINDOSE / KAngel / Ame*) для **Arch Linux** и **Gentoo Linux** на базе **Hyprland + QuickShell**.

## ✨ Что внутри

* **Панель задач (`windose-bar`)**: ретро-интерфейс в духе Win95/98 с переключателем тем (`☀ KANGEL DAY` / `☾ AME NIGHT`), воркспейсами, треем, индикатором раскладки `EN/RU`, бегущим мини-плеером и реакциями на спам кликами.
* **Живые обои (`windose-wallpaper`)**: плавно плывущие пастельные облака, звёзды, ретро-сетка и падающие метеоры в ночном режиме без лишней нагрузки на систему.
* **Компаньон и уведомления (`JINE.EXE`)**: KAngel реагирует на время суток, бездействие (`hypridle`), запуск программ/игр, промедление при выделении скриншота и озвучивает реплики 8-бит блипами в стиле Undertale.
* **Всплывающий плеер (`PLAYER.EXE`)**: обложка трека, кликабельный прогресс-бар перемотки, управление через `playerctl` и эффект разлома окна с 8-бит звуком при закрытии.
* **Меню питания (`EXIT.EXE`)**: выбор действия с пиксельными трещинами на невыбранных карточках и персональными фразами.
* **Центр настроек (`SETTINGS.EXE`)**: быстрое переключение между дневной пастельной и ночной неоновой темами на лету (перекрашивает обои, бар, терминал `kitty`, меню `wofi` и все виджеты).
* **Скриншотер с OCR (`SHOT.EXE`)**, **OSD громкости (`VOL.EXE`)**, **экран блокировки (`hyprlock`)** и стилизованные конфиги **`kitty`**, **`zsh`**, **`fastfetch`**.

## ⌨️ Основные горячие клавиши

| Сочетание | Действие |
| :--- | :--- |
| **`Super + Enter`** | Открыть терминал (`kitty`) |
| **`Super + R`** | Меню запуска приложений (`wofi`) |
| **`Super + E`** | Файловый менеджер |
| **`Super + B`** | Браузер |
| **`Super + F`** | Полноэкранный режим поверх панели |
| **`Super + V`** | Переключить плавающий режим окна |
| **`Super + Shift + S`** | Скриншот области с распознаванием текста (`SHOT.EXE` + OCR) |
| **`Super + Shift + V`** | История буфера обмена (`cliphist`) |
| **`Super + L`** | Заблокировать экран (`hyprlock`) |
| **`Super + X`** | Открыть меню питания (`EXIT.EXE`) |
| **`Super + Shift + R`** | Перезагрузить конфигурацию Hyprland |

## 📦 Зависимости

### Arch Linux
```bash
sudo pacman -S --needed quickshell hyprland hyprlock hypridle kitty zsh zsh-autosuggestions zsh-syntax-highlighting fastfetch playerctl socat python-pillow ttf-jetbrains-mono-nerd wofi grim slurp tesseract tesseract-data-rus wl-clipboard cliphist pipewire
```

### Gentoo Linux
*(Для `quickshell` и свежих пакетов Hyprland рекомендуется подключить оверлей `guru`: `eselect repository enable guru && emaint sync -r guru`)*

```bash
sudo emerge --ask gui-wm/hyprland gui-apps/hyprlock gui-apps/hypridle gui-apps/quickshell x11-terms/kitty app-shells/zsh app-shells/zsh-autosuggestions app-shells/zsh-syntax-highlighting app-misc/fastfetch media-sound/playerctl net-misc/socat dev-python/pillow media-fonts/jetbrains-mono gui-apps/wofi gui-apps/grim gui-apps/slurp app-text/tesseract gui-apps/wl-clipboard app-misc/cliphist media-video/pipewire
```

## 🚀 Установка

Установщик сам определит дистрибутив (Arch или Gentoo), предложит поставить зависимости и сделает бэкап старых конфигов:

```bash
gh repo clone extrasensoric/windose-dots
cd windose-dots
./install.sh
```
