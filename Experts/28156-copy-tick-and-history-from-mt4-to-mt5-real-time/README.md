# Copy Tick and History From MT4 to MT5 real time.

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2020-03-04T15:28Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/28156
- **Fichiers** : `socket-library-mt4-mt5.mqh`, `test.mq5`

> You can copy the ticks and history from the MetaTrader 4 to MetaTrader 5

## Description

Thank you @fxsaber for the Symbol library.

**Please Download the Project from Here: [MT4 To MT5 Ticks](https://github.com/JafferWilson/MT4-Ticks-To-MT5 "https://drive.google.com/file/d/1ygmPiVw7qmIFWMwMfKKgM2Rx5rNRnE1Q/view?usp=sharing")**

I am not able to publish the code here. Please download it from the Google drive link above.

Lets take a look at the instruction for deployment.

**In MT5:**

1. Copy the complete project in the Experts directory  of the MQL5 as it is.
2. Compile MT5.mq5 once to make sure it is working.

**In MT4:**

1. Copy the complete project in the Experts Directory of the MQL4 as it is.
2. Copy the *sym\_port.txt* in the MQL4 ---> Files Directory. (I could not load the file from the same folder. So I have to move it to teh files folder. I was not able to find a method for its inclusion, if someone has idea please share so I can neglect this step.)
3. Compile the MT4.mq4 file once to make sure it is working.

---

**Note:**

First apply the MT4.mq4 on the chart.

Then apply the MT5 on the chart of the same symbol. Otherwise it will not work.

---

**Have a look at the image:**

> [![](https://c.mql5.com/18/293/image__3.png)](https://c.mql5.com/18/293/image__2.png "https://c.mql5.com/18/89/image.png")

**Note:**

> This is free code and I am always open for suggestions to improve it. I will not permit anyone to make a product and sell the code. Please try remaining ethical.
