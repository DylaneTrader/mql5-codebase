# Close panel

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2019-02-07T08:54Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23450
- **Fichiers** : `Close_panel.mq5`

> A panel to close positions based on class CDialog. Buttons based on class СButton.

## Description

A panel based on class [CDialog](/en/docs/standardlibrary/controls/cdialog) works for all symbols and magic numbers. It has three buttons based on class [CButton](/en/docs/standardlibrary/controls/cbutton)

* "Close all" - closing all positions
* "Close loss more ... " - closing losing positions only, moreover, only those having the loss exceeding the Loss parameter
* "Close profit more ... " -closing profitable positions only, moreover, only those having the profit exceeding the Profit parameter

All trades are performed within one run: If an error occurs during closing, then this error will not be processed in any way.

![Close panel](https://c.mql5.com/18/290/2018-12-01_06h27_04__1.png "Close panel")
