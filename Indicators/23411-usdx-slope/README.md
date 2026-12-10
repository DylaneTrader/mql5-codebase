# USDX_Slope

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T08:47Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23411
- **Fichiers** : `USDX_Slope.mq5`

> Indicator USDX vs Slope Direction Line

## Description

Indicator USDX vs Slope Direction Line is an information and signal indicator. It compares the line directions of two indicators, [USDX](/en/code/20562) and [Slope Direction Line](/en/code/21674), and shows in a separate window the colored signal pointers, the color of which corresponds with the match/mismatch of the directions of Slope Direction Line and USDX.

It has five adjustable parameters:

* **SDL Period** - Slope Direction Line calculation period
* **SDL Method** - Slope Direction Line calculation method
* **SDL Applied price** - Slope Direction Line calculation price
* **USDX slope shift** - shift between the two data points to identify the direction of the USDX line
* **USDX reverce** - chart reverse of USDX (Yes/No)

* If the lines of USDX and Slope Direction Line are directed upwards:

+ the green signal pointer is set

* If the lines of USDX and Slope Direction Line are directed downwards:

+ the red signal pointer is set

* In any other case, the gray signal pointer is placed.

*[Slope Direction Line](/en/code/21674) and [USDX](/en/code/20562) are not required to be in the terminal, since they are calculated by the indicator independently.*

*Indicator USDX is calculated by Close prices*

![](https://c.mql5.com/18/290/USDX_Slope2__1.png)

Fig. 1. USDX vs Slope Direction Line, USDX reverce = Yes, chart scale = 2

![](https://c.mql5.com/18/290/USDX_Slope3__1.png)

Fig. 2. USDX vs Slope Direction Line, USDX reverce = Yes, chart scale = 3

![](https://c.mql5.com/18/290/USDX_Slope2_2__1.png)

Fig. 3. USDX vs Slope Direction Line + USDX + Slope Direction Line, USDX reverce = Yes, chart scale = 2

![](https://c.mql5.com/18/290/USDX_Slope3_2__1.png)

Fig.4. USDX vs Slope Direction Line + USDX + Slope Direction Line, USDX reverce = Yes, chart scale = 3
