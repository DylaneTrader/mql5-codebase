# Peter Panel 1.0

- **Catégorie** : Experts
- **Auteur** : [Boris](https://www.mql5.com/en/users/mokara)
- **Publié** : 2020-09-08T14:54Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/30955
- **Fichiers** : `PeterPanel.mq5`

> Trading panel that allows user to define levels of trade by simply dragging lines.

## Description

[![](https://c.mql5.com/18/294/PeterPanel__3.gif)](https://c.mql5.com/18/294/PeterPanel__2.gif "https://c.mql5.com/18/93/PeterPanel.gif")

- "Peter Panel ©" allows user to define and execute custom trading setups by simply dragging three lines called; Aqua, Green and Red.

- For an easier operation disable "show trade levels"  and enable "select object by single mouse click" in tools:options menu.

### **[DEFINITION OF LINES]**

---

* **AQUA** determines entry level for pending orders; BUY\_STOP, BUY\_LIMIT, SELL\_STOP, SELL\_LIMIT.
* **GREEN** determines take profit for BUY, BUY\_STOP, BUY\_LIMIT and stop loss for SELL, SELL\_STOP, SELL\_LIMIT.
* **RED** determines take profit for SELL, SELL\_STOP, SELL\_LIMIT and stop loss for BUY, BUY\_STOP, BUY\_LIMIT.
* Green should always be above red.
* Aqua should always be above of current ask for BUY\_STOP and SELL\_LIMIT and below of current bid for SELL\_STOP and BUY\_LIMIT orders.

### **[ORDER MODIFICATION]**

---

* Select order on the listview.
* Lines will be adjusted automatically corresponding to order price, tp, and sl.
* Set new levels by dragging lines.
* Click Modify button.

### **[CLOSING/DELETING ORDER]**

---

* Select order on the listview.
* Click Close button. Opened positions will be closed, pending orders will be deleted.

### **[RESET]**

---

* In order to reset lines to their initial positions click Reset button.

### **[VOLUME ADJUSTMENT]**

---

* Enter required volume in LOTS edit box.
* To select minimal amount of tradeable volume click Min button.
* To select maximal amount of tradeable volume click Max button.
* To normalize user entered volume click Norm button. It returns nearest tradeable volume.
