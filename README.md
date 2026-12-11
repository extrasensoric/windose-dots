# ♡ WINDOSE // KAngel Hyprland Rice

Кастомная сборка окружения в эстетике **NEEDY STREAMER OVERLOAD** (*WINDOSE / KAngel / Ame*) для Arch Linux + Hyprland, собранная на **QuickShell**.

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

## 📦 Зависимости (Arch Linux)

```bash
sudo pacman -S --needed quickshell hyprlock hypridle kitty zsh zsh-autosuggestions zsh-syntax-highlighting fastfetch playerctl socat python-pillow ttf-jetbrains-mono-nerd wofi grim slurp tesseract tesseract-data-rus wl-clipboard cliphist pipewire
```

## 🚀 Установка

```bash
git clone https://github.com/extrasensoric/winodse-dots
cd windose-dots
chmod +x install.sh
./install.sh
```
