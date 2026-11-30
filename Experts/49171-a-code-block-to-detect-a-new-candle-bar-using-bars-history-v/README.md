# A Code block to detect A "New Candle/Bar" using bars history (very effective way)

- **Catégorie** : Experts
- **Auteur** : [Hapu Arachchilage Tharindu Lakmal](https://www.mql5.com/en/users/51241974)
- **Publié** : 2024-04-11T12:05Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/49171
- **Fichiers** : `NEW_BAR_CHECK.mq5`

> If you only want to execute your code blocks "only once per bar" it's important to check if there is new bar arrived or not.

## Description

In previous code I used the **time** to detect a new bar. This time let's use the **bars count** to detect a new bar. it's way **lighter and faster** than using the time method.

* Declare the variables in **integer** data type to store the bar counts.
* Assign the bars count for the ***"BarsTotal\_OnInt"*** at the initialization.
* Use **iBars();** function to assign the bars count for the ***"BarsTotal\_OnTick"*** variable at live chart. This variable is updated on **every tick.**
* Use **comments** and **alerts** to check the code accuracy.

[![](https://c.mql5.com/18/298/4491929582288__3.png)](https://c.mql5.com/18/298/4491929582288__2.png "https://c.mql5.com/18/155/4491929582288.png")

```
int BarsTotal_OnInt; 
int BarsTotal_OnTick;
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {  
   BarsTotal_OnInt = iBars(NULL,PERIOD_CURRENT); // Asign the total bars at initialization
   return(INIT_SUCCEEDED);
  }
  
void OnTick() // OnTick Function
  {   
   BarsTotal_OnTick = iBars(NULL,PERIOD_CURRENT); // Stores the latest amount
   
   if(BarsTotal_OnTick > BarsTotal_OnInt) // New bar has arrived
   {
    BarsTotal_OnInt = BarsTotal_OnTick; // Updates the history.
    Alert("New Bar has arrived");
    Comment("Bars Count in history -: ", BarsTotal_OnInt, "\n", "Bars Count in Live -: ", BarsTotal_OnTick);

     // Your Code goes here. --------------------------
    
    // You can update a "flag" / variable to use it on later too. 

   }
  }
```
