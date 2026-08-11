# Руководство для ИИ-агента

## Цель

Настроить на Windows split-routing в v2rayN так, чтобы Tarkov/BSG/BattlEye шли напрямую, Telegram/Discord/ChatGPT — через VPN, а всё остальное завершалось правилом `direct`.

## Жёсткие ограничения безопасности

1. Сначала только чтение и диагностика.
2. Не публиковать и не цитировать полностью:
   - `guiConfigs/guiNDB.db`;
   - `guiConfigs/guiNConfig.json`;
   - `binConfigs/config.json`;
   - VPN share links, UUID, Reality public/private keys, SNI, server address, credentials.
3. Перед записью создать согласованную резервную копию SQLite и копии JSON-конфигов.
4. Не изменять игру, BattlEye, память процессов, firewall игры или port forwarding.
5. Не добавлять глобальное `UDP 50000-65535 -> proxy`.
6. Не активировать второй VPN/WARP без явного намерения пользователя.

## Обнаружение v2rayN

Проверьте:

- запущенные `v2rayN.exe` и `xray.exe`/`sing-box.exe`;
- путь `v2rayN.exe` через процесс, ярлык Startup, uninstall registry и типичные portable-папки;
- версию клиента и core;
- включены ли TUN, AutoRoute, StrictRoute и IPv6;
- активный профиль и порядок правил;
- наличие `geoip:ru-blocked`/`geosite:ru-blocked` до выбора расширенного файла.

Portable-схема v2rayN 7.x обычно выглядит так:

```text
<v2rayN-root>\guiConfigs\guiNConfig.json
<v2rayN-root>\guiConfigs\guiNDB.db
<v2rayN-root>\binConfigs\config.json
```

В актуальных 7.x профили маршрутизации находятся в SQLite-таблице `RoutingItem`, а `RuleSet` хранится JSON-строкой. Схему всегда проверять через `PRAGMA table_info(RoutingItem)`; не предполагать, что версия пользователя полностью совпадает с проверенной.

## Предпочтительная установка

Используйте UI-импорт файла `routes/tarkov-split-standard.json` по инструкции `docs/INSTALL.md`. Это безопаснее прямого редактирования БД и не требует знания версии схемы.

Расширенный файл разрешён только после доказательства наличия категорий:

```text
geoip:telegram
geoip:ru-blocked
geosite:telegram
geosite:discord
geosite:openai
geosite:ru-blocked
```

## Прямая установка в SQLite

Допустима только по явному запросу пользователя и после резервной копии.

1. Остановить v2rayN/Xray штатно или попросить пользователя закрыть приложение.
2. Сделать SQLite online backup API либо копию при закрытом приложении.
3. Выполнить `PRAGMA integrity_check` для backup и live DB.
4. Прочитать схему `RoutingItem`.
5. Создать новый уникальный профиль, не перезаписывать существующий.
6. Записать JSON-массив правил в `RuleSet`, `RuleNum` равным числу правил, `DomainStrategy=IPOnDemand`, `Enabled=1`, `Locked=0`.
7. Если пользователь просил активацию: в одной транзакции сбросить старые `IsActive`, активировать только новый профиль.
8. Перезапустить клиент или выполнить штатный `Reload`/`F5`.
9. Повторить integrity check и проверить сгенерированный routing-блок без вывода outbounds.

Нельзя переносить базу одного человека другому: в ней находятся не только маршруты.

## Инварианты правил

- Первое пользовательское правило: direct по процессам BSG/Tarkov/BattlEye.
- Затем direct по BSG/Tarkov доменам.
- Proxy по процессам Telegram/Discord/ChatGPT ниже Tarkov-direct.
- Не должно быть непривязанного к процессу high-UDP proxy-правила.
- Последнее пользовательское правило: `port: 0-65535`, `outboundTag: direct`.
- Standard не должен содержать `ru-blocked`.
- RunetFreedom должен содержать `ru-blocked` и использоваться только с совместимыми assets.

## Валидация

1. Запустить `scripts/Test-RouteFiles.ps1`.
2. Убедиться, что core остаётся запущенным, а TUN-интерфейс — Up.
3. Проверить process split через `scripts/Test-RuntimeSplit.ps1`; не записывать точные IP.
4. Проверить, что Telegram/Discord/ChatGPT создают соединения через TUN, а Xray поддерживает VPN-сессию.
5. Для реального Tarkov попросить пользователя закрыть старый Launcher, нажать F5, заново открыть Launcher и проверить меню/рейд.

## Диагностическое решение

```text
Core не стартует?
  -> проверить отсутствующую geo-категорию; перейти на Standard.

Tarkov видит иностранный регион?
  -> проверить активный профиль, порядок process-direct, перезапустить Launcher,
     исключить второй туннель, выполнить runtime split test.

Discord voice не работает?
  -> проверить Desktop client и UDP VPN-узла; не добавлять общий портовый диапазон.

Часть рейда нестабильна при подтверждённом direct?
  -> собрать имена процессов и UDP endpoints, затем отдельно тестировать DNS/MTU.
```

## Откат

Предпочтительный откат — выбрать старый профиль и выполнить Reload. Восстановление SQLite выполнять только при закрытом v2rayN/Xray, сохранив текущую БД отдельно и проверив backup через `PRAGMA integrity_check`.
