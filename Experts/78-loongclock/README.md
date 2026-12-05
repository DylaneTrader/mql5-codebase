# LoongClock

- **Catégorie** : Experts
- **Auteur** : [Loong](https://www.mql5.com/en/users/loong)
- **Publié** : 2010-02-05T10:14Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/78
- **Fichiers** : `cloongclock.mqh`, `loongclock.mq5`

> A very simple sample of clock

## Description

A very simple sample of clock. You can select GMT, SERVER, or LOCAL time.

```
input ENUM_TIME_FUNC  inp_tf = TIME_FUNC_LOCAL;
CLoongClock c1;
int OnInit()
  {
   EventSetTimer(1); // 1 second
   c1.SetTimeFunc(inp_tf);
   return(0);
  }
void OnDeinit(const int reason)
  {
   EventKillTimer();
  }
void OnTimer()
  {
   c1.Timer();
   ChartRedraw();
  }
```

![Loong Clock](https://c.mql5.com/18/188/LoongClock__2.png "Loong Clock")

Loong Clock
