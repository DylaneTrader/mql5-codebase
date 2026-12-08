# EQ

- **Catégorie** : Indicators
- **Auteur** : [Ivan Butko](https://www.mql5.com/en/users/capitalplus)
- **Publié** : 2025-07-30T12:30Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/60962
- **Fichiers** : `EQ.mq5`

> Historical equity of one-time and one-time open virtual positions to analyse the efficiency of spread/equity trading

## Description

![](https://c.mql5.com/18/164/EURUSDM1.png)

Historical equity of one-time and one-time open virtual positions to visually analyse spread/equity trading performance   
  
**OBJECTIVE**:

* to identify volatility-flattening constructs for spread/equity trading
* visual analysis of spread trading efficiency
* identification of entry/exit points for equity trading

  
**WORKING PRINCIPLE**:

* volume and direction are set once for each active pair
* cumulative profit/loss from all positions is calculated
* the result is displayed as an equity line in the subwindow.

  
**HOW TO USE**:  

1. Set up volumes, directions and activation of pairs
2. Specify symbol suffix (if required)
3. Set the depth of the drawing history (in bars)
4. Set initial balance (optional)

**NOTES**:

* spread, commission and swaps are not taken into account in calculations
* the number of symbols is strictly limited
* the indicator is not optimised in terms of content and possibly in terms of performance, because I do not have OOP knowledge and skills.

These remarks on the content part are the result of a "pen test": first it is necessary to understand how the mechanism should work properly, and in the future, if there is potential, to develop the automation of the process.  
  
 At the moment it is an experimental sample of a poorly disclosed technique of profit extraction from spread/equity trading.  
 There are no definitions, no instructions, knowledge on the subject is fragmentary and contradictory in some places.  
 I decided to write to understand the subject.  
 Currently forum activity on the subject can be found here: https://www.mql5.com/ru/forum/475752  
  
  
**FURTHER STEPS**:  
.

1. Visual analysis of the effectiveness of flat strategies "from channel boundaries": adding optional Bollinger/Converts/Dynamic Levels and others.
2. [Creating a dashboard and displaying all available symbols on the chart with each symbol assigned to an activation/direction/locality to customise the indicator "on the go" with immediate sketching of new parameters](/en/code/61499)
3. Automating the identification of the best (or best) portfolio/basket designs for spread/equity trading, the main thing: finding or creating a suitable formula for this (I'm not good at maths, this is the hardest part)
4. Algorithmisation of trading (creation of the EA itself) with favourable results

**PS**:  
  
 Either here or in the https://www.mql5.com/ru/forum/475752 thread, you can share your opinions/knowledge/comments on the topic and on the indicator. Somebody's implementation of the indicator will be even better.
