# DVD Level

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-19T16:58Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16814
- **Fichiers** : `DVD_Level.mq5`

> The Expert Advisor opens trades when the price approaches an integer cent, for example, 1.39, 1.40 or 1.41.

## Description

**Author of the idea** — [Denis Denisov](/en/users/denisdenisov "Denis Denisov (denisdenisov)") , **mq5 code author** — [barabashkakvn](/en/users/barabashkakvn).

The EA operation is based on the analysis of the four iMA indicator readings on different bars:

iMA(Symbol(),PERIOD\_H1,2,0,MODE\_EMA,PRICE\_CLOSE);  
   iMA(Symbol(),PERIOD\_H1,24,0,MODE\_EMA,PRICE\_CLOSE);  
   iMA(Symbol(),PERIOD\_D1,2,0,MODE\_EMA,PRICE\_CLOSE);  
   iMA(Symbol(),PERIOD\_D1,24,0,MODE\_EMA,PRICE\_CLOSE);
