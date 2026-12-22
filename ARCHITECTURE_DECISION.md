# T12: архітектура мобільного керування

Автор: 🟠 Claude. Дата: 2026-12-22. Основа: статичний аналіз `ai-agents` (24b143e) та коду FunkinCrew/Funkin. Без збірки й тесту на пристрої.

## Рішення

Залишаємо мобільну систему Psych Engine та `mobileArrowLayout`. `FunkinHitbox` цілком не переносимо.

| Варіант | Плюси | Мінуси |
|---|---|---|
| Psych mobile + mobileArrowLayout | Уже інтегровано: Hitbox, TouchPad, Custom, Lua | Потрібно узгодити рецептори й зони дотику |
| Порт FunkinHitbox | Схема Arrows, слідування за strumline, notch | Залежить від `funkin.*` (NoteStyle, ControlsHandler, FullScreenScaleMode, HSVShader); велика адаптація |

## Критична проблема до злиття

Режим Hitbox (типовий, mode 3) ділить екран на 4 рівні смуги. Рецептори `mobileArrowLayout` згруповані по центру.

При ширині гри 1280 (wideScreen вимкнено):

| Рецептор | Центр X (прибл.) | Зона дотику під ним |
|---|---|---|
| Left | 380 | Down (320-640) |
| Down | 553 | Down |
| Up | 727 | Up (640-960) |
| Right | 900 | Up |

Дотик по стрілках Left і Right натискає Down та Up.

Пропозиція: коли `mobileArrowLayout` увімкнено і `MobileData.mode == 3`, ставити `playerSpacing = FlxG.width / 4`. Центри стануть 160, 480, 800, 1120 і збіжаться зі смугами. Для TouchPad потрібна окрема перевірка (T10).

## Наступні кроки

1. Виправити вирівнювання (T2 / T10) і перевірити на телефоні.
2. Перевірити sustain-ноти (T11).
3. T3: enum лише для розкладки (`CLASSIC`, `MOBILE_OPTIMIZED`). `CUSTOM` уже є режимом керування в `MobileData.mode`, тому не змішувати. Старе `mobileArrowLayout = true` мігрує в `MOBILE_OPTIMIZED`.
4. T5-T7 відкласти. Якщо Arrows потрібна, реалізувати її в нинішньому `Hitbox`, взявши Funkin за приклад. Код Funkin під Apache 2.0: при копіюванні зберегти ліцензію та позначити зміни.
