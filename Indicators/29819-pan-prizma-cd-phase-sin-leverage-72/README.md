# Pan PrizMA CD Phase Sin leverage 72

- **Catégorie** : Indicators
- **Auteur** : [Aleksey Panfilov](https://www.mql5.com/en/users/filpan)
- **Publié** : 2020-06-22T12:19Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/29819
- **Fichiers** : `PanPrizMA_CD_Phase_Sin_leverage_72.mq5`

> Calculates the phase and amplitude of the expected wave

## Description

This indicator is based on the **[PanPrizMA Sin leverage 72](/en/code/25195/232721#!tab=code)** indicator, the features of which make it possible to calculate the phase and amplitude. This can sometimes be helpful.

The phase is calculated in degrees, takes values from 0 to 360 and is displayed by the 5th, green line (removed from array 4).

The opposite phase is also calculated in degrees, takes values from -360 to 0 and is displayed by the 6th, red line (removed from array 5). In the calculations, it is more convenient to use the antiphase values in the sum with 360 (which conditionally raises it to the phase level).

The amplitude with a factor of 1 is calculated in points and displayed by the 9th orange line (removed from array 8)

* Averaging by a polynomial of the second or fourth degree increases the smoothness of lines, adds inertia and, accordingly, rhythm.
* Extrapolation by the function of a sinusoid near a constant allows you to adjust the delay or lead.
* The value of the phase - the state parameter of the wave *(close in meaning to the trigonometric phase or the angle of rotation of the radius vector in the trigonometric plane)* allows you to digitize each point of the line and, accordingly, use any necessary point in the expert as a trading signal. And this, in turn, accelerates the process of optimizing strategies.
* Digitization allows you to set asymmetric resolution / prohibition intervals during filtering. The interval of the prohibition of trade against the trend can be, for example, 90 degrees, starting from any phase, only a quarter of the entire wave period.

[Here is the version for MT4](/en/code/29820).

Refinement of the indicator from the topic: [Difference calculus, examples](/ru/forum/224374/page20) .

[![](https://c.mql5.com/18/293/3o34pepmwn_31__2.png)](https://c.mql5.com/18/293/29owbrud94_31__2.png "https://c.mql5.com/18/91/29owbrud94_31.png")

I want to draw attention to the fact that there are “crutches” in the indicator that allow you to display the initial lines of the [PanPrizMA Sin leverage 72](/ru/code/24872) indicator.

[![](https://c.mql5.com/18/293/b84gn3dz0m_3__1.png)](https://c.mql5.com/18/293/fypkhcajbn_3__1.png "https://c.mql5.com/3/314/fypkhcajbn_3.png")
