# The MasterMind

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-26T09:10Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16995
- **Fichiers** : `The_MasterMind.mq5`

> The Expert Advisor uses the iStochastic (Stochastic) Oscillator, iWPR (Larry Williams' Percent Range) indicators.

## Description

**Author of the idea** — [L.Bigger](/en/users/creativesilence "L.Bigger (CreativeSilence)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The iStochastic (Stochastic) Oscillator, iWPR (Larry Williams' Percent Range) indicators are used.

Recommended period is M5. Test on EURUSD M5, from 2016.06.01 to 2016.11.18, initial deposit - 10000:

![The MasterMind tester](https://c.mql5.com/18/279/The_MasterMind_tester__1.png "The MasterMind tester")

It is recommended to disable output of comments on the chart during visual testing. The version for visual testing is shows:

//+------------------------------------------------------------------+  
//| PRINT COMMENT FUNCTION                                           |  
//+------------------------------------------------------------------+  
void subPrintDetails()  
  {  
   return;  
   string sComment   = "";  
   string sp         = "----------------------------------------\n";  
   string NL         = "\n";
