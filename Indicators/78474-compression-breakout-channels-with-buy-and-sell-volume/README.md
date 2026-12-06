# Compression Breakout Channels with Buy and Sell Volume

- **Catégorie** : Indicators
- **Auteur** : [Bruno Nunes Myrrha Ribeiro](https://www.mql5.com/en/users/bruno_myrrha)
- **Publié** : 2026-10-16T21:47Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78474
- **Fichiers** : `CompressionBreakoutChannels.mq5`

> Finds volatility compressions as they form, boxes each one as a channel with ATR edge bands and marks the bar that breaks out of it. Inside the live channels: buy and sell volume split from M1 bars, drawn as candles and text, plus a gauge of the current volume delta. Breakout arrows in buffers for EAs.

## Description

Quiet stretches are where this indicator looks: candles shrink, closes bunch together and the range stops expanding. It spots each compression while it forms, boxes it as a channel once it has lasted long enough, and marks the bar that leaves it. Inside every live channel it also shows how the volume of each bar was traded, buy against sell, so you see whether buying or selling dominated the squeeze before price picks a side.

Each channel is a gray box from the highest high to the lowest low of the compression, with a bearish band inside its top edge, a bullish band inside its bottom edge and a dashed midline. The box keeps growing to the right, bar after bar, until price breaks out.

![Default settings on XAUUSD H1: four channels, breakout arrows, buy and sell volume candles from the midline and the delta gauge on the right](https://c.mql5.com/18/559/cbc_xauusd_h1.png "Default settings on XAUUSD H1: four channels, breakout arrows, buy and sell volume candles from the midline and the delta gauge on the right")

### From compression to channel

Every close is placed inside the high-low range of the last 100 bars as a number from 0 to 1, and the indicator follows the standard deviation of that number over 14 bars. Over the detection length, also 14 bars by default, it checks which came last: the highest deviation or the lowest. When the low becomes the more recent of the two, a compression starts. When the high takes over again and the compression has lasted more than ten bars, the channel is drawn over the whole stretch.

The edge bands are half an average true range tall, measured when the channel forms, so their height follows the volatility of the symbol and timeframe. The box sits behind the candles as a 10% tint of the chart's foreground color and the bands as a 30% tint of their own color, which keeps them readable on light and dark themes. With nested channels off, a new compression whose price range overlaps a live channel is skipped; switched on, channels can stack.

### The breakout

By default a break needs the midpoint of the candle body beyond the channel edge, which means more than half of the body outside the box: a wick alone never breaks it. Switch that off and the close decides. A bullish break puts an up arrow at the bottom edge of the channel it left, and a bearish break puts a down arrow at the top edge.

A broken channel stops growing and stays on the chart with its midline and its last volume reading, so past compressions remain visible as context. Up to 166 broken channels are kept.

The arrows are indicator buffers, not chart objects: buffer 10 holds the price of the bullish arrow and buffer 11 the bearish one, with EMPTY\_VALUE on every other bar. An Expert Advisor can read them through iCustom and CopyBuffer.

### Volume inside the channel

The default readout splits the volume of each chart bar into buy and sell using the M1 bars inside it: a rising M1 bar counts as buying, a falling one as selling, and an unchanged one takes its side from its close against the previous M1 close. Volume is the tick volume of the bars. If the source timeframe is not lower than the chart's, the chart bar itself is used.

* **Volume candles:** drawn from the midline of the newest live channel, buy volume upward and sell volume downward. Height is the volume divided by the 20-bar average volume, times a quarter of the channel height and the candle height setting, so the candles keep their proportion in a narrow channel and in a wide one.
* **Volume text:** in thousands at the right end of each channel, placed in the band on the opposite side of price, for example 6.9K/-8.7K for buy and sell.

The other two readouts change both the candles and the text. **Total volume** mirrors one gray candle above and below the midline, darker as the bar's volume grows against its average, and writes a single number. **Buy minus sell** draws one candle, upward when buying wins and downward when selling wins, and writes the difference. Set the readout to off and the candles and text are removed, while channels, arrows and the gauge stay on the chart.

![Total volume readout on the same stretch: gray candles shaded by volume and one number per channel](https://c.mql5.com/18/559/cbc_total_volume.png "Total volume readout on the same stretch: gray candles shaded by volume and one number per channel")

### The delta gauge

To the right of the last bar, a column of 21 segments spans the height of the newest live channel, shading from the bearish color at the bottom to the bullish color at the top. A pointer marks where the current bar's buy minus sell volume sits between the lowest and the highest value seen since the latest compression started: at the top, the bar is the strongest buying bar of the stretch; at the bottom, the strongest selling one. It updates on every tick, and the gauge clears on a bar that breaks a channel.

### Alerts

Alerts can be off, on breakouts only, or on breakouts and new channels. Each one is a pop-up sent once, when the bar closes, with the symbol, the timeframe and the event.

### Inputs

* **Channels:** allow nested channels (false), break on the body midpoint (true), normalization length (100 bars) and squeeze detection length (14 bars).
* **Volume:** volume readout (off, total, buy and sell, buy minus sell; buy and sell by default), the timeframe the buy and sell split comes from (1 minute) and the volume candle height (0.5, from 0.1 to 2.0).
* **Colors:** bullish and bearish. They paint the bands, the arrows, the volume candles and the gauge.
* **Alerts:** off, breakouts, or breakouts and new channels.

![Inputs window: ten settings in four groups](https://c.mql5.com/18/559/cbc_inputs.png "Inputs window: ten settings in four groups")

Works on any symbol and timeframe. On load it processes the last 5,000 bars; closed bars are confirmed once, and the bar in progress is recalculated on every tick from a copy of that state, so history never shifts under a forming candle. Removing the indicator deletes everything it drew.

Educational content, not financial advice. Trading involves risk of loss.
