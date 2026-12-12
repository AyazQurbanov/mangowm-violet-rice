# MangoWM — Nocturne Violet Rice (EndeavourOS No Desktop)

![Preview](./assets/preview.jpg)

Минималистичная тёмно-фиолетовая сборка для **MangoWM** (Wayland) под чистую установку **EndeavourOS (No Desktop)**: без рамок (`borderpx=0`), с острыми углами (`0px`), мягкими тенями, тонким 22px Waybar и масштабом под **24" 1920×1080 (`scale=1`)**.

## Быстрая установка на EndeavourOS (No Desktop)

Сразу после установки EndeavourOS с опцией **No Desktop** войдите в TTY и выполните:

```bash
git clone https://github.com/AyazQurbanov/mangowm-violet-rice.git
cd mangowm-violet-rice
./install.sh
```

Скрипт `install.sh` автоматически:
1. Обновит систему и поставит все нужные пакеты через `pacman` (Wayland-порталы, PipeWire, Waybar, Rofi, Kitty, Yazi + превью-утилиты, Fastfetch, Hyprpaper, Mako, Cliphist, Grim/Slurp/Satty, шрифты, `ly`).
2. Установит из AUR через `yay`: `mangowm-git`, `helium-browser-bin`, `ayugram-desktop-bin`.
3. Создаст Wayland-сессию `/usr/share/wayland-sessions/mango.desktop`, включит лёгкий TUI-менеджер входа `ly@tty2.service` и аудио-сервисы PipeWire.
4. Разложит конфиги (включая тёмную тему GTK 3/4) в `~/.config/`, сделает бэкап старых конфигов и проверит синтаксис через `mango -c ~/.config/mango/config.conf -p`.

### Полезные флаги `install.sh`
* `./install.sh --no-dm` — не ставить и не включать `ly` (если хотите запускать `mango` вручную из TTY).
* `./install.sh --skip-packages` — только обновить конфиги и скрипты без переустановки пакетов.

## Хоткеи

| Комбинация | Действие |
| :--- | :--- |
| `Super + Enter` | Floating Kitty (`100×25`) со случайным логотипом Fastfetch |
| `Super + Q` | Закрыть активное окно |
| `Super + Space` / `Super + D` | Rofi (запуск приложений) |
| `Super + E` | Floating Yazi (`75%` экрана — `1440×810` на 1080p, скрытые файлы включены) |
| `Super + B` | Helium Browser |
| `Super + A` | AyuGram Desktop |
| `Super + F` | Полноэкранный режим |
| `Super + Shift + T` | Переключить тайлинг / floating |
| `Super + V` | История буфера обмена (`cliphist` + Rofi) |
| `Super + Shift + W` | Выбор обоев с превью (`hyprpaper` + Rofi, папка `~/Pictures/Wallpapers`) |
| `Super + Shift + S` | Скриншот области → буфер + `~/Pictures/Screenshots/` |
| `Print` | Скриншот области → сразу в буфер обмена |
| `Super + Print` | Скриншот области → редактор `satty` |
| `Shift + Alt` | Переключение раскладки EN / RU |
| `Super + 1..9` / `Super + Shift + 1..9` | Переключение тегов / перенос окна на тег |
| `Super + ЛКМ / ПКМ` | Перемещение / изменение размера floating-окна |
| `Super + Shift + R` | Перезагрузка конфига MangoWM без выхода из сессии |

## После первого входа

* **Обои:** положите файлы `.png` / `.jpg` / `.webp` в `~/Pictures/Wallpapers/` и нажмите `Super + Shift + W`.
* **Свои логотипы Fastfetch (опционально):** положите `.txt` или `.png` в `~/.config/fastfetch/logos/` — иначе `kitty-fastfetch.sh` будет случайно выбирать из встроенных логотипов.
* **Высокая герцовка монитора (144/165 Гц):** выполните `wlr-randr`, узнайте имя выхода (например, `DP-1`) и раскомментируйте `monitorrule` в `~/.config/mango/config.conf`.
* **Waybar на `waybar-git`:** по умолчанию используется `dwl/tags`. При желании в `~/.config/waybar/config.jsonc` можно переключиться на `mango/tags` или `ext/workspaces`.
