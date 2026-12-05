# Perceptron With 5 indicators

- **Catégorie** : Experts
- **Auteur** : [Rafael Maia de Amorim](https://www.mql5.com/en/users/jmhendrix1983)
- **Publié** : 2010-09-24T17:50Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/193
- **Fichiers** : `perceptron.mq5`

> Using Perceptron, Automatic Learning

## Description

Using Perceptron Model: 5 NN working with 5 indicators, each NN user a diferent combination os indicators.

* NN1 = IND2, IND3, IND4, IND5;
* NN2 = IND1, IND3, IND4, IND5;
* NN3 = IND1, IND2, IND4, IND5;
* NN4 = IND1, IND2, IND3, IND5;
* NN5 = IND1, IND2, IND3, IND4.

1 NN working with the 5 NN´s. Each NN and each IND has a Height, where this indicate if the signal of this IND/NN is good or not.

EX:  
order buy  

* NN1 indicated buy;
* NN2 indicated buy;
* NN3 indicated Sell;
* NN4 indicated buy;
* NN5 indicated Sell.

So is the result of each NN, in the end, after many operations, the system will hitting the best combination of indicators and NN.  

In a back test there is a period of learning, which soon after begins to generate profit.

  

![Perceptron With 5 indicators](https://c.mql5.com/18/187/ReportTester-Neural_2_anos__3.jpg "Perceptron With 5 indicators")

  

not use for live trading!! just for learning,
