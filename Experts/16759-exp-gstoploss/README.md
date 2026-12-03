# Exp_GStopLoss

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2017-01-19T16:56Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16759
- **Fichiers** : `Exp_GStopLoss.mq5`

> This Expert Advisor closes all positions if the total loss exceeds a predefined limit.

## Description

This Expert Advisor closes all positions if the total loss exceeds a predefined limit. In fact, this is a global stop loss for all positions simultaneously.

//+----------------------------------------------+  
 //| Enumeration for loss calculation options     |  
 //+----------------------------------------------+  
 enum LossMode  
 {  
 ENUM\_PERCENT, //losses in percentage  
 ENUM\_CARRENCY //losses in deposit currency  
 };  
 //+----------------------------------------------+  
 //| Input parameters of the EA indicator         |  
 //+----------------------------------------------+  
 input LossMode LMode=ENUM\_PERCENT; //loss calculation method  
 input double StopLoss=20.0; //stop loss  
 //+----------------------------------------------+
