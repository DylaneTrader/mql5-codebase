# Demetra Expert Overlap Map - which of your EAs trade against each other

- **Catégorie** : Indicators
- **Auteur** : [Francesca Draoli](https://www.mql5.com/en/users/draolifrancesca)
- **Publié** : 2026-12-08T12:49Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80738
- **Fichiers** : `DEMETRA_Expert_Overlap_Map.mq5`

> Reads the account history and shows, Expert by Expert, how long two of them held positions on the same symbol at the same time. Choose opposite sides (they cancel out and both pay costs) or the same side (their risk adds up).

## Description

Run three or four Expert Advisors on one account and sooner or later two of them meet on the same symbol. Sometimes one is long while the other is short. For that whole time the two cancel each other out, fully or in part, yet the account still pays the spread, the commission and the swap on both. Other times both are long, and two "small risk" EAs together carry double the risk you thought you had. MetaTrader 5 shows you the positions one by one, but it never tells you how often this happens.

This indicator works it out from the deal history of the account. It rebuilds every position from its deals: the opening deal gives the magic number, the symbol and the side, and the closing deals give the end. Then it checks every pair of positions on the same symbol that were open at the same time. The result is a grid with one row and one column per Expert. Each cell adds up, pair by pair, the time positions of those two Experts were open together.

Set the view to opposite sides and the grid shows where your Experts fight each other. Set it to the same side and it shows where their risk stacks up. The diagonal is each Expert with itself, for example a grid or martingale EA that holds several positions at once. Colors are on a log scale, so ten minutes still shows next to ten days.

On the right, each Expert gets three plain numbers: how many positions it had in the period, how long it had at least one position open, and the net result of those positions, including swap, commission and fees, in your account currency. If nothing overlaps, the footer says so in plain words. That's a good result too.

Rows get a name on their own when they can. Magic 0 shows as Manual, and a magic number with no usable comment shows as Magic 1001, for example. If at least half the positions of a magic number were opened with the same order comment, which many EAs set to their own name, the row shows that comment with the number in brackets. You can also name them yourself in the inputs (1001=Breakout;1002=Grid), and your names always win.

**How to read it**

Look for the brightest cells off the diagonal. In the opposite view, a bright red cell means two Experts spent that long canceling each other out. Compare it with the two Experts' "In market" time: 40 hours out of 2000 is noise, 900 out of 2000 means they are often on opposite sides of the same trade, and one of them may be paying costs just to undo the other.

In the same-side view, a bright gold cell shows how long two Experts carried stacked risk. If each one risks 1% per trade, for those hours the account had about 2% at risk on that symbol.

A colored cell on the diagonal shows an Expert that holds several positions at once on the same symbol, such as a grid or a martingale.

The Net column helps decide what to do. Two Experts that overlap a lot, where one makes money and the other loses, are the first pair to look at.

What it doesn't do. It works from closed history plus the positions still open, which count up to now. The Net column holds what has been booked so far: for an open position that is its opening commission, not its floating profit. Time adds up over pairs, so three positions open together count as three pairs. A position whose opening deal is not in the account history is left out. On a netting account a symbol has one position only. Experts then share it. It carries the magic number of the deal that opened it, and a deal that reverses it starts a new position under its own magic number. The footer says so on a netting account. And the map describes what happened. It does not judge whether the overlap was a good or a bad idea. A hedge can be on purpose.

**Inputs**

Days of history the map covers: 365 by default, 0 for the whole history. A position opened before that and still open inside it counts from the start of the period.

What the matrix shows: opposite sides of the same symbol, or the same side.

Most Experts in the matrix: 2 to 12, 8 by default. The Experts with most positions are shown and the footer says how many there are in total.

Names: optional magic=name pairs separated by semicolons.

Also save the matrix as a CSV file: written once, when the map first loads, to MQL5\Files as DEMETRA\_ExpertOverlap\_opposite.csv or DEMETRA\_ExpertOverlap\_same.csv. It holds every cell with its hours and the number of position pairs, plus the per-Expert numbers.

Distance from the left and from the top edge of the chart, in pixels at 100% screen scaling.

The panel fits itself to the chart. On a smaller chart it uses a smaller font first, then shows fewer Experts, and the footer says how many are left out. If even two don't fit, it says so rather than cut the grid. The button in the corner folds it to its title bar. The map refreshes once a minute, so newly closed trades show up on their own.

The indicator only reads the account history. It never opens, changes or closes a trade.![Opposite view: how long each pair of Experts held opposite positions on the same symbol. Strategy Tester account with four demo Experts.](https://c.mql5.com/18/564/01_opposite_sides__1.png "Opposite view: how long each pair of Experts held opposite positions on the same symbol. Strategy Tester account with four demo Experts.")

![Same-side view: the time their risk was stacked on the same symbol. Strategy Tester account with four demo Experts.](https://c.mql5.com/18/564/02_same_side__1.png "Same-side view: the time their risk was stacked on the same symbol. Strategy Tester account with four demo Experts.")

![Names from the inputs (1001=Trend;1004=Grid); the other rows are named from their order comments. Strategy Tester account with four demo Experts.](https://c.mql5.com/18/564/03_your_own_names__1.png "Names from the inputs (1001=Trend;1004=Grid); the other rows are named from their order comments. Strategy Tester account with four demo Experts.")

![Folded to its title bar on a chart.](https://c.mql5.com/18/564/04_minimized_on_chart__1.png "Folded to its title bar on a chart.")
