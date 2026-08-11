# Подробная установка

## 1. Подготовка

1. Убедитесь, что ваш VPN-узел подключается в v2rayN и поддерживает UDP.
2. Запустите v2rayN от администратора.
3. Включите `TUN Mode`.
4. Закройте BSG Launcher и Escape from Tarkov на время переключения профиля.
5. Скопируйте папку `guiConfigs` в безопасное место.

Portable v2rayN обычно хранит настройки рядом с `v2rayN.exe`:

```text
v2rayN\
  guiConfigs\
    guiNConfig.json
    guiNDB.db
  binConfigs\
    config.json
```

Не отправляйте эту папку другим людям: база и сгенерированный конфиг могут содержать параметры VPN-узлов.

## 2. Импорт

### Вариант A: шаблон

В поле `Routing rules source (optional)` вставьте URL:

```text
https://raw.githubusercontent.com/EazzzyMax/tarkov-v2rayn-split-routing/main/routes/template.json
```

После сохранения откройте `Routing Setting`, нажмите `Import Rules`, выберите профиль `TTS1-Tarkov Split Standard`, нажмите `Enter`, закройте окно и выполните `Reload` клавишей `F5`.

### Вариант B: файл

Скачайте `routes/tarkov-split-standard.json`, затем:

1. `Settings -> Routing Setting -> Add`.
2. `Remarks`: `Tarkov Split`.
3. `Domain strategy`: `IPOnDemand`.
4. `Import Rules From File`.
5. На вопрос `Do you want to append rules?` выберите `No`, чтобы заменить текущий список.
6. Сохраните.
7. Выделите профиль и нажмите `Enter`.
8. Закройте окно и нажмите `F5`.

## 3. Что должно быть в активном профиле

Порядок принципиален:

1. Процессы Tarkov/BSG/BattlEye — `direct`.
2. Домены Tarkov/BSG — `direct`.
3. Локальные сети, BitTorrent — `direct`; реклама — `block`.
4. Telegram/Discord/ChatGPT/Raidex — `proxy` по имени процесса.
5. Доменные страховочные правила — `proxy`.
6. `0-65535` — `direct`.

Не добавляйте перед Tarkov-правилом общие geo/IP/UDP-правила. Xray использует первое совпадение.

## 4. Проверка

### Статическая

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-RouteFiles.ps1
```

### Проверка реального split-routing

При активном профиле и включённом TUN:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-RuntimeSplit.ps1
```

Скрипт временно запускает системный `curl.exe` под именами `BsgLauncher.exe` и `Telegram.exe`, запрашивает только код страны и удаляет временные копии. Он не запускает игру и не записывает IP.

Ожидается:

```text
BsgLauncher route: RU
Telegram route: <страна VPN>
Split routing: PASS
```

Если вы находитесь не в России, direct-код будет соответствовать вашей стране.

## 5. Первый запуск Tarkov

1. Полностью закройте старый BSG Launcher.
2. Нажмите `F5` в v2rayN.
3. Запустите BSG Launcher заново.
4. Проверьте логин, список серверов и запуск рейда.
5. Одновременно проверьте Telegram, Discord и ChatGPT.

## 6. Откат

Самый безопасный откат — открыть `Routing Setting`, выбрать прежний профиль, нажать `Enter`, закрыть окно и нажать `F5`.

Восстанавливать `guiNDB.db` из резервной копии следует только при полностью закрытых v2rayN и Xray. Сначала сохраните текущую базу отдельно.
