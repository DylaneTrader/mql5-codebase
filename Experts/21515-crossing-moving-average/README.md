# Crossing Moving Average

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-08-23T13:26Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21515
- **Fichiers** : `Crossing_Moving_Average.mq5`

> The EA is based on two iMAs (Moving Average, MA) and iMomentum (Momentum) filter crossing.

## Description

**The author of the idea**: [Scriptor](/en/users/scriptor)

**MQL5 code author**: [barabashkakvn](/en/users/barabashkakvn)

The EA only operates when a new bar appears. Position volume is always fixed and set in the **Lots** parameter. **Stop Loss**, **Take Profit** and **Trailing Stop** parameters can be disabled - to do this, set the appropriate value to "0.0". The last **Trailing Step** parameter - trailing step.

Two Moving Averages (**First** and **Second**) are used. The crossing is defined in a very simple way (this is not the most accurate method, but it is the easiest one) - by analyzing the indicators values on two adjacent bars:

```
//--- Buy Signal
   if(MA_First[1]>MA_Second[1]+ExtMA_MinimumDistance && MA_First[2]<MA_Second[2]-ExtMA_MinimumDistance)
...
//--- Sell signal
   if(MA_First[1]<MA_Second[1]-ExtMA_MinimumDistance && MA_First[2]>MA_Second[2]+ExtMA_MinimumDistance)
...
```

where:

* **MA\_First[1]** - **First** indicator value on bar #1;
* **MA\_First[2]** - **First** indicator value on bar #2;
* **MA\_Second[1]** - **Second** indicator value on bar #1;
* **MA\_Second[2]** - **Second** indicator value on bar #2;
* **ExtMA\_MinimumDistance** - calculated parameter of the minimum distance between the indicators (**Minimum distance between MA's**). This parameter can be completely disabled: to do this, set the parameter to "0.0" in the inputs.

Then each signal is checked by the filter using the **Momentum** indicator - the **Momentum filter** parameter override is checked.

Visually, this looks as follows:

![Crossing Moving Average Algorithm](https://c.mql5.com/18/286/Crossing_Moving_Average_Algorithm__1.png "Crossing Moving Average Algorithm")

Test on EURUSD M15:

![Crossing Moving Average](https://c.mql5.com/18/286/Crossing_Moving_Average__1.png "Crossing Moving Average")
