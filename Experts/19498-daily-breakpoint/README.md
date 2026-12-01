# Daily BreakPoint

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2018-01-22T09:54Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/19498
- **Fichiers** : `Daily_BreakPoint.mq5`

> A daily bar breakout strategy.

## Description

**Author of the idea**: [Gusti Risyadi Noor](/en/users/risyadi "Gusti Risyadi Noor (risyadi)"), **author of the mq5 code**: [barabashkakvn](/en/users/barabashkakvn).

Breakout of the daily bar at the distance of "Daily Break" points.

### Input Parameters

* **Lots manual** - enable/disable manual setting of lot value;
* **Lots** - position volume (manual input);
* **Risk** - position volume as percent of free margin;
* **Stop Loss**
* **Take Profit**
* **Close by signal** - reversing position opening direction;
* **"Daily Break" Break point** - the size of the breakout;
* **"Daily Break" Last bar size min** - the minimum bar size;
* **"Daily Break" Last bar size max** - the maximum bar size;
* **"Daily Break" Trailing stop** - trailing value;
* **"Daily Break" Trailing step** - trailing step value.

The strategy works well on the H1 timeframe:

![Daily BreakPoint AUDNZD,H1](https://c.mql5.com/18/282/Daily_BreakPoint_AUDNZDfH1__1.png "Daily BreakPoint AUDNZD,H1")

![Daily BreakPoint USDJPY,H1](https://c.mql5.com/18/282/Daily_BreakPoint_USDJPY3H1__1.png "Daily BreakPoint USDJPY,H1")
