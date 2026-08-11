# Tarkov + Telegram + Discord + ChatGPT: split routing для v2rayN

[![Validate routes](https://github.com/EazzzyMax/tarkov-v2rayn-split-routing/actions/workflows/validate.yml/badge.svg)](https://github.com/EazzzyMax/tarkov-v2rayn-split-routing/actions/workflows/validate.yml)

Готовый профиль для Windows и v2rayN: VPN остаётся включённым, заблокированные приложения идут через него, а Escape from Tarkov и Battlestate Games выходят напрямую через обычного провайдера.

## Что решает профиль

| Трафик | Маршрут |
|---|---|
| BSG Launcher, Escape from Tarkov, BattlEye | `DIRECT` |
| Telegram Desktop | `PROXY` |
| Discord Desktop, включая UDP voice | `PROXY` |
| ChatGPT Desktop и основные домены OpenAI | `PROXY` |
| Raidex | `PROXY` |
| Остальной интернет | `DIRECT` |

Ключевой принцип: правила v2rayN/Xray обрабатываются сверху вниз. Поэтому процессы Tarkov стоят первыми, приложения для VPN — после них, а в конце находится `DIRECT` для всего остального.

Профиль намеренно **не содержит** общего правила `UDP 50000-65535 -> PROXY`. Такое правило часто подписывают как «Discord voice», но оно действует на все процессы и способно отправить часть игрового UDP Tarkov через VPN.

## Требования

- Windows 10/11.
- v2rayN с Xray Core. Профиль проверен на v2rayN 7.24.4 и Xray 26.6.1.
- Рабочий VPN-узел с поддержкой UDP.
- v2rayN запущен от администратора.
- Включён `TUN Mode`. Обычный системный proxy не перехватывает весь игровой и UDP-трафик.

## Какой файл выбрать

- [`tarkov-split-standard.json`](routes/tarkov-split-standard.json) — рекомендуется большинству. Не требует категорий `ru-blocked`.
- [`tarkov-split-runetfreedom.json`](routes/tarkov-split-runetfreedom.json) — для тех, у кого уже установлены geo-файлы RunetFreedom с `geoip:ru-blocked` и `geosite:ru-blocked`.

Если не уверены — выбирайте **Standard**. Расширенный файл с отсутствующими geo-категориями приведёт к ошибке запуска Xray.

## Установка через готовый шаблон

1. Закройте игру и сделайте копию папки `guiConfigs` внутри v2rayN.
2. Откройте `Settings -> Option Setting` и найдите поле `Routing rules source (optional)`.
3. Вставьте:

   ```text
   https://raw.githubusercontent.com/EazzzyMax/tarkov-v2rayn-split-routing/main/routes/template.json
   ```

4. Сохраните настройки.
5. Откройте `Settings -> Routing Setting` и нажмите `Import Rules`.
6. Выберите `TTS1-Tarkov Split Standard`. Вариант `RunetFreedom` выбирайте только при наличии соответствующих geo-файлов.
7. Нажмите `Enter`, чтобы сделать профиль активным, закройте окно и нажмите `F5` (`Reload`).
8. Убедитесь, что `TUN Mode` включён.

## Установка из скачанного JSON

1. Скачайте [`tarkov-split-standard.json`](https://raw.githubusercontent.com/EazzzyMax/tarkov-v2rayn-split-routing/main/routes/tarkov-split-standard.json).
2. В v2rayN откройте `Settings -> Routing Setting -> Add`.
3. Назовите профиль, например `Tarkov Split`, и задайте `Domain strategy = IPOnDemand`.
4. В окне правил выберите `Import Rules From File`.
5. На вопрос о добавлении правил выберите **No**, чтобы заменить пустой список, а не дописать правила к чужому профилю.
6. Сохраните профиль, выделите его в списке и нажмите `Enter` (`Set as active`).
7. Закройте окно и нажмите `F5` (`Reload`).

Подробная инструкция и проверка: [docs/INSTALL.md](docs/INSTALL.md). Если что-то не работает: [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md).

## Быстрая проверка

Запустите PowerShell в корне репозитория:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-RouteFiles.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-RuntimeSplit.ps1
```

Вторая проверка не публикует IP-адреса: она выводит только двухбуквенные коды стран. В типичной конфигурации из России ожидается `BsgLauncher route: RU`, а Telegram — страна VPN-узла.

## Ограничения

- Профиль не предоставляет VPN-сервер и не содержит ключей подключения.
- Для Discord voice нужен VPN-узел с рабочим UDP.
- Discord в браузере сложнее маршрутизировать по процессу: перенаправлять весь браузер через VPN этот профиль не будет. Для голоса используйте Desktop-клиент.
- После смены профиля перезапустите BSG Launcher: старая авторизационная сессия могла запомнить прежний внешний IP.
- Не включайте одновременно WARP, второй VPN или игровой ускоритель, пока не проверили базовый профиль.
- Игра и античит не модифицируются. Профиль использует только штатную маршрутизацию TUN/Xray.

## Для ИИ-агентов

Начните с [AGENTS.md](AGENTS.md), затем прочитайте [AI_AGENT.md](AI_AGENT.md). Там описаны безопасное обнаружение portable/install-версий v2rayN, резервное копирование SQLite, порядок правил, валидация и откат.

## Почему это работает

Архитектура и разбор исходной проблемы: [docs/DESIGN.md](docs/DESIGN.md).

## Безопасность и приватность

В репозитории нет VPN-конфигов, серверов, UUID, Reality-ключей, пользовательских баз данных или публичных IP. Никогда не публикуйте целиком `guiNDB.db`, `guiNConfig.json` или сгенерированный `binConfigs/config.json`: они могут содержать сведения о VPN-узлах. Подробнее: [SECURITY.md](SECURITY.md).

## Источники

- [v2rayN](https://github.com/2dust/v2rayN) и [описание Routing Setting](https://github.com/2dust/v2rayN/wiki/Description-of-some-ui).
- [Xray routing](https://xtls.github.io/en/config/routing.html).
- [RunetFreedom routing lists](https://github.com/runetfreedom/russia-v2ray-custom-routing-list) и [geo assets](https://github.com/runetfreedom/russia-v2ray-rules-dat).
- [Discord Voice Connections](https://docs.discord.com/developers/topics/voice-connections) и [Discord Voice troubleshooting](https://support.discord.com/hc/en-us/articles/115001310031-Voice-Connection-Errors).
- [Telegram MTProto transports](https://core.telegram.org/mtproto/transports).
- [OpenAI network recommendations](https://help.openai.com/en/articles/9247338-network-recommendations-for-chatgpt-errors-on-web-and-apps).
- [BattlEye FAQ](https://www.battleye.com/support/faq/).

Сторонние проекты и данные в этот репозиторий не копируются. См. [THIRD_PARTY.md](THIRD_PARTY.md).
