# Money Fixed Risk

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-03-02T09:44Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17199
- **Fichiers** : `Money_Fixed_Risk.mq5`

> An example for calculating the lot value in accordance with the risk per trade.

## Description

An example for calculating the lot value in accordance with the risk per trade.

**Update**: 28 Dec 2016 -> **version 1.001**

What's new:

added two methods for outputting (printing) the calculated lot. Method 1 — when setting StopLoss to zero.

//--- variant #1: StopLoss=0.0  
      sl=0.0;  
      check\_open\_long\_lot=m\_money.CheckOpenLong(m\_symbol.Ask(),sl);  
      Print("sl=0.0",  
            " CheckOpenLong: ",DoubleToString(check\_open\_long\_lot,2),  
            ", Balance: ",    DoubleToString(m\_account.Balance(),2),  
            ", Equity: ",     DoubleToString(m\_account.Equity(),2),  
            ", FreeMargin: ", DoubleToString(m\_account.FreeMargin(),2));

Method 2 — see the code listing below:

//--- variant #2: StopLoss!=0.0  
      sl=m\_symbol.Bid()-ExtStopLoss;  
      check\_open\_long\_lot=m\_money.CheckOpenLong(m\_symbol.Ask(),sl);  
      Print("sl=",DoubleToString(sl,m\_symbol.Digits()),  
            " CheckOpenLong: ",DoubleToString(check\_open\_long\_lot,2),  
            ", Balance: ",    DoubleToString(m\_account.Balance(),2),  
            ", Equity: ",     DoubleToString(m\_account.Equity(),2),  
            ", FreeMargin: ", DoubleToString(m\_account.FreeMargin(),2));

Also, now the result of a trading operation is checked:

if(m\_trade.Buy(chek\_volime\_lot,NULL,m\_symbol.Ask(),m\_symbol.Bid()-ExtStopLoss,m\_symbol.Bid()+ExtStopLoss))  
              {  
               if(m\_trade.ResultDeal()==0)  
                  count--;  
              }  
            else  
               count--;

First check: if the end of the [Buy](/en/docs/standardlibrary/tradeclasses/ctrade/ctradebuy) method operation returned "true", but the [ResultDeal()](/en/docs/standardlibrary/tradeclasses/ctrade/ctraderesultdeal) method returned "0" (this may happen in case of requotes) — the "count" counter should be decreased by one.

Second check: if the end of the [Buy](/en/docs/standardlibrary/tradeclasses/ctrade/ctradebuy) method returned false "false", the "count" counter should be decreased by one.

Why do we need to decrease "count" by one? In this case we do not have to wait 980 ticks again, but we can try to enter on the next tick.

**How it works:**

Set risk percent per trade (the ***% risk*** parameter) and Stop Loss (***StopLoss (in pips)*** parameter). This defines parameters of possible deposit loss.

![Money Fixed Risk Inputs](https://c.mql5.com/18/280/2016-12-15_14h12_45__1.png "Money Fixed Risk Inputs")

The following loop is implemented to simulate trading:

static long count=-21;  
   if(count%980==0) // we pass 980 tics  
     {  
      //--- getting lot size for open long position (CMoneyFixedRisk)

Initial value  count=-21 is set to "warm up" the strategy tester. Then the remainder after devision of count by 980 (this number was chosen randomly) is calculated. It means that every 980 ticks lot calculation cycle is started, in which lot is calculated taking into account the risks per trade.

**The lot calculation cycle depending on risk per trade (calculation for the Buy position):**

**Step one**

//--- getting lot size for open long position (CMoneyFixedRisk)  
      double sl=0.0;  
      double check\_open\_long\_lot=0.0;  
      //--- variant #1: StopLoss=0.0  
      sl=0.0;  
      check\_open\_long\_lot=m\_money.CheckOpenLong(m\_symbol.Ask(),sl);  
      Print("sl=0.0",  
            ", CheckOpenLong: ",DoubleToString(check\_open\_long\_lot,2),  
            ", Balance: ",    DoubleToString(m\_account.Balance(),2),  
            ", Equity: ",     DoubleToString(m\_account.Equity(),2),  
            ", FreeMargin: ", DoubleToString(m\_account.FreeMargin(),2));  
      //--- variant #2: StopLoss!=0.0  
      sl=m\_symbol.Bid()-ExtStopLoss;  
      check\_open\_long\_lot=m\_money.CheckOpenLong(m\_symbol.Ask(),sl);  
      Print("sl=",DoubleToString(sl,m\_symbol.Digits()),  
            ", CheckOpenLong: ",DoubleToString(check\_open\_long\_lot,2),  
            ", Balance: ",    DoubleToString(m\_account.Balance(),2),  
            ", Equity: ",     DoubleToString(m\_account.Equity(),2),  
            ", FreeMargin: ", DoubleToString(m\_account.FreeMargin(),2));  
      if(check\_open\_long\_lot==0.0)  
         return;

Then the calculated lot value for a Buy position taking into account StopLoss is received to the check\_open\_long\_lot variable using the [CheckOpenLong](/en/docs/standardlibrary/expertclasses/samplemmclasses/cmoneyfixedrisk/cmoneyfixedriskcheckopenlong) method of the [CMoneyFixedRisk](/en/docs/standardlibrary/expertclasses/samplemmclasses/cmoneyfixedrisk) class:

double check\_open\_long\_lot=m\_money.CheckOpenLong(m\_symbol.Ask(),m\_symbol.Bid()-ExtStopLoss);

The following parameters are printed to the Experts journal: StopLoss, calculated lot value in accordance with the risk per trade, trade account balance at the time of calculation, margin at the moment of calculation.

If the calculation returns "0.0", exit:

if(check\_open\_long\_lot==0.0)  
         return;

**Step two**

Then we receive the lot value of the Buy position for which we have sufficient funds; the value is received to the chek\_volime\_lot variable using the CheckVolume method of the [CTrade](/en/docs/standardlibrary/tradeclasses/ctrade) class. The following parameters are passed here: m\_symbol.Name() — symbol name, check\_open\_long\_lot — position volume we want to open (this parameter was calculated earlier):

//--- check volume before OrderSend to avoid "not enough money" error (CTrade)  
      double chek\_volime\_lot=m\_trade.CheckVolume(m\_symbol.Name(),check\_open\_long\_lot,m\_symbol.Ask(),ORDER\_TYPE\_BUY);

**Step three**

If the CheckVolume method returns a value other than "0.0", then we check the condition: do we have enough money to open a position with the lot calculated in accordance with the risk.

if(chek\_volime\_lot!=0.0)  
         if(chek\_volime\_lot>=check\_open\_long\_lot)  
            m\_trade.Buy(chek\_volime\_lot,NULL,m\_symbol.Ask(),m\_symbol.Bid()-ExtStopLoss,m\_symbol.Bid()+ExtStopLoss);  
      else  
         Print("CMoneyFixedRisk lot = ",DoubleToString(check\_open\_long\_lot,2),  
               ", CTrade lot = ",DoubleToString(chek\_volime\_lot,2));

If we have enough money, open the position, if not — the lot value calculated in accordance with the risk per trade (DoubleToString(check\_open\_long\_lot,2)) and the lot value for wich we have enough funds (DoubleToString(chek\_volime\_lot,2)) are printed to the Experts journal.

Example (when you test in the Strategy Tester, choose EURUSD, M1, testing period from 2016.11.28, deposit $3000):

![Money Fixed Risk.png](https://c.mql5.com/18/280/Money_Fixed_Risk__1.png "Money Fixed Risk.png")

A Buy position was opened (extract from the tester journal) — the calculated lot based on risk per trade is 2.23.

Money Fixed Risk (EURUSD,M1)    2016.11.28 00:03:24   sl=0.0 CheckOpenLong: 0.01, Balance: 3000.00, Equity: 3000.00, FreeMargin: 3000.00  
Money Fixed Risk (EURUSD,M1)    2016.11.28 00:03:24   sl=1.05942 CheckOpenLong: 2.23, Balance: 3000.00, Equity: 3000.00, FreeMargin: 3000.00  
Trade   2016.11.28 00:03:32   instant buy 2.23 EURUSD at 1.06076 sl: 1.05942 tp: 1.06142 (1.06042 / 1.06076 / 1.06042)  
Trades  2016.11.28 00:03:32   deal #2 buy 2.23 EURUSD at 1.06076 done (based on order #2)  
Trade   2016.11.28 00:03:32   deal performed [#2 buy 2.23 EURUSD at 1.06076]  
Trade   2016.11.28 00:03:32   order performed buy 2.23 at 1.06076 [#2 buy 2.23 EURUSD at 1.06076]  
Money Fixed Risk (EURUSD,M1)    2016.11.28 00:03:32   CTrade::OrderSend: instant buy 2.23 EURUSD at 1.06076 sl: 1.05942 tp: 1.06142 [done at 1.06076]  
Money Fixed Risk (EURUSD,M1)    2016.11.28 00:48:32   sl=0.0 CheckOpenLong: 0.01, Balance: 3000.00, Equity: 2828.29, FreeMargin: 462.80  
Money Fixed Risk (EURUSD,M1)    2016.11.28 00:48:32   sl=1.05899 CheckOpenLong: 2.60, Balance: 3000.00, Equity: 2828.29, FreeMargin: 462.80  
Money Fixed Risk (EURUSD,M1)    2016.11.28 00:48:32   CMoneyFixedRisk lot = 2.60, CTrade lot = 0.43  
Trade   2016.11.28 00:53:15   stop loss triggered #2 buy 2.23 EURUSD 1.06076 sl: 1.05942 tp: 1.06142 [#3 sell 2.23 EURUSD at 1.05942]  
Trades  2016.11.28 00:53:15   deal #3 sell 2.23 EURUSD at 1.05942 done (based on order #3)  
Trade   2016.11.28 00:53:15   deal performed [#3 sell 2.23 EURUSD at 1.05942]  
Trade   2016.11.28 00:53:15   order performed sell 2.23 at 1.05942 [#3 sell 2.23 EURUSD at 1.05942]

It turned out that funds are not enough to open the second position.

Pay attention to the fact, that when StopLoss is not specified (StopLoss=0.0), the calculated lot is equal to the minimum allowed lot value.

As a result, the first position was closed by stop loss with a loss of 298.82:

![Money Fixed Risk history](https://c.mql5.com/18/280/Money_Fixed_Risk_history__1.png "Money Fixed Risk history")

This corresponds to almost 10% risk of $3000 deposit.
