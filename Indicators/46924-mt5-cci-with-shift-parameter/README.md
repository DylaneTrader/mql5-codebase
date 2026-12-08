# MT5 CCI with shift parameter

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2023-10-20T23:51Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/46924
- **Fichiers** : `CCI_withShift_v1_01.mq5`, `Test_CustomCCI.mq5`

> The default CCI in MT5 doesn't have the shift parameter. This script implements the shift.

## Description

A simple extension to the CCI indicator using the iCCI function call. Now you have a shift parameter which will shift the plot by user defined bars.

This is somewhat an educational code as it reveals how to apply a shift feature to any indicator based on shifting the buffer index.

When you use [i - shift], you are effectively shifting the index in the buffer.

Visually, it moves the plot from right to left. It is giving an after the fact representation of the signal...which may not be useful to most people, but can be useful in some trading systems.

[![No shift](https://c.mql5.com/18/196/img_1__3.jpg "No shift")](https://c.mql5.com/18/196/img_1__2.jpg "https://c.mql5.com/18/152/img_1.JPG")

[![Shift applied](https://c.mql5.com/18/196/img_2__3.jpg "Shift applied")](https://c.mql5.com/18/196/img_2__2.jpg "https://c.mql5.com/18/152/img_2.JPG")

The "Test\_CustomCCI" script shows how the indicator can be utilized with iCustom.

Place both files in the Indicators/Examples folder and compile CCI\_withShift before compiling the other file. They will both show as usable indicators in the software.
