# Demo_resource_EA

- **Catégorie** : Experts
- **Auteur** : [MetaQuotes](https://www.mql5.com/en/users/metaquotes)
- **Publié** : 2011-02-15T13:06Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/293
- **Fichiers** : `demo_resource_ea.mq5`

> The example of use of the resources. It creates a button, using the object of OBJ_BITMAP_LABEL type.

## Description

This is the version of the **[Demo\_Create\_OBJ\_BITMAP\_LABEL\_EA](/en/code/289)** Expert Advisor with resources, built-in in the .EX5 file.

The euro.bmp and dollar.bmp is included and used as a resources:

```
#resource "\\Images\\euro.bmp";    // euro.bmp is located in client_terminal_data_folder\MQL5\Images\
#resource "\\Images\\dollar.bmp";  // dollar.bmp is located in client_terminal_data_folder\MQL5\Images\
```

The graphic object of [OBJ\_BITMAP\_LABEL](/en/docs/constants/objectconstants/enum_object) type allows to create the buttons with different size and form. The object of OBJ\_BITMAP\_LABEL type can change it's state by click, but selection of object must be disabled.

By default, the "Disable selection" property is enabled for all graphic objects, created in MQL5.
