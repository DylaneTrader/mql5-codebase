# MT5 Telegram Trade Notifier (Bot API) — Deal Alerts

- **Catégorie** : Experts
- **Auteur** : [The Hung Ngo](https://www.mql5.com/en/users/thehung21)
- **Publié** : 2026-01-08T11:35Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/68014
- **Fichiers** : `TelegramTradeNotify.mq5`

> Utility MT5 EA that sends BUY/SELL deal notifications to Telegram via Bot API (WebRequest)

## Description

**Overview**  
 TelegramTradeNotify is a lightweight MT5 utility EA that sends trade execution (deal) notifications to Telegram using Telegram Bot API (sendMessage).

**Key Features**

* Sends alerts on executed deals (TRADE\_TRANSACTION\_DEAL\_ADD)
* Optional filter: BUY/SELL only
* UTF-8 URL encoding (supports Vietnamese & emojis)
* Optional disable web page preview
* Simple inputs: Bot Token, Chat ID, timeout, prefix

**Setup**

1. Create a Telegram bot and get the bot token.
2. Get your target chat id (user/group) or use @channelusername.
3. In MetaTrader 5: Tools → Options → Expert Advisors  
    Enable “Allow WebRequest for listed URL” and add: [https://api.telegram.org](https://api.telegram.org/ "https://api.telegram.org/")
4. Attach the EA to any chart and set:

   * InpBotToken
   * InpChatId

**Notes / Troubleshooting**

* If WebRequest fails, check network/firewall/DNS and ensure the URL is allowed in MT5 options.
* Some networks/VPS may block Telegram; switching network or using a relay server can help.

**Inputs**

* InpBotToken: Telegram bot token
* InpChatId: chat id or @channelusername
* InpSendTestOnInit: send a test message when EA starts
* InpNotifyBuySellOnly: notify only BUY/SELL deals
* InpTimeoutMs: WebRequest timeout
* InpMsgPrefix: message prefix

![](https://c.mql5.com/18/174/Screenshot_2026-01-08_183231__1.png)
