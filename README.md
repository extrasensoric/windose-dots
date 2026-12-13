<p align="center">🇷🇺 <b>Русский README</b> &nbsp;|&nbsp; <a href="README.en.md">🇺🇸 <b>English README</b></a></p>

<p align="center">
  <img src="docs/readme/preview.png" alt="over // DOSE Desktop Preview">
  <br><br>
  <img src="docs/readme/preview-fetch.png" alt="over // DOSE Fastfetch & KAngel">
</p>

<div align="center">

# ♡ W I N D O S E   O S // K-ANGEL DESKTOP ♡

*«она будет всегда с тобой~»*

**АРХИВ СИСТЕМЫ // СЕКТОР A: over // DOSE 2.0 K-Yo!(Beta) // OS.SYS**  
*Кастомное окружение для **Arch Linux** и **Gentoo Linux** на базе **Hyprland** и **QuickShell** в эстетике NEEDY STREAMER OVERLOAD.*

</div>

<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

> **▶ ЗАПИСЬ С ПОТОКА · 23:59**  
> *«Ты же не думал, что это просто набор конфигов? Теперь я живу прямо у тебя на панели. Можешь потаскать меня мышкой по экрану, но я всё равно вернусь в свой угол. И даже не пытайся спамить по кнопке over // DOSE 1.0 — я предупредила~»*

<div align="center">

### **INVENTORY**

| | | | |
| :---: | :---: | :---: | :---: |
| [**01**](#tape-01) | *записка* · установка и дискета | [**05**](#tape-05) | *всё можно поменять* · настройки |
| [**02**](#tape-02) | *три лица* · Day, Night и Dusk | [**06**](#tape-06) | *окна и лаунчер* · What to open? |
| [**03**](#tape-03) | *обои дышат* · живое небо и луна | [**07**](#tape-07) | *на чём это живёт* · Arch / Gentoo |
| [**04**](#tape-04) | *кто-то в углу* · летающая KAngel | [**▤**](#tape-08) | *приклеено под клавиатурой* · клавиши |

</div>

<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

<a id="tape-01"></a>
<p align="center"><img src="docs/readme/tape-01.png" alt="TAPE 01"></p>

**◉ СЕЙЧАС:**  
Вот листочек, три строчки — вбей их в терминал. Дальше установщик всё спросит сам: Arch или Gentoo, светлая пастель или ночной неон. Сделает бэкап старых папок (`~/.windose-backup-*`), скопирует конфиги и запустит **`FLOPPY_DRIVE_A:`** — розовую дискету, которая проведёт тебе экскурсию по кнопкам нижней панели.

```bash
git clone https://github.com/extrasensoric/windose-dots
cd windose-dots
chmod +x install.sh
./install.sh
```

* **Умная проверка:** если сборка уже стоит в системе, KAngel спросит: *«Я уже с тобой, ты хочешь меня переустановить?»*.
* **Интерактивный гид (`GUIDE.EXE`):** после чтения дискеты экран затемняется, а пиксельный круг подсвечивает каждую кнопку таскбара с подсказками и 8-битной кнопкой **`ДАЛЕЕ ▶`**.

<div align="right"><sub><a href="#inventory">↑ к списку кассет</a> · <a href="#tape-02">дальше: TAPE 02 ▶</a></sub></div>
<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

<a id="tape-02"></a>
<p align="center"><img src="docs/readme/tape-02.png" alt="TAPE 02"></p>

В правом углу нижней панели живёт кнопка **`⚙`**. Один клик в настройках — и меняется весь мир: обои, нижний бар, лаунчер, терминал **`kitty`**, меню **`wofi`**, скриншотер и всплывающие окна.

| <p align="center"><img src="docs/readme/themes-preview.png" alt="over // DOSE Themes & Personalization"></p>

Режим | Палитра и атмосфера |
| :--- | :--- |
| **☀ `KANGEL DAY`** | Пастельно-лавандовый Win95/98 стиль, объёмные 3D-рамки и пушистые облака |
| **☾ `AME NIGHT`** | Глубокий ночной фиолет, неоновые акценты, мерцающий полумесяц и звёзды |
| **🌅 `DUSK PIXEL`** | Закатный пиксельный горизонт у водопада в тёплых персиково-сиреневых тонах |

<div align="right"><sub><a href="#inventory">↑ к списку кассет</a> · <a href="#tape-03">дальше: TAPE 03 ▶</a></sub></div>
<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

<a id="tape-03"></a>
<p align="center"><img src="docs/readme/tape-03.png" alt="TAPE 03"></p>

Живые обои работают на слое `WlrLayer.Background` через аппаратный рендер QuickShell и почти не грузят систему:

* Днём по небу неспешно плывут облака и переливаются пиксельные блики.
* Ночью проявляется луна с мягким ореолом, мерцают звёзды и периодически падает метеор.
* При смене темы небо и облака плавно перетекают из дня в ночь без моргания.

<div align="right"><sub><a href="#inventory">↑ к списку кассет</a> · <a href="#tape-04">дальше: TAPE 04 ▶</a></sub></div>
<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

<a id="tape-04"></a>
<p align="center"><img src="docs/readme/tape-04.png" alt="TAPE 04"></p>
<p align="center"><img src="docs/readme/tape-04-preview.png" alt="over // DOSE KAngel & JINE.EXE"></p>


**◉ СЕЙЧАС:**  
А это я. Сижу прямо над правым краем нижней панели в окружении блёсток `✦` и сердечек `♡`. Можешь схватить меня мышкой и потаскать по экрану (*«уиии~ полетели!»*), но через секунду я всё равно скажу *«но я хочу обратно! (＞﹏＜)»* и улечу домой.

* **Клик по маскоту:** KAngel открывает диалоговое облачко и произносит случайную фразу с озвучкой в стиле Undertale.
* **Ревность и реакция на действия:** медлишь при выделении области скриншота (`Super + Shift + S`) — она поторопит; сделаешь быстро — похвалит.
* **Защита от спама:** если накликать по кнопке **`over // DOSE 1.0`** несколько раз подряд при уже открытом меню, кнопка покроется трещинами, а лаунчер захлопнется.

<div align="right"><sub><a href="#inventory">↑ к списку кассет</a> · <a href="#tape-05">дальше: TAPE 05 ▶</a></sub></div>
<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

<a id="tape-05"></a>
<p align="center"><img src="docs/readme/tape-05.png" alt="TAPE 05"></p>

Пятистраничный центр управления системой (**`over // DOSE 1.0 OS — Центр управления`**), где изменения применяются к живом Hyprland на лету и сразу сохраняются в конфиги через бэкенд `windose-ctl`:

* **Персонализация:** выбор одной из 3 тем, акцентного цвета окна и перезапуск живых обоев.
* **Окна и эффекты:** скругление углов (`0 / 6 / 12 px`), отступы тайлинга (`Узкие / Средние / Широкие`), прозрачность окон, `Blur` и стили анимаций столов (`Slide`, `Fade`, `Popin`).
* **Экран и ввод:** масштаб монитора (`1.0x / 1.25x`), чувствительность мыши, смена раскладки (`Alt + Shift` / `Caps Lock`) и отключение автоблокировки `hypridle` для игр.
* **Компаньон и звук:** 3 звуковых профиля (`Studio`, `Minimal`, `Retro`), полное отключение звуков UI и настройка интервала фраз KAngel.
* **Система и бэкап:** перезапуск вступительной дискеты с туром, релоад Hyprland и синхронизация файлов обратно в `~/windose-dots`.

<div align="right"><sub><a href="#inventory">↑ к списку кассет</a> · <a href="#tape-06">дальше: TAPE 06 ▶</a></sub></div>
<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

<a id="tape-06"></a>
<p align="center"><img src="docs/readme/tape-06.png" alt="TAPE 06"></p>
<p align="center"><img src="docs/readme/tape-06-preview.png" alt="over // DOSE Launcher & Start Menu"></p>


* **`LAUNCHER.EXE` (`Super + R`)**: двухколоночный пиксельный лаунчер `What to open?` с живым поиском, иконками программ и карточкой предпросмотра справа.
* **`PLAYER.EXE`**: выезжает над мини-плеером при клике на бегущую строку трека; при закрытии окно разламывается пополам с 8-бит звуком.
* **`EXIT.EXE` (`Super + X`)**: меню питания, где невыбранные карточки покрываются пиксельными трещинами.
* **Левый мини-док (`windose-dock`)**: вертикальная панель на левом краю экрана для мгновенного запуска терминала, файлов, OCR-скриншотера, буфера обмена и настроек.

<div align="right"><sub><a href="#inventory">↑ к списку кассет</a> · <a href="#tape-07">дальше: TAPE 07 ▶</a></sub></div>
<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

<a id="tape-07"></a>
<p align="center"><img src="docs/readme/tape-07.png" alt="TAPE 07"></p>

### Arch Linux
```bash
sudo pacman -S --needed quickshell hyprland hyprlock hypridle kitty zsh zsh-autosuggestions zsh-syntax-highlighting fastfetch playerctl socat python-pillow ttf-jetbrains-mono-nerd wofi grim slurp tesseract tesseract-data-rus wl-clipboard cliphist pipewire sound-theme-freedesktop less
```

### Gentoo Linux
*(Для `quickshell` и свежих пакетов Hyprland подключите оверлей `guru`: `eselect repository enable guru && emaint sync -r guru`)*

```bash
sudo emerge --ask --noreplace gui-wm/hyprland gui-apps/hyprlock gui-apps/hypridle gui-apps/quickshell x11-terms/kitty app-shells/zsh app-shells/zsh-autosuggestions app-shells/zsh-syntax-highlighting app-misc/fastfetch media-sound/playerctl net-misc/socat dev-python/pillow media-fonts/jetbrains-mono gui-apps/wofi gui-apps/grim gui-apps/slurp app-text/tesseract gui-apps/wl-clipboard app-misc/cliphist media-video/pipewire x11-themes/sound-theme-freedesktop sys-apps/less
```

<div align="right"><sub><a href="#inventory">↑ к списку кассет</a> · <a href="#tape-08">дальше: TAPE 08 ▶</a></sub></div>
<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

<a id="tape-09"></a>
<p align="center"><img src="docs/readme/tape-09.png" alt="TAPE 09"></p>
<p align="center"><img src="docs/readme/tape-09-preview.png" alt="over // DOSE KAngel Tamagotchi"></p>


**◉ СЕЙЧАС:**

Наш ангелочек — не просто красивая картинка в углу экрана, у неё тоже есть чувства и настроение~ Нажми **`Super + G`**, чтобы открыть перетаскиваемый пульт **`🎀 KANGEL // ТАМАГОЧИ`** и проверить, что она сейчас чувствует по шкалам **♡ Любовь**, **⚡ Стресс** и **🍰 Сахар**.

- **Уход и живые реакции:** можешь погладить её, запустить стрим, уложить отдыхать или угостить вкусняшкой — каждая реплика проговаривается по буквам в **`JINE.EXE`** с её фирменным голосом.
- **Предупреждение от ангела:** **обязательно покорми её вкусняшкой!**, иначе от голода и стресса она скушает твою видеокарту~ *(Пульт свободно перетаскивается мышкой за шапку и мгновенно прячется обратно по **`Super + G`** или крестику **`×`**.)*

<div align="right"><sub><a href="#inventory">↑ к списку кассет</a> · <a href="#tape-08">дальше: TAPE 08 ▶</a></sub></div>
<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

<a id="tape-10"></a>
<p align="center"><img src="docs/readme/tape-10.png" alt="TAPE 10"></p>

<p align="center">
  <img src="docs/readme/tape-10-preview-1.png" alt="over // DOSE Calendar & Mixer (Theme 1)">
  <br><br>
  <img src="docs/readme/tape-10-preview-2.png" alt="over // DOSE Calendar & Mixer (Theme 2)">
</p>

> **◉ НОВОЕ В `v2.0 K-Yo!(Beta)`:**
> Нижняя панель стала полноценным центром управления с живой перекраской под активную тему (**KAngel Day** / **Ame Night** / **Dusk Pixel**):

* **📅 Календарь праздников (клик по часам)**: вылетающий планировщик, где можно кликнуть на любой день, вписать название события и **подсветить дату ярким розовым цветом** со значком `♥`.
* **🔊 Микшер звука (`ЛКМ` / `ПКМ` по `VOL`)**: левый клик открывает микшер громкости динамиков и микрофона с быстрым переключением аудиоустройств и мягким откликом; правый клик мгновенно включает `MUTE`.
* **♫ Аудио-визуализатор `WAVE.EXE` (`Super + W`)**: 24-полосный неоновый эквалайзер над левым краем панели, реагирующий на воспроизведение треков.

<sub><a href="#inventory">↑ к списку кассет</a> · дальше: <a href="#tape-11">TAPE 11 ▶</a></sub>

<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

<a id="tape-11"></a>
<p align="center"><img src="docs/readme/tape-11.png" alt="TAPE 11"></p>

<p align="center"><img src="docs/readme/tape-11-preview.png" alt="over // DOSE 8-Bit Widgets, Keys & Memo"></p>

* **📊 Монолитные 8-битные виджеты рабочего стола**: блоки `clock.exe`, `PLAYER.EXE`, `VITALS.EXE` (CPU / RAM / RX 570) и `STORAGE.EXE` на слое рабочего стола с переключением в настройках.
* **🧰 Плавающие мини-программы WINDOSE**:
  * **Минималистичный «Пуск» (`Super + Space`)**: компактное меню запуска в левом нижнем углу с аватаркой, поиском и кнопками питания.
  * **Интерактивная шпаргалка (`KEYS // HELP.EXE` — `Super + H`)**: мгновенный поиск по всем горячим клавишам системы.
  * **Стикер-блокнот (`MEMO.EXE` — `Super + N`)** и **Аркадный кликер стримов (`CLICKER.EXE` — `Super + M`)**.
* **👑 Панель создателя (`DEV // ADMIN`)**: встроенная в `SETTINGS.EXE` админ-панель с синхронизацией в GitHub, автопубликацией релизов, рестартом модулей, аудитом безопасности и **радаром скачиваний и просмотров репозитория**.

<sub><a href="#inventory">↑ к списку кассет</a> · дальше: <a href="#tape-08">TAPE 08 ▶</a></sub>

<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

<a id="tape-08"></a>
<p align="center"><img src="docs/readme/tape-08.png" alt="TAPE 08"></p>

| Комбинация | Действие |
| :--- | :--- |
| **`Win (одиночное нажатие)`** | Минималистичный «Пуск» (`WINDOSE // START`) |

| **`Super + W`** | Аудио-визуализатор на рабочий стол (`WAVE.EXE`) |
| **`Super + H`** | Интерактивная шпаргалка по клавишам (`KEYS // HELP.EXE`) |
| **`Super + G`** | Открыть / скрыть тамагочи KAngel (`ANGEL // PET`) |
| **`Super + N`** | Пиксельный стикер-блокнот (`MEMO.EXE`) |
| **`Super + M`** | Аркадный кликер стримов (`CLICKER.EXE`) |
| **`Super + T`** | Открыть терминал (`kitty`) |
| **`Super + R`** | Пиксельный лаунчер приложений (`LAUNCHER.EXE`) |
| **`Super + E`** | Файловый менеджер |
| **`Super + B`** | Браузер |
| **`Super + Q`** | Закрыть активное окно |
| **`Super + F`** | Полноэкранный режим |
| **`Super + V`** | Переключить плавающий режим окна |
| **`Super + Shift + S`** | Скриншот области с распознаванием текста (`SHOT.EXE` + OCR) |
| **`Super + Shift + V`** | История буфера обмена (`cliphist`) |
| **`Super + L`** | Экран блокировки (`hyprlock` с погодой) |
| **`Super + X`** | Меню питания (`EXIT.EXE`) |
| **`Super + 1..5`** | Переключение рабочих столов |
| **`Super + Shift + R`** | Перезагрузить конфигурацию Hyprland |

<p align="center"><img src="docs/readme/divider.png" alt="divider"></p>

<div align="center">

*♡ спасибо за просмотр потока · over // DOSE v2.0 K-Yo!(Beta) // extrasensoric ♡*  
<sub><a href="#inventory">↑ вернуться наверх</a></sub>

</div>
