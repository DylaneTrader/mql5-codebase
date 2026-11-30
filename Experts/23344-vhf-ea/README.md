# VHF EA

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2019-02-07T09:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23344
- **Fichiers** : `vhf.mq5`, `VHF_EA.mq5`

> A trading system based on custom indicator VHF.

## Description

The EA trades on custom indicator [VHF](/en/code/600):

Vertical Horizontal Filter (VHF) shows, if there is a trend or a flat.

VHF was first described by Adam White in 1991.

There are three ways of VHF interprtation:

1. VHF values can be used to measure the prices direction. THe higher is VHF, the more stable is a trend.
2. VHF movement direction allows to determine, if there is a trend or a flat. VHF growth means the presence of a trend; VHF falling indicates possible flat.
3. It can be also used as the opposite opinion indicator. If VHF values are high - the probability of a future flat is high; if they are low - a new trend is near.

For working with the indicator, the following strategy will be applied: The term of **Main Sliding window** is introduced, i.e., the number of bars, among which the highest and the lowest values of indicator VHF is searched for,   as well as the term of **Working Sliding window**, i.e., the number of bars, among which the trend state will be identified.

![VHF EA](https://c.mql5.com/18/290/VHF_EA__1.png "VHF EA")

Parameters:

* Main Sliding window size - size of the main window
* Working Sliding window size - size of the working window
* Money management: Lot OR Risk - the position volume calculation type: A fixed lot size of a dynamic one in risk %
* The value for "Money management" - either lot size or risk %
* VHF: averaging period - averaging period of the custom indicator
* Reverse - signal reverse
* Print log - print all errors
* magic number - unique EA identifier

Test for EURUSD, H1

![VHF EA](https://c.mql5.com/18/290/2018-11-22_14h32_38__1.png "VHF EA")
