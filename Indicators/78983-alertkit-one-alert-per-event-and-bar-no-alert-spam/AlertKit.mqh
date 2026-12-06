//+------------------------------------------------------------------+
//|                                                     AlertKit.mqh |
//|                                 Copyright 2026, Mykyta Samoiliuk |
//|                         https://www.mql5.com/en/users/nikita9995 |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Mykyta Samoiliuk"
#property link      "https://www.mql5.com/en/users/nikita9995"

//--- one alert per event per bar, never on an unfinished bar, and never
//--- a burst of history when the indicator is attached to a chart
#define ALERTKIT_MAX_KEYS 8

//+------------------------------------------------------------------+
//| Alert dispatcher with per-event memory                           |
//+------------------------------------------------------------------+
class CAlertKit
  {
private:
   string            m_key[ALERTKIT_MAX_KEYS];
   datetime          m_fired[ALERTKIT_MAX_KEYS];
   int               m_keys;
   datetime          m_seed;
   bool              m_ready;
   bool              m_popup;
   bool              m_push;
   bool              m_mail;
   bool              m_sound;
   string            m_sound_file;
   int               m_cooldown;
   datetime          m_last_sent;
   int               m_log;
   string            m_symbol;

   int               Index(const string key);
   void              Write(const string action, const string key,
                           const datetime bar_time, const string note);

public:
                     CAlertKit(void);
                    ~CAlertKit(void);
   void              Channels(const bool popup, const bool push, const bool mail,
                              const bool sound, const string sound_file);
   void              Cooldown(const int seconds);
   bool              Init(const string symbol, const datetime last_closed_bar,
                          const string log_file);
   void              Deinit(void);
   bool              Fire(const string key, const datetime bar_time, const string text);
   datetime          LastFired(const string key);
  };
//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CAlertKit::CAlertKit(void)
  {
   m_keys=0;
   m_seed=0;
   m_ready=false;
   m_popup=true;
   m_push=false;
   m_mail=false;
   m_sound=false;
   m_sound_file="alert.wav";
   m_cooldown=0;
   m_last_sent=0;
   m_log=INVALID_HANDLE;
   m_symbol="";
   ArrayInitialize(m_fired, 0);
  }
//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CAlertKit::~CAlertKit(void)
  {
   Deinit();
  }
//+------------------------------------------------------------------+
//| Which channels to use                                            |
//+------------------------------------------------------------------+
void CAlertKit::Channels(const bool popup, const bool push, const bool mail,
                         const bool sound, const string sound_file)
  {
   m_popup=popup;
   m_push=push;
   m_mail=mail;
   m_sound=sound;
   if(StringLen(sound_file)>0)
      m_sound_file=sound_file;
  }
//+------------------------------------------------------------------+
//| Minimum seconds between two alerts of any kind                   |
//+------------------------------------------------------------------+
void CAlertKit::Cooldown(const int seconds)
  {
   m_cooldown=(seconds>0) ? seconds : 0;
  }
//+------------------------------------------------------------------+
//| Remembers the bar the indicator starts from. Everything older is |
//| history and must stay silent, otherwise attaching to a chart     |
//| throws a hundred popups at once.                                 |
//+------------------------------------------------------------------+
bool CAlertKit::Init(const string symbol, const datetime last_closed_bar,
                     const string log_file)
  {
   m_symbol=(StringLen(symbol)>0) ? symbol : _Symbol;
   m_seed=last_closed_bar;
   m_keys=0;
   ArrayInitialize(m_fired, 0);
   m_last_sent=0;
   m_ready=true;

   if(StringLen(log_file)>0)
     {
      m_log=FileOpen(log_file, FILE_WRITE|FILE_ANSI|FILE_CSV, ',');
      if(m_log==INVALID_HANDLE)
         Print("AlertKit: cannot open ", log_file, ", error ", GetLastError());
      else
         FileWrite(m_log, "sent_at", "action", "key", "bar_time", "note");
     }
   return(true);
  }
//+------------------------------------------------------------------+
//| Closes the log. Safe to call twice.                              |
//+------------------------------------------------------------------+
void CAlertKit::Deinit(void)
  {
   if(m_log!=INVALID_HANDLE)
     {
      FileClose(m_log);
      m_log=INVALID_HANDLE;
     }
   m_ready=false;
  }
//+------------------------------------------------------------------+
//| Slot of an event name, new names are registered on first use     |
//+------------------------------------------------------------------+
int CAlertKit::Index(const string key)
  {
   for(int i=0; i<m_keys; i++)
      if(m_key[i]==key)
         return(i);
   if(m_keys>=ALERTKIT_MAX_KEYS)
      return(-1);
   m_key[m_keys]=key;
   m_fired[m_keys]=0;
   m_keys++;
   return(m_keys-1);
  }
//+------------------------------------------------------------------+
//| Every decision goes to the log, that is what makes the module    |
//| checkable: alerts themselves are silent in the strategy tester   |
//+------------------------------------------------------------------+
void CAlertKit::Write(const string action, const string key,
                      const datetime bar_time, const string note)
  {
   if(m_log==INVALID_HANDLE)
      return;
   FileWrite(m_log,
             TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS),
             action, key,
             TimeToString(bar_time, TIME_DATE|TIME_SECONDS),
             note);
   FileFlush(m_log);
  }
//+------------------------------------------------------------------+
//| Reports the signal. True means it really went out.               |
//+------------------------------------------------------------------+
bool CAlertKit::Fire(const string key, const datetime bar_time, const string text)
  {
   if(!m_ready)
      return(false);
   if(bar_time<=m_seed)
     {
      Write("history", key, bar_time, "older than the start bar");
      return(false);
     }
   int idx=Index(key);
   if(idx<0)
     {
      Write("no_slot", key, bar_time, "more than " + IntegerToString(ALERTKIT_MAX_KEYS) + " events");
      return(false);
     }
   if(m_fired[idx]==bar_time)
     {
      Write("duplicate", key, bar_time, "already sent for this bar");
      return(false);
     }
   if(m_cooldown>0 && m_last_sent>0 && (TimeCurrent()-m_last_sent)<m_cooldown)
     {
      Write("cooldown", key, bar_time, "too soon after the previous one");
      return(false);
     }

   m_fired[idx]=bar_time;
   m_last_sent=TimeCurrent();

   string body=m_symbol + " " + text;
   if(m_popup)
      Alert(body);
   if(m_push)
      SendNotification(body);
   if(m_mail)
      SendMail("MT5 alert: " + m_symbol, body);
   if(m_sound)
      PlaySound(m_sound_file);

   Write("alert", key, bar_time, text);
   return(true);
  }
//+------------------------------------------------------------------+
//| Bar of the last alert for the event, zero when there was none    |
//+------------------------------------------------------------------+
datetime CAlertKit::LastFired(const string key)
  {
   for(int i=0; i<m_keys; i++)
      if(m_key[i]==key)
         return(m_fired[i]);
   return(0);
  }
//+------------------------------------------------------------------+
