# EquiPeak Drawdown Tracker

- **Catégorie** : Indicators
- **Auteur** : [Enrique Enguix](https://www.mql5.com/en/users/envex)
- **Publié** : 2025-04-14T08:07Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/58231
- **Fichiers** : `EquiPeak_Drawdown_tracker_ing.mq5`

> EquiPeak Drawdown Tracker is an indicator designed to monitor and record the maximum drawdown of your trading account in real time. It's not just a current drawdown indicator; it's especially useful for visually comparing your current drawdown with the maximum historical drawdown you expect or have previously recorded.

## Description

### What exactly is it for?

* Visual reference of your EAs' performance: Manually enter your strategy's known or expected Historical Maximum Drawdown (e.g., from backtesting or previous results). This way, you'll always have a clear reference to see if your EA is within normal parameters or experiencing an unexpected situation.
* Continuous monitoring of current risk: You can also use it to monitor the current drawdown in real time and check if you are exceeding critical levels that require your immediate attention.
* Smart and detailed notifications: The indicator sends push notifications (to your mobile phone via the MetaTrader app) whenever a new drawdown record is set, or periodically (depending on your settings), to keep you informed without overwhelming you with unnecessary messages.
* Automatic logging: Allows you to continuously log the drawdown to an external file (CSV or TXT) for later analysis.

### Who is it for?

* Traders who operate with automatic or semi-automatic systems   and want to quickly know if their EA is performing within the maximum expected drawdown.
* Users who need to visually check the behavior of their strategies   under real-life conditions versus expectations based on previous tests.
* Any trader who wants to effectively manage their risk, knowing immediately when their trading goes beyond acceptable limits.

## Detailed Configuration Guide (Inputs)

These are all the customizable parameters of the indicator:

1. Magics to monitor (-1 tracks all)  
    Specifies the magic numbers of the positions to track. Use   -1   to monitor all of them.
2. Initial Max DD (%)  
    This is where you enter your EA's known historical maximum drawdown (e.g., the highest result obtained in a long backtest). This will serve as a visual reference.
3. Refresh Interval (seconds)  
    Frequency of calculation updates.
4. MaxDD update mode  
    Defines how the all-time high is updated:
   * UPDATE\_MAX\_DD\_IF\_BIGGER: Automatically updates if the current one exceeds the entered history.
   * NO\_UPDATE\_MAX\_DD: Never updates the manually entered historical value, but sends notifications every 60 minutes about the current status.
5. Send push notifications?  
    Enable or disable push notifications to your mobile.
6. Fixed or peak reference?  
    Choose how to define the balance reference:
   * REF\_FIXED\_BALANCE: Fixed balance, entered manually.
   * REF\_PEAK\_BALANCE: Always use the maximum balance reached (saved automatically).
7. Fixed balance (0 => current)  
    Initial fixed balance. If you use   0, the current balance is taken when loading the indicator.
8. Color for current DD text  
    Color of the current drawdown text.
9. Color for max DD text  
    Historical drawdown text color.
10. Font size (current DD)  
     Font size of the current drawdown.
11. Font size (max DD)  
     Historical drawdown font size.
12. Labels behind chart?  
     Place the texts behind the graphic.
13. Label X (pixels)  
     Horizontal distance from the left edge.
14. Label Y (pixels)  
     Vertical distance from the top edge.
15. Vertical spacing  
     Vertical space between texts.
16. Print logs in Journal?  
     Enable detailed messages in the Journal.
17. Enable File Log  
     Automatically records the current drawdown to an external file.
18. File extension (CSV or TXT)  
     Choose the format of the generated file.

### Automatic registration in file

Drawdown values are automatically logged along with the date and time in CSV or TXT format, located in the MT5 common folder ( *MetaTrader 5 Terminal/Common/Files/* ). This is ideal for analyzing your results later.

### Important recommendations to get the most out of it

* Always enter the expected Historical Maximum Drawdown   (backtesting result, previous performance, etc.) in the input   *"Initial Max DD (%)"* . This will allow you to quickly assess whether your EA is experiencing a normal period or needs adjustments.
* Place the indicator on a dedicated chart, monitoring all the magic numbers, or on each specific chart if you prefer independent data.
* Carefully adjust the refresh rate, colors, position, and size of text for optimal viewing based on your preferences.

### To receive push notifications on your mobile

1. Open MetaTrader on mobile and copy your   *MetaQuotes ID*   ( *Settings > Messages* ).
2. In MetaTrader 5 desktop, go to   *Tools > Options > Notifications* .
3. Brand   Enable Push Notifications   and paste your MetaQuotes ID.

[![](https://c.mql5.com/18/161/equipeak-drawdown-tracker-screen-3530-preview__5.jpg)](https://c.mql5.com/18/161/equipeak-drawdown-tracker-screen-3530-preview__4.jpg "https://c.mql5.com/18/161/equipeak-drawdown-tracker-screen-3530-preview__2.jpg")

[![](https://c.mql5.com/18/161/equipeak-drawdown-tracker-screen-8242-preview__4.jpg)](https://c.mql5.com/18/161/equipeak-drawdown-tracker-screen-8242-preview__3.jpg "https://c.mql5.com/18/161/equipeak-drawdown-tracker-screen-8242-preview__1.jpg")
