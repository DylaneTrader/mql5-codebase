# Candlestick Volume Profile Indicator

- **Catégorie** : Indicators
- **Auteur** : [Johan Gerard W Martens](https://www.mql5.com/en/users/raisorbladejoe)
- **Publié** : 2026-12-09T14:34Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80695
- **Fichiers** : `CandleOverlay.mq5`

> For every closed candle it builds a volume profile from the M1 bars inside that candle and paints it ON the candle itself: the overlay has exactly the shape of the candle (body and wicks), coloured pixel row by pixel row according to the tick volume traded at that price.

## Description

CANDLESTICK VOLUME PROFILE INDICATOR - text for the MQL5 Code Base description

(paste into the description editor; make the paragraphs justified, use the editor's

bulleted list and table commands, and add at least one PNG screenshot of 750 x 394 px)

------------------------------------------------------------------------------------

The idea

A classic volume profile shows how much volume traded at each price over a whole

session. This indicator brings that idea down to a single candle: it shows where

inside each candle the trading took place. Every closed candle is drawn in its own

shape, but coloured pixel row by pixel row according to the tick volume traded at

that price.

How it works

For each closed candle the indicator reads the M1 bars inside it and spreads the tick

volume of every M1 bar evenly over the price rows it covers. From that profile it

finds the point of control (POC, the busiest price) and the value area (the rows

around the POC that hold 70% of the candle's volume).

How to read it

- Light colour = little volume at that price, dark colour = a lot of volume.

- Bullish candles use a blue gradient, bearish candles a red gradient.

- The yellow line is the candle's POC; the white lines are its value area high (VAH)

and value area low (VAL).

- Hover the mouse over a candle to see its time, direction, POC price, total tick

volume, VAH and VAL.

A dark area near the top of a bullish candle shows that buyers did most of their

business near the high; a dark area in a long wick shows heavy trading at a price

that was later rejected.

Important to know

- The indicator works on H1 and higher timeframes and only calculates closed candles.

- To draw the candles in their exact shape, the chart's own candles are hidden when

you zoom in to the minimum zoom level, and all visible candles are then drawn by

the indicator. Zoom out (or remove the indicator) and the chart's own candles and

colours come back.

- The profile needs M1 history. If it is not loaded yet, the indicator retries

automatically.

Input parameters

| Parameter                                   | Default   | Meaning                                                |

| Row size in points                          | 5         | Height of one price row of the profile                  |

| Number of closed candles to calculate       | 100       | How many closed candles get a profile                   |

| Value area (% of candle volume)             | 70        | Share of the candle's volume inside VAH-VAL              |

| Rows within this % of the POC count as a tie | 0.1      | Rows this close to the maximum are all marked as POC    |

| Minimum zoom level to draw                  | 4         | 0 = furthest out, 5 = closest in                        |

| Wick width in pixels                        | 2         | Width of the drawn wicks                                |

| POC/VAH/VAL in a wick: across body width    | true      | Makes level lines in a wick easier to see               |

| Show VAH and VAL lines on the candle        | true      | Switch the white VAH/VAL lines on or off                |

| Also show the vertical value area line      | false     | Extra thin line next to the body                        |

| Colours (bullish/bearish low and high, POC, VAH/VAL, value area line)  | see inputs  | Colours of the gradient and the levels  |

| Seconds between retries when M1 data is missing  | 3    | Retry interval while history loads                      |

| Retries before a candle without M1 data is skipped  | 40  | After this, such candles are drawn plain               |

The indicator in action

![Candle Stick Volume indicator](https://c.mql5.com/18/564/EURUSDH1__5.png "Candle Stick Volume indicator")

Screenshot tips (Code Base rules)

- Use a black-on-white chart (black and white candles, white background), PNG format,

750 x 394 pixels, centred, with a short caption in the Small style.

- Zoom in to level 4 or 5 on an H1 chart so the gradients are clearly visible.

- On a white background the white VAH/VAL lines only show inside the candles; you may

set the VAH/VAL colour to grey or black just for the screenshot.
