# Exp_GTakeProfit

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T16:56Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16760
- **Fichiers** : `Exp_GTakeProfit.mq5`

> This Expert Advisor closes all positions if the total profit exceeds a predefined limit.

## Description

This Expert Advisor closes all positions if the total profit exceeds a predefined limit. In fact, this is a global take profit for all positions simultaneously.

//+----------------------------------------------+  
 //| Enumeration for profit calculation options   |  
 //+----------------------------------------------+  
 enum TakeMode  
 {  
 ENUM\_PERCENT, //profit in percentage  
 ENUM\_CARRENCY //profit in the deposit currency  
 };  
 //+----------------------------------------------+  
 //| Input parameters of the EA indicator         |  
 //+----------------------------------------------+  
 input TakeMode LMode=ENUM\_PERCENT; //profit calculation method  
 input double TakeProfit=100.0; //take profit  
 //+----------------------------------------------+
