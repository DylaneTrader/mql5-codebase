# The MasterMind 3

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-26T09:12Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/17002
- **Fichiers** : `The_MasterMind_3.mq5`

> The Expert Advisor processes signals from four iWPR indicators with different averaging periods.

## Description

**Author of the idea** — [L.Bigger](/en/users/creativesilence "L.Bigger (CreativeSilence)"), **author of the MQL5 code** — [barabashkakvn](/en/users/barabashkakvn).

The Expert Advisor processes signals from four iWPR indicators with different averaging periods: iWPR(26), iWPR(27), iWPR(29), iWPR(30). The OBJ\_TEXT objects are displayed on the chart, keeps a log file.

sig\_buy=iWPRGet(handle\_iWPR\_26,0);  
   sig\_sell=iWPRGet(handle\_iWPR\_27,0);  
   sig\_high=iWPRGet(handle\_iWPR\_29,0);  
   sig\_low=iWPRGet(handle\_iWPR\_30,0);  
  
//Comment("sig\_buy=",sig\_buy," sig\_sell=",sig\_sell);   
  
   if(sig\_buy<-99.99 && sig\_sell<-99.99 && sig\_high<-99.99 && sig\_low<-99.99)  
     {  
      BuyValue=1;  
     }  
  
   if(sig\_buy>-0.01 && sig\_sell>-0.01 && sig\_high>-0.01 && sig\_low>-0.01)  
     {  
      SellValue=1;  
     }
