# Prop Firm News Window Countdown and Spread Monitor

- **Catégorie** : Indicators
- **Auteur** : [Nazim Yurtcan](https://www.mql5.com/en/users/nzmyrtcn)
- **Publié** : 2026-11-21T14:25Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79865
- **Fichiers** : `PropFirm_News_Spread_Monitor.mq5`

> Tracks live MQL5 economic calendar events and real-time Bid-Ask spread in a chart HUD, exposing three iCustom buffers for EA news and spread gating.

## Description

News releases move spreads before price even breaks a level. If you're running an Expert Advisor through CPI, NFP, or a central bank rate decision, a wider Ask-Bid gap can stop out tight trades or violate a funded account's restricted news window. Checking the calendar manually on every chart doesn't scale.

I built **PropFirm News Spread Monitor** to track the live MQL5 economic calendar and real-time spread in one lightweight chart panel. Every 250 milliseconds on the timer (plus incoming ticks), the indicator evaluates whether the symbol sits inside your pre-news warning window, inside the post-news lockout window, or above your maximum allowed spread in points. It writes those readings directly to three iCustom buffers so any EA can read a single numeric state code before sending an order.

![PropFirm News Spread Monitor HUD](https://c.mql5.com/18/562/preview_750px__1.png "PropFirm News Spread Monitor HUD")

### iCustom Buffers and State Machine

Your EA only reads bar index 0 via CopyBuffer . The indicator exposes three DRAW\_NONE data buffers and renders an optional top-right HUD (10 chart objects total, DPI-scaled for high-resolution displays). Buffer 0 ( ExtStateBuf ) outputs 0 ( STATE\_INIT ), 1 ( STATE\_NORMAL ), 2 ( STATE\_PRE\_NEWS ), 3 ( STATE\_LOCKED\_WINDOW ), or 4 ( STATE\_SPREAD\_ALERT ). Buffer 1 ( ExtSpreadBuf ) reports the live Bid-Ask spread in points via \_Point with a SYMBOL\_SPREAD fallback. Buffer 2 ( ExtSecondsToNewsBuf ) holds signed seconds to the active event (negative during post-news lockout, or EMPTY\_VALUE when clear for 24 hours).

When the built-in [MQL5 Economic Calendar](/en/docs/calendar) returns zero events (such as inside Strategy Tester or on an offline weekend chart), the monitor switches to a daily UTC fallback window if InpEnableManualUtcFallback is enabled. Once a live calendar event enters the post-news lockout range, g\_lockedNewsWinEnd seals the lockout end timestamp so the window stays locked until the timer expires.

### EA Integration Snippet (MQL5)

```
int g_newsMonitorHandle = INVALID_HANDLE;

int OnInit()
  {
   g_newsMonitorHandle = iCustom(_Symbol, _Period, "PropFirm_News_Spread_Monitor");
   if(g_newsMonitorHandle == INVALID_HANDLE)
      return(INIT_FAILED);
   return(INIT_SUCCEEDED);
  }

bool IsNewsAndSpreadClear()
  {
   double stateBuf[1];
   if(CopyBuffer(g_newsMonitorHandle, 0, 0, 1, stateBuf) <= 0)
      return(false);
   return((int)MathRound(stateBuf[0]) == 1); // 1 == STATE_NORMAL
  }
```

### Input Parameters

| Parameter | Default | Description |
| --- | --- | --- |
| InpPreNewsMinutes | 15 | Pre-news warning window in minutes before the event timestamp ( >= 1 ). |
| InpPostNewsMinutes | 15 | Post-news lockout window in minutes after the event timestamp ( >= 1 ). |
| InpMaxSpreadPoints | 25.0 | Maximum allowed Bid-Ask spread in points before raising STATE\_SPREAD\_ALERT ( >= 1.0 ). |
| InpHighImpactOnly | true | When true , tracks high-impact calendar events only; when false , includes moderate-impact events. |
| InpFilterChartCurrencies | true | Filters calendar events to match the active chart's base or profit currency. |
| InpEnableManualUtcFallback | true | Uses a daily UTC schedule window when the MQL5 calendar returns no events. |
| InpManualNewsUtcHour | 13 | Manual fallback event hour in UTC ( 0-23 ). |
| InpManualNewsUtcMinute | 30 | Manual fallback event minute in UTC ( 0-59 ). |
| InpManualNewsLabel | Manual UTC Event | Event title displayed on the HUD when manual UTC fallback is active. |
| InpPanelX | 20 | Top-right HUD panel horizontal offset in pixels. |
| InpPanelY | 20 | Top-right HUD panel vertical offset in pixels. |

### Technical Scope

This indicator handles single-chart live calendar countdowns, spread gating, and iCustom state output. It doesn't flatten open positions, delete pending orders, replay historical M1 tick curves, or inspect backtest HTML reports. For full account-level risk utilities and related documentation, see [my MQL5 profile](/en/users/nzmyrtcn).
