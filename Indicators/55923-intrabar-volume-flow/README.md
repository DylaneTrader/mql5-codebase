# Intrabar Volume Flow

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2025-02-11T12:19Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/55923
- **Fichiers** : `Intrabar_Volume.mq5`

> An indicator which visualizes how volume changes over time within each bar. It shows tick volume in a rolling histogram format.

## Description

It's possible to plot incoming volume rather than simply plotting a single volume histogram bar to describe volume in the bar.

Instead of just showing total volume per bar like a standard volume indicator, this indicator plots how volume evolves tick by tick.

This indicator therefore provides a real-time view of volume pressure. If a bar has high tick activity, the histogram will show an increasing trend and amplify in size.If the market has weaker volume, the histogram will reveal weaker peaks.

This creates a linear progression of tick volume in tick time, to visualize volume accumulating for a single bar in a different way.

It can be useful for:

Detecting sudden volume surges in real time.

Tracking microstructural changes in the market.

Understanding volume build-up during a bar's formation.

Spotting absorption or exhaustion (if volume spikes but price doesn't move much).

[![Intrabar volume](https://c.mql5.com/18/159/incoming_volume__1.PNG "Intrabar volume")](https://c.mql5.com/18/159/incoming_volume.PNG "https://c.mql5.com/18/159/incoming_volume.PNG")
