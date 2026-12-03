# EA High and Low last 24 hours

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2017-03-02T12:21Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/17528
- **Fichiers** : `EA_High_and_Low_last_24_hours.mq5`

> An example of receiving the High and Low prices of bars over the past 24 hours.

## Description

An example of receiving the High and Low prices of bars over the past 24 hours.

Hot Keys:

* The "H" key (case insensitive) — find the High price
* The "L" key (case insensitive) — find the Low price

To get the High and Low prices, the third form of call [CopyHigh](/en/docs/series/copyhigh) and [CopyLow](/en/docs/series/copylow) is used:

Requesting based on the first and last date of the required time interval:

int  CopyHigh(  
   string           symbol\_name,      // Symbol name  
   ENUM\_TIMEFRAMES  timeframe,        // Period  
   datetime         start\_time,       // Start date  
   datetime         stop\_time,        // End date  
   double           high\_array[]      // Array to copy High prices  
   );

Requesting based on the first and last date of the required time interval:

int  CopyLow(  
   string           symbol\_name,     // Symbol name  
   ENUM\_TIMEFRAMES  timeframe,       // Period  
   datetime         start\_time,      // Start date  
   datetime         stop\_time,       // End date  
   double           low\_array[]      // Array to copy Low prices  
   );

The time interval is represented as follows:

datetime stop\_time   = TimeCurrent();              // stop date and time   
         datetime start\_time  = stop\_time-24\*60\*60;         // start date and time

start\_time <-> stop\_time

Visualization:

For convenience, text information is displayed on the chart (the example with low prices):

![EA High and Low last 24 hours comment](https://c.mql5.com/18/280/EA_High_and_Low_last_24_hours_comment__1.png "EA High and Low last 24 hours comment")

Also a vertical line is displayed in the chart (it shows the left border of the time interval), and a horizontal line is shown (means the searched price) — (the example with low prices):

![EA High and Low last 24 hours lines](https://c.mql5.com/18/280/EA_High_and_Low_last_24_hours_lines__1.png "EA High and Low last 24 hours lines")

The video with a sample search:
