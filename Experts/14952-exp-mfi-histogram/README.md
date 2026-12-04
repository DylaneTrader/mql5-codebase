# Exp_MFI_Histogram

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2016-04-13T16:02Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/14952
- **Fichiers** : `exp_mfi_histogram.mq5`, `tradealgorithms.mqh`, `mfi_histogram.mq5`

> A trading system based on the signals of the MFI_Histogram indicator.

## Description

A trading system based on the signals of the [MFI\_Histogram](/en/code/14932) indicator. A trade signal is generated at the close of a bar if the color of the histogram has changed from a neutral gray to yellow or lime, i.e. when the MFI oscillator has entered the overbought or oversold zone.

The Expert Advisor uses the compiled indicator file MFI\_Histogram.ex5 for operation. Save it to <terminal\_data\_folder>\MQL5\Indicators.

Note that the TradeAlgorithms.mqh library file allows using Expert Advisors with the brokers who offer **nonzero spread** and the option of setting Stop Loss and Take Profit **during position opening**. You can download more variants of the library at the following link: [Trade Algorithms](/en/code/1578).

Default Expert Advisor's input parameters have been used during tests shown below. Stop Loss and Take Profit have not been used during the tests.

![Fig. 1. Examples of trades on the chart](https://c.mql5.com/18/275/zTesterGraph__1.png "Fig. 1. Examples of trades on the chart")

Fig. 1. Examples of trades on the chart

Testing results for 2015 on GBPJPY H6:

![Fig. 2. Chart of testing results](https://c.mql5.com/18/275/2TesterGraphReport__1.png "Fig. 2. Chart of testing results")

Fig. 2. Chart of testing results
