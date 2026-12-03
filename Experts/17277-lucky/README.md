# Lucky

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-03-02T09:56Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17277
- **Fichiers** : `Lucky.mq5`

> A tick Expert Advisor. It compares the price on the previous tick and the current price.

## Description

A tick Expert Advisor. Comparing the price on the previous tick and the current price.

Attention! Tests only in the "Every tick based on real ticks" mode.

**Author of the idea** is [Sergey Artukh](/en/users/serg_asv "Sergey Artukh (Serg_ASV)"), **author of the MQL5 code** is [barabashkakvn](/en/users/barabashkakvn).   

Algorithm: two [static](/en/docs/basis/variables/static) variables:

static double prev\_ask=0.0; // a static variable for storing the ask price on the previous tick  
   static double prev\_bid=0.0; // a static variable for storing the bid price on the previous tick

The static variable retains its value after leaving the function.

Input Parameters:

* **the difference between the price on the previous tick and the current one**
* **loss of points**
* **reverse of signals**

The most interesting parameter is the "reverse of signals". Depending on the value (true or false) open at a signal either Buy or Sell.
