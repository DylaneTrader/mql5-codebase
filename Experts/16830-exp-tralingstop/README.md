# Exp_TralingStop

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T16:59Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16830
- **Fichiers** : `Exp_TralingStop.mq5`, `TradeAlgorithms.mqh`

> The Expert Advisor moves a stop loss to a predefined fixed distance from the current price.

## Description

The EA moves a stop loss (pushing it closer to the price) to a predefined fixed distance from the current price.

//+----------------------------------------------+  
 //| Expert Advisor input parameters              |  
 //+----------------------------------------------+  
 input uint   TralingStop=500;     //position stop loss in points  
 input uint    Deviation\_=10;      //max price deviation in points  
 //+----------------------------------------------+
