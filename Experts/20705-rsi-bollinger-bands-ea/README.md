# RSI Bollinger Bands EA

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-06-16T11:04Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20705
- **Fichiers** : `RSI_Bollinger_Bands_EA.mq5`

> The EA determines the overbought (OB) and oversold (OS) zones, for which it generates trading signals for selling or buying.

## Description

**Idea by**: [raposter](/ru/users/raposter "raposter (raposter)").

**MQL5 code by**: [Vladimir Karputov](/en/users/barabashkakvn "Vladimir Karputov (barabashkakvn)").

The program uses the overbought (OB) and oversold (OS) zones, for which it generates trading signals for selling or buying. OB and OS are determined on M15, H1, and H4. To demonstrate the program, the EURUSD M15 chart was chosen.

The program has to triggers to show the comparison of alternative methods to determine OB/OS.

1. The first trigger is the conventional method that uses fixed figures to determine the RSI overbought/oversold zones. The OB and OS zones begin with the typical RSI levels with the values of 70 and 30.
2. Trigger No. 2 places Bollinger Bands around the average RSI for a certain period of time. The OB and OS zones are determined as the levels of standard deviation from the average RSI. For example, the overbought signal will be a state where the RSI value is higher than RSI\_Upper, where RSI\_Upper = RSI\_Sigma\*StdDev + RSI\_Avg. In this expression, RSI\_Sigma is the dispersion level, and standard deviation (StdDev) is calculated from the RSI distribution on the last bars.

As you can see from the two Strategy Tester reports attached below, trigger No. 2 (by the Bollinger Bands method) shows good results for the testing period of over 11 years and is superior to trigger No. 1. Moreover, trigger No.2 works more evenly and shows much lower dispersion of the results than trigger No. 1 on M15 over 11 years.

![RSI Bollinger Bands EA Trig 1](https://c.mql5.com/18/284/RSI_Bollinger_Bands_EA_Trig_1__1.png "RSI Bollinger Bands EA Trig 1")

![RSI Bollinger Bands EA Trig 2](https://c.mql5.com/18/284/RSI_Bollinger_Bands_EA_Trig_2__1.png "RSI Bollinger Bands EA Trig 2")
