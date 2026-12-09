# Momentum-based Adaptive Channel

- **Catégorie** : Indicators
- **Auteur** : [Yoshihiro Nakata](https://www.mql5.com/en/users/yossy_nkt)
- **Publié** : 2021-06-28T14:00Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/34277
- **Fichiers** : `mba_channel.mq5`

> The Momentum-based Adaptive Channel is a version of the adaptive channel based on the Euclidean distance. It is designed to adapt according to the dynamic market as needed.

## Description

The Momentum-based Adaptive Channel is a version of the adaptive channel based on the Euclidean distance. It is designed to adapt according to the dynamic market as needed.

**Display:**

* red line  — upper channel.
* blue line  — lower channel.

![](https://c.mql5.com/18/294/achan__3.png)  
 gray line is a standard donchian channel.

  

**Settings:**

* channel period   — converted to the Euclidean distance.
* volatility factor — width of one bar.
* volatility smoothing — smoothing period of the volatility.
