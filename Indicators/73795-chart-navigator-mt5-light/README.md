# Chart Navigator MT5 Light

- **Catégorie** : Indicators
- **Auteur** : [Ivan Butko](https://www.mql5.com/en/users/capitalplus)
- **Publié** : 2026-07-08T14:32Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/73795
- **Fichiers** : `Chart_Navigator_MT5_Light.mq5`

> Chart Navigator MT5 Light a mini-chart for quickly navigating the price chart and instantly jumping to your markers on it

## Description

**Chart Navigator MT5 Light** — a mini-chart for quickly navigating the price chart and jumping straight to your markers on it.

This indicator adds a compact mini-map of the entire price chart to the chart. This map helps you navigate quickly through the history and return to important points marked by vertical lines.

The main benefit of this simple navigator is not scrolling through the chart, but quickly jumping to the required area without the tedious scrolling involved in a manual search. If you place a vertical line on the chart to mark an important event, this line will also be displayed on the mini-map. You can then move far forward or backward through the history, locate the marker on the mini-map and quickly return to the desired point with a single click. This is handy, for example, when you need to mark important dates, signals, trades, news items, analysis zones or any other points you need to return to quickly.

[![](https://c.mql5.com/18/180/6370827661876__5.png)](https://c.mql5.com/18/180/6370827661876__4.png "https://c.mql5.com/18/180/6370827661876.png")

**How it works**

The mini-chart displays the selected section of the history as a compact price line. The currently visible area of the main chart is highlighted by a frame. Clicking on the mini-chart moves the chart to the selected point, whilst dragging the frame allows you to move quickly through the history.

![](https://c.mql5.com/18/180/1817523607181__2.gif)

Vertical lines from the main chart are displayed on the mini-chart as time markers. This allows you to use the mini-chart not only for general navigation, but also as a quick reference to important points on the chart.

Example scenario

1. Place a vertical line at a key point on the chart.
2. Jump far ahead to another part of the history, for example several months or a year ahead.
3. Find this vertical line on the mini-map.
4. Click on the marker on the mini-map.
5. The main chart will immediately jump to the marked point.

![](https://c.mql5.com/18/180/1508811630202__2.gif)

The mini-map can also be scaled down in height and left at the bottom of the chart as a narrow navigation bar. In this form, it takes up almost no space, but remains useful for quick navigation and jumping to markers.

![](https://c.mql5.com/18/180/3953645142878__2.gif)

**Key features**

* quick navigation through the chart’s history;
* jump to a selected area by clicking on the mini-map;
* dragging the frame of the currently visible section;
* display of vertical lines on the mini-chart;
* quickly return to important markers on the chart;
* dynamic date display when hovering over the mini-map;
* resize the mini-map using the mouse;
* the option to use the map as a compact bottom navigation bar.

**Date settings**

In the indicator, you can set the start date for the mini-chart. This is useful if you do not need to display the instrument’s entire available history, but only need to work with the current period. You can also enable the end date for the range. By default, this is disabled, but the date value itself is retained in the settings so that it can be quickly enabled if necessary.

The dynamic date above the mini-chart, which tracks the cursor’s position on it, helps you understand more precisely which part of the history the section of the mini-chart corresponds to.

**Technical features**

The mini-chart is rendered using a canvas. The indicator does not trade, does not send trade requests, does not use DLLs, does not access external services and does not save data to files.

**Note**

Chart Navigator MT5 Light is not a trading signal; it does not analyse the market or make trading decisions. Its purpose is to speed up work with long historical data and help you quickly locate marked points on the chart.

There is also a professional version of this indicator with advanced functionality.
