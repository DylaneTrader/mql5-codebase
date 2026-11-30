# ONNX Trader

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2025-12-01T13:26Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/48482
- **Fichiers** : `EURUSD_ONNX_include_clusters.mqh`, `EURUSD_ONNX_include_propensity_matching_naive.mqh`, `EURUSD_ONNX_include_propensity_matching_original_IPW.mqh`, `EURUSD_ONNX_include_propensity_matching_original.mqh`, `EURUSD_ONNX_include_propensity_without_matching.mqh`, `EURUSD_ONNX_include0.mqh`, `EURUSD_ONNX_include10.mqh`, `ONNX_Trader_clusters.mq5`, `ONNX_trader.mq5`

> An example of a bot with an embedded machine learning model that is trained in python and saved in ONNX format.

## Description

An archive of the models from the [article](/en/articles/14360). You can train your own, because the models can be very different, depending on the training hyperparameters.

Machine learning models are trained in Python and converted to ONNX format. You don't need to change their parameters and code in the encludnik.

The settings are simple:

```
sinput double   MaximumRisk=0.001;      	//Progressive lot coefficient
sinput double   ManualLot=0;                    //Fixed lot
sinput ulong     OrderMagic = 666;              //Orders magic
input int max_orders = 1;                       //Orders number
input int stoploss = 2000;                      //Stop loss
input int takeprofit = 2000;                    //Take profit
input string comment = "The ONNX EA";
```

But you can add your own filters to try to make the models trade better.

At least you can optimise stoploss and take profit, on any timeframe

The model is connected via a header file, e.g.:

```
#include <EURUSD ONNX include propensity matching original IPW.mqh>
```

### **31 March 2024. Added examples from the article about "[clustering](/en/articles/14548)".**

"ONNX Trader Clusters" bot, ONNX models and include file. Clustering is done by k-means method.

Training is done from 2010 to 2020. Forward - from 2020 to 2024.

[![](https://c.mql5.com/18/172/b2l7f3_upc7us_2024-03-31_k_02_25_59.png)](https://c.mql5.com/18/172/fpdwr9_m6f4i7_2024-03-31_l_02_25_59.png "https://c.mql5.com/18/154/fpdwr9_m6f4i7_2024-03-31_l_02.25.59.png")

The**"Onnx Trader**" bot supports the second method of training from the article"Matching trades using clustering"

To do this, connect the iniclude file <EURUSD ONNX include10.mqh>, which will pull up the corresponding models "catmodel10.onnx" and "catmodel\_m10.onnx"

[![](https://c.mql5.com/18/172/y68h8f_m4zvhk_2024-03-31_s_03_16_09.png)](https://c.mql5.com/18/172/yxs248_uigmen_2024-03-31_j_03_16_09.png "https://c.mql5.com/18/154/yxs248_uigmen_2024-03-31_j_03.16.09.png")

Models are trained on EURUSD H1, but can be used on any timeframe!
