# Thanos AI Level Strength

- **Catégorie** : Indicators
- **Auteur** : [Effiong Lolang](https://www.mql5.com/en/users/effilang)
- **Publié** : 2026-11-15T15:41Z
- **Mis à jour** : 2026-11-18T21:43Z
- **Source** : https://www.mql5.com/en/code/79577
- **Fichiers** : `Thanos_Level_Strength.mq5`

> Unbroken swing highs and lows, shaded by strength: how old each level is and how many times price was turned away from it.

## Description

Not every support or resistance line deserves the same attention. **Thanos AI Level Strength** draws the unbroken swing highs and lows of a timeframe you choose (1 hour by default) and shows how strong each one is: faint levels are weak, bright, glowing levels are strong. The score comes from two simple facts about each level, its age and the number of times it has held, both explained below.

![Thanos AI Level Strength 2.02 overview on XAUUSD H1](https://c.mql5.com/18/561/cb3_1_overview__6.png "Thanos AI Level Strength 2.02 overview on XAUUSD H1")

Figure 1. Thanos AI Level Strength 2.02 on XAUUSD H1: glowing levels (brighter = stronger), a price tag with a strength meter on every level, and the panel with the nearest levels.

![Three colour themes: Aurum, Ember and Ice](https://c.mql5.com/18/561/cb3_2_themes__6.png "Three colour themes: Aurum, Ember and Ice")

Figure 2. Three colour themes, shown on one panel: Aurum, Ember and Ice.

![Line styles, the line button and the folded strip](https://c.mql5.com/18/561/cb3_3_styles__6.png "Line styles, the line button and the folded strip")

Figure 3. Four line styles, the line button that switches them, and the panel folded into a strip.

![Click a price tag, move the panel](https://c.mql5.com/18/561/cb3_4_new201__2.png "Click a price tag, move the panel")

Figure 4. Click a price tag to show that level in the panel (its border turns blue), drag the panel by its grip to put it anywhere on the chart, and click the corner button to dock it back.

![New in 2.02: every setting on the panel, and three icon styles](https://c.mql5.com/18/561/cb3_5_settings.png "New in 2.02: every setting on the panel, and three icon styles")

Figure 5. New in 2.02: the gear opens a settings page with every input, and the panel minimises to a small icon in one of three styles: Mark, Tile or Pill.

### Strength score

* **Age.** A level older than a day earns a point. A level older than a week earns a second point.
* **Holds.** Each time price came back to the level and was clearly turned away counts as a hold. One hold earns a point, two or more earn a second.
* **Score.** Every unbroken level starts at 1, so the total runs from 1 (pale) to 5 (deep).

Each level ends in a price tag at the right edge: a five-bar strength meter, the price, then the age and holds (for example **6d · 2** means six days old, two holds). The panel lists the nearest levels above and below price and highlights the strongest one nearby; click a level’s price tag to show that level there instead (its border turns blue; click it again to go back). Drag the panel by its grip (the six dots) to put it anywhere on the chart; the corner button docks it back. The minimise button folds it into a slim strip, then into a small icon (Mark, Tile or Pill); the maximise button, or a double-click, brings it back. The gear opens a settings page with every input, and the timeframe chip next to the title switches the levels from M1 to W1. Click a number to type it. Your choices are saved for that chart. The three dots switch between the Aurum, Ember and Ice themes, and the line button next to them switches between Glow, Solid, Dashed and Dotted lines. A level is removed as soon as price closes clearly through it, so everything on the chart is still intact.

### How it works

* **Swing:** a bar whose high (or low) is the extreme of the bars on both sides (Swing bars each side, default 5).
* **Test:** a later bar comes within 0.1 ATR of the level from the inside.
* **Hold:** after a test, price closes 0.7 ATR away from the level within 12 bars, before it closes 0.3 ATR through it.
* **Broken:** a close 0.3 ATR through during a test, or 0.5 ATR through at any other time. Broken levels disappear.
* **ATR** is the 14-bar average true range of the level timeframe. Levels closer together than about a third of an ATR are merged, and the stronger one is kept.
* **Closed bars only:** a level never changes because of the bar that is still forming, so the indicator does not repaint.

### Why age and holds?

We studied more than 17,000 one-hour swing levels on gold, from 2004 to 2026, and how price reacted each time it returned to them. Levels that had already held were turned away more often on the next test than levels being tested for the first time, and levels older than a week did better than swings less than a day old. The same ordering appeared in each of the four periods we checked (2004-09, 2010-14, 2015-19 and 2020-26), so the common belief that "each test weakens a level" did not show up in that data.

The indicator puts that finding on your chart. It describes past price behaviour; it is not a trading signal and does not predict the next move. Use it to judge which nearby levels have earned some respect, alongside your own method. It works on any symbol, including forex, metals, indices and crypto, places no trades and needs no DLLs or web access. Free indicator from the developer of Thanos AI.

### Inputs

The inputs set the starting values. Everything can be changed later on the panel, and "Reset to inputs" brings them back.

* Level timeframe: where swings are found (default H1). M1 to W1, also switched with the chip on the panel. Works on any chart timeframe; try H4 or D1 for swing trading.
* **Swing bars each side**: bars that must sit on each side of a swing (default 5).
* **History bars**: how far back to look on the level timeframe (default 2000).
* **Levels per side**: how many of the nearest levels to draw above and below price (default 5).
* **Min strength (1-5)**: hide levels below this score.
* Theme: Ice (default), Aurum or Ember.
* **Line style**: Glow, Solid, Dashed or Dotted. The plain styles draw no glow behind the candles. The line button on the panel switches it too.
* Show panel / Panel corner: start as the panel or as the icon; bottom left or top left (where it sits when docked).
* **Show labels**: the price tags at the right edge.
* **Make room for labels**: widens the chart shift so the tags never cover the newest candles. Your own setting comes back when you remove the indicator.

Versions 2.00 to 2.02 change only the look and the controls: glow or plain lines, price tags with a strength meter, tags you click to show a level in the panel, a panel that moves anywhere and minimises to a strip or an icon, three colour themes, and a settings page on the panel with every input. Version 2.01 also removes every hover effect. The levels, the scoring and the rules are exactly the same as in 1.00.

*Trading involves substantial risk of loss and is not suitable for every investor. This indicator is an analysis aid only; past price behaviour does not guarantee future results.*
