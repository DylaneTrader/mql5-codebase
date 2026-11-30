# Trailing Stop by Fixed Parabolic SAR

- **Catégorie** : Experts
- **Auteur** : [Yoshihiro Nakata](https://www.mql5.com/en/users/yossy_nkt)
- **Publié** : 2022-07-08T17:10Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39931
- **Fichiers** : `EA_MACD_FixedPSAR.mq5`

> Modify to allow direct specification of the starting point of the Parabolic SAR.

## Description

Modify to allow direct specification of the starting point of the Parabolic SAR.

![Fixed Parabolic SAR](https://c.mql5.com/18/296/20220708_220106__1.gif "Fixed Parabolic SAR")

**Parameters**

![param](https://c.mql5.com/18/296/sono_param__1.png "param")

* Trailing Mode ･･･ None / Trailing Fixed / Trailing Fixed Parabolic SAR

calcuration part of Parabolic SAR

```
bool CSampleExpert::LongModifiedEx(void)
  {
   bool res=false;
//--- check for trailing stop
   if(m_trailing_max < m_last_bar.high)
     {
      double tp=m_position.TakeProfit();
      double sl=m_position.StopLoss();

      //--- calcurate ParabolicSAR
      m_trailing_max = m_last_bar.high;
      m_trailing_step = fmin(InpPSAR_Maximum, m_trailing_step + InpPSAR_Step);
      double sar_stop = sl + (m_trailing_max - sl)* m_trailing_step;
      sar_stop=NormalizeDouble(sar_stop,m_symbol.Digits());
      //---

      if((sl==0.0 || sl < sar_stop) && sar_stop < m_symbol.Bid())
        {
         //--- modify position
         if(m_trade.PositionModify(Symbol(),sar_stop,tp))
            printf("Long position by %s to be modified",Symbol());
         else
           {
            printf("Error modifying position by %s : '%s'",Symbol(),m_trade.ResultComment());
            printf("Modify parameters : SL=%f,TP=%f",sar_stop,tp);
           }
         //--- modified and must exit from expert
         res=true;
        }
     }
//--- result
   return(res);
  } 
```
