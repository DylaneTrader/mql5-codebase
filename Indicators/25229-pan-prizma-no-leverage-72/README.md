# Pan PrizMA No leverage 72

- **Catégorie** : Indicators
- **Auteur** : [Aleksey Panfilov](https://www.mql5.com/en/users/filpan)
- **Publié** : 2025-04-04T10:53Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/25229
- **Fichiers** : `PanPrizMA_Sin_leverage_72.mq5`

> Construct a moving line with a polynomial of 4 degrees. Extrapolates the sinusoidal and its axial. The constructed lines remove one value at each bar and a sliding line of extrapolated values is constructed which is not redrawn.

## Description

The indicator creates a sliding line based on interpolation by a 4 degree polynomial. The constructed line extrapolates with a sine wave and its**line\_poweraxial** or nearly constant**,** or  close to the slant line **power\_line****= 3** (  redrawn to visualise the graph).

From the constructed and axial sinusoids, one value in each bar is removed and a line of extrapolated values is constructed,**which is not redrawn**.

### External variables:

**line\_power** -  the degree of the extrapolated line;

**leverage**:  leverage the elimination values for the resulting line. It is set from the first sliding line shifted backwards;

**multiplier** -  multiplier. If equal to zero, then value is removed from axial, if equal to one, then from sinusoid, if equal to minus one, then from mirror sinusoid point through axial. It can take any value.

**line4\_SHIFT** -  line shift resulting from extrapolated values;

**interval** -  increase the average multiple.

Refinement of the indicator from the subject:[calculation of differences, examples.](/ru/forum/224374/page17#comment_9853325)

![](https://c.mql5.com/18/161/Panf__5.gif)[![](https://c.mql5.com/18/161/zg6yjmrlr2_2.png)](https://c.mql5.com/18/161/5jal5cf6tt_2.png "https://c.mql5.com/18/82/5jal5cf6tt_2.png")[![](https://c.mql5.com/18/161/ci7muz6ob1_3.png)](https://c.mql5.com/18/161/rklyfiaiha_3.png "https://c.mql5.com/18/82/rklyfiaiha_3.png")
