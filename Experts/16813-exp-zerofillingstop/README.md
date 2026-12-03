# Exp_ZeroFillingStop

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T16:58Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16813
- **Fichiers** : `Exp_ZeroFillingStop.mq5`, `TradeAlgorithms.mqh`

> The Expert Advisor moves a position to a breakeven when a predefined profit is reached.

## Description

The Expert Advisor moves a position to a breakeven when a predefined profit is reached.

//+----------------------------------------------+  
 //| Expert Advisor input parameters              |  
 //+----------------------------------------------+  
 input uint ZeroFillingStop=500; //position profit in points  
 input uint Deviation\_=10; //max price deviation in points  
 //+----------------------------------------------+
