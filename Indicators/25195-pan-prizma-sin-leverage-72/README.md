# Pan PrizMA Sin leverage 72

- **Catégorie** : Indicators
- **Auteur** : [Aleksey Panfilov](https://www.mql5.com/en/users/filpan)
- **Publié** : 2019-04-06T06:32Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/25195
- **Fichiers** : `PanPrizMA_Sin_leverage_72.mq5`

> Builds a sliding line with a polynomial of 4 degrees. Extrapolates as a section of a given function with a sinusoid and its axial one. One value is taken from the constructed lines on each bar and a line of extrapolated values is plotted, which does not redraw.

## Description

The indicator builds a sliding line based on interpolation by a polynomial of 4 degrees. The constructed line is extrapolated as a section of a given function by a sinusoid and its axial near the constant  **line\_power = 2,** or near the inclined straight **line\_power = 3** (redrawn to visualize the plot).

From the built sinusoids and axial one value is removed on each bar and a line of extrapolated values is built, **which does not redraw** .

[MT4](/en/code/25150)

### External variables:

**line\_power** - the degree of the extrapolated line;

**leverage** - shoulder removal values for the resulting line. Set from the backward slid first line;

**multiplier** - multiplier. If it is equal to zero, then the value is removed from the axial, if it is equal to one, then from the sinusoid, if it is equal to minus one, then from the point of the mirror sinusoid through the axial one. May take any values.

**line4\_SHIFT** - offset of the resulting line of extrapolated values;

**interval** - multiples multiple averaging.

Refinement of the indicator from the topic: [Difference calculus, examples.](/ru/forum/224374/page17#comment_9853325)

[Possible development of indicator potential](/en/code/29819)

![](https://c.mql5.com/18/292/Panf__5.gif)

[![](https://c.mql5.com/18/292/hj3zouyzsz_2__1.png)](https://c.mql5.com/18/292/d0rvtbtnp1_2__1.png "https://c.mql5.com/18/82/d0rvtbtnp1_2.png")

[![](https://c.mql5.com/18/292/qy6y9b68pm_3__1.png)](https://c.mql5.com/18/292/mugrtis3pm_3__1.png "https://c.mql5.com/18/82/mugrtis3pm_3.png")
