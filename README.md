# TWRP для Samsung Galaxy Tab S6 Lite 2024 (SM-P625 / `gta4xls`)

Неофициальная сборка TWRP 12.1 на базе общего дерева Exynos 1280 (`s5e8825`)
и **стокового** ядра/dtb/dtbo из прошивки SM-P625.

## Что это

- Устройство: SM-P625 (LTE), SoC Exynos 1280, 1200x2000 @ 60 Гц, панель himax hx83102e.
- База: `minimal-manifest-twrp/platform_manifest_twrp_aosp` ветка `twrp-12.1`.
- Общий трей: `s5e8825/twrp_device_samsung_s5e8825-common` (`twrp-12.1`).
- Ядро, dtb, dtbo и модули — стоковые из дампа
  `Van-Firmware-Dumps/samsung/gta4xls` (Android 16, P625XXS9CZB6).

Ядро не собирается: используются пребилты из стока, поэтому панель, тач и USB
должны подниматься ровно так же, как в заводской прошивке.

## Сборка (GitHub Actions)

1. Запушить репозиторий на GitHub (`main`).
2. Actions → **Build TWRP (gta4xls / SM-P625)** → *Run workflow*.
3. Через ~40-60 минут в артефактах будет:
   - `twrp-gta4xls.img` — сырой образ,
   - `twrp-gta4xls.tar.md5` — для Odin (слот **AP**).

## Установка

Загрузчик должен быть разлочен (OEM unlock), Knox при этом срабатывает навсегда.

1. Выключить планшет.
2. Odin → слот **AP** → `twrp-gta4xls.tar.md5`.
3. **Options → Auto Reboot выключить.**
4. Start, дождаться `PASS`.
5. Зажать **Vol Up + Power** (кабель подключён), отпустить при появлении логотипа Samsung.
6. TWRP должен открыться в портретном режиме.

Первый запуск стоковой системы после этого может потребовать `Format Data`
(шифрование /data TWRP на Exynos не читает).

## Пересборка после правок

Правки дерева — в `device/samsung/gta4xls/`. Локально собирать не нужно:
пуш в `main` перезапускает workflow.

## Отладка

Если экран чёрный, но устройство определяется по USB (`adb devices` →
`recovery`), значит ядро поднялось, а панель/тач — нет. Тогда смотрим
`dmesg` через `adb shell` и подбираем модули/DTBO.
