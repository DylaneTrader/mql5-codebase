# Bid-Ask Pressure Dashboard

- **Catégorie** : Indicators
- **Auteur** : [Chukwubuikem Okeke](https://www.mql5.com/en/users/bikeen)
- **Publié** : 2026-03-16T07:44Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/70631
- **Fichiers** : `Bid-Ask_Pressure.mq5`

> A lightweight tick-driven dashboard that reveals short-term Bid-Ask pressure directly on the chart.

## Description

**Bid-Ask Profile Dashboard for MT5**

This tool demonstrates how to build a real-time microstructure visualization panel directly on a MetaTrader 5 chart using the standard [ChartObject](/en/docs/standardlibrary/chart_object_classes) GUI framework.

The project implements a custom Bid-Ask monitoring dashboard that tracks consecutive tick price changes from incoming ticks and converts them into a simple yet informative market pressure histogram. A lightweight structure stores recent price updates and evaluates directional movement to estimate short-term buying or selling pressure.

Key Features

* Fully custom GUI dashboard built with chart objects
* Real-time Bid and Ask price monitoring
* Consecutive price trend analysis with trend-strength decay
* Dynamic histogram bars representing market pressure
* Color-coded direction detection (buy vs sell pressure)
* Interactive close button for quick indicator removal
* Efficient tick-driven updates
* Developer Insights

The source code also demonstrates practical techniques for:

1. Building custom trading dashboards in MQL5
2. Managing lightweight price buffers
3. Implementing directional trend-strength logic with decay handling
4. Creating reusable GUI helper functions
5. Updating interface components efficiently in real time

**Testing Note**

       The most reliable way to evaluate its behavior is by attaching it to a **live chart with active market ticks**.

This project is well suited for developers interested in tick-level market analysis, trading dashboards, and custom interface development in MQL5.  
  
  
  
  
                                    [![Bid-Ask Pressure : Live Chart](https://c.mql5.com/18/177/bid-ask_pressure__1.png "Bid-Ask Pressure : Live Chart")](https://c.mql5.com/18/177/bid-ask_pressure.png "https://c.mql5.com/18/177/bid-ask_pressure.png")
