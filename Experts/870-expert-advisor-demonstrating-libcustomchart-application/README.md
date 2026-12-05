# Expert Advisor Demonstrating LibCustomChart Application

- **Catégorie** : Experts
- **Auteur** : [Konstantin Gruzdev](https://www.mql5.com/en/users/lizar)
- **Publié** : 2012-04-23T12:20Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/870
- **Fichiers** : `example1_libcustomchart.mq5`, `libcustomchart.mqh`

> The Expert Advisor shows the use of the free LibCustomChart library for the automatic connection of the Expert Advisors and indicators to iCustomChart custom charts created on the basis of custom history files.

## Description

**Description****:**

The Expert Advisor shows the application of [LibCustomChart.ex5](/en/market/product/196) library. The presence of iCustomChart custom chart is checked when attaching the Expert Advisor to a chart window. In case a custom chart has been uploaded, the library functions use the data of that chart. Otherwise, the data of a standard chart is used. Therefore, the Expert Advisor can work both with custom and standard charts without the need for any changes.

**Instructions**:

1. Download [LibCustomChart.ex5](/en/market/product/196) library file and place it to the **terminal\_data\_folder\MQL5\Libraries**
2. Download the file containing the library functions description LibCustomChart.mqh and place it to the **terminal\_data\_folder\MQL5\Include**
3. Download the Example1\_LibCustomChart.mq5 Expert Advisor file and place it to the **terminal\_data\_folder\MQL5\Experts**
4. Download Example1\_LibCustomChart.mq5 to MetaEditor and compile (**F7**)
5. Example1\_LibCustomChart.ex5 Expert Advisor can be launched both on a standard and custom chart created with the use of [iCustomChart](/en/market/product/186).
6. The following steps must be executed to upload the Expert Advisor on a custom chart:

* download [demo](/en/market/product/203) or [full](/en/market/product/186) version of iCustomChart and attach it to any chart window;
* then attach Example1\_LibCustomChart to the same window. It will automatically detect the presence of iCustomChart and get calculation data from it.
