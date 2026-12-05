//+------------------------------------------------------------------+
//|                        propfirm_consistency_and_drawdown_core.mqh|
//|                                    Copyright 2026, Nazim Yurtcan |
//|                             https://www.mql5.com/en/users/nzmyrtcn |
//+------------------------------------------------------------------+
#ifndef __PROPFIRM_CONSISTENCY_AND_DRAWDOWN_CORE_MQH__
#define __PROPFIRM_CONSISTENCY_AND_DRAWDOWN_CORE_MQH__

//--- Core safety constants
const double PFCD_MIN_DENOMINATOR    = 1e-9;
const int    PFCD_MIN_CLOSED_SHIFT   = 1;
const int    PFCD_MAX_RETRY_ATTEMPTS = 3;
const int    PFCD_BASE_BACKOFF_MS    = 100;

//--- Evaluation output structure
struct SPfcdMetricsResult
  {
   double drawdown_pct;
   double daily_drawdown_pct;
   double total_net_profit;
   double max_day_profit;
   double consistency_ratio_pct;
   bool   max_drawdown_breached;
   bool   daily_drawdown_breached;
   bool   consistency_breached;
   bool   denominator_guarded;
   int    closed_bar_shift_used;
  };

//--- Reusable order precheck output structure
struct SPfcdOrderPrecheckResult
  {
   bool   approved;
   bool   retry_allowed;
   double normalized_volume;
   int    backoff_ms;
   int    retry_attempt;
   string reason_code;
  };

//+------------------------------------------------------------------+
//| Enforce closed bar shift >= 1 to eliminate look-ahead bias       |
//+------------------------------------------------------------------+
int PfcdEnforceClosedBarShift(const int requested_shift)
  {
   if(requested_shift < PFCD_MIN_CLOSED_SHIFT)
      return(PFCD_MIN_CLOSED_SHIFT);
   return(requested_shift);
  }

//+------------------------------------------------------------------+
//| Zero-divide safe division requiring denominator > 1e-9           |
//+------------------------------------------------------------------+
double PfcdSafeDivide(const double numerator, const double denominator, const double fallback_value = 0.0)
  {
   if(!MathIsValidNumber(numerator) || !MathIsValidNumber(denominator))
      return(fallback_value);
   if(!(denominator > 1e-9))
      return(fallback_value);
   return(numerator / denominator);
  }

//+------------------------------------------------------------------+
//| Compute percentage drawdown from peak equity with > 1e-9 guard   |
//+------------------------------------------------------------------+
double PfcdComputeDrawdownPct(const double peak_equity, const double current_equity)
  {
   if(!MathIsValidNumber(peak_equity) || !MathIsValidNumber(current_equity))
      return(0.0);
   if(!(peak_equity > 1e-9) || current_equity < 0.0)
      return(0.0);
   double loss = peak_equity - current_equity;
   if(loss <= 0.0)
      return(0.0);
   return((loss / peak_equity) * 100.0);
  }

//+------------------------------------------------------------------+
//| Compute consistency ratio % with > 1e-9 total profit guard       |
//+------------------------------------------------------------------+
double PfcdComputeConsistencyRatioPct(const double max_day_profit, const double total_net_profit)
  {
   if(!MathIsValidNumber(max_day_profit) || !MathIsValidNumber(total_net_profit))
      return(0.0);
   if(!(total_net_profit > 1e-9) || max_day_profit <= 0.0)
      return(0.0);
   return((max_day_profit / total_net_profit) * 100.0);
  }

//+------------------------------------------------------------------+
//| Evaluate PropFirm drawdown and consistency metrics               |
//+------------------------------------------------------------------+
bool PfcdEvaluateMetrics(const double initial_balance,
                         const double peak_equity,
                         const double day_start_equity,
                         const double current_equity,
                         const double &daily_profits[],
                         const double consistency_cap_pct,
                         const double max_daily_dd_pct,
                         const double max_total_dd_pct,
                         const int requested_shift,
                         SPfcdMetricsResult &out_res)
  {
   ZeroMemory(out_res);
   int shift = PfcdEnforceClosedBarShift(requested_shift);
   out_res.closed_bar_shift_used = shift;
   out_res.denominator_guarded   = true;

   if(!MathIsValidNumber(initial_balance) || !MathIsValidNumber(peak_equity) ||
      !MathIsValidNumber(day_start_equity) || !MathIsValidNumber(current_equity))
      return(false);

   if(!(initial_balance > 1e-9) || !(peak_equity > 1e-9) || !(day_start_equity > 1e-9) || current_equity < 0.0)
      return(false);

   if(consistency_cap_pct < 0.0 || max_daily_dd_pct < 0.0 || max_total_dd_pct < 0.0)
      return(false);

   double total_profit = 0.0;
   double best_day     = 0.0;
   int    day_count    = ArraySize(daily_profits);
   for(int i = 0; i < day_count; i++)
     {
      double dp = daily_profits[i];
      if(!MathIsValidNumber(dp))
         return(false);
      total_profit += dp;
      if(i == 0 || dp > best_day)
         best_day = dp;
     }

   if(day_count == 0 || best_day < 0.0)
      best_day = 0.0;

   out_res.total_net_profit      = total_profit;
   out_res.max_day_profit        = best_day;
   out_res.drawdown_pct          = PfcdComputeDrawdownPct(peak_equity, current_equity);
   out_res.daily_drawdown_pct    = PfcdComputeDrawdownPct(day_start_equity, current_equity);
   out_res.consistency_ratio_pct = PfcdComputeConsistencyRatioPct(best_day, total_profit);

   out_res.max_drawdown_breached   = (max_total_dd_pct > 0.0 && out_res.drawdown_pct >= max_total_dd_pct);
   out_res.daily_drawdown_breached = (max_daily_dd_pct > 0.0 && out_res.daily_drawdown_pct >= max_daily_dd_pct);
   out_res.consistency_breached    = (consistency_cap_pct > 0.0 && out_res.consistency_ratio_pct > consistency_cap_pct);

   return(true);
  }

//+------------------------------------------------------------------+
//| Check if MqlTradeResult retcode is transient & retry-eligible    |
//+------------------------------------------------------------------+
bool PfcdIsTransientTradeRetcode(const uint retcode)
  {
   switch(retcode)
     {
      case TRADE_RETCODE_REQUOTE:
      case TRADE_RETCODE_TIMEOUT:
      case TRADE_RETCODE_CONNECTION:
      case TRADE_RETCODE_PRICE_CHANGED:
      case TRADE_RETCODE_PRICE_OFF:
      case TRADE_RETCODE_TOO_MANY_REQUESTS:
         return(true);
      default:
         return(false);
     }
  }

//+------------------------------------------------------------------+
//| Compute bounded exponential retry backoff (<= 3 attempts)        |
//+------------------------------------------------------------------+
int PfcdComputeRetryBackoffMs(const int retry_attempt)
  {
   if(retry_attempt < 0 || retry_attempt >= PFCD_MAX_RETRY_ATTEMPTS)
      return(-1);
   return(PFCD_BASE_BACKOFF_MS * (1 << retry_attempt));
  }

//+------------------------------------------------------------------+
//| Normalize order volume onto broker volume_step with > 1e-9 guard |
//+------------------------------------------------------------------+
double PfcdNormalizeVolumeStep(const double volume,
                               const double volume_min,
                               const double volume_max,
                               const double volume_step)
  {
   if(!(volume_step > 1e-9) || !(volume_min > 1e-9) || volume_max < volume_min)
      return(0.0);

   double clamped = MathMin(volume_max, MathMax(volume_min, volume));
   double steps   = MathFloor(((clamped - volume_min) / volume_step) + 1e-9);
   double norm    = volume_min + steps * volume_step;
   if(norm < volume_min)
      norm = volume_min;
   if(norm > volume_max)
      norm = volume_max;
   return(norm);
  }

//+------------------------------------------------------------------+
//| Reusable order precheck (volume bounds, FreeMargin, retry cap)   |
//+------------------------------------------------------------------+
bool PfcdOrderRiskPrecheckParams(const double volume,
                                 const double volume_min,
                                 const double volume_max,
                                 const double volume_step,
                                 const double free_margin,
                                 const double required_margin,
                                 const uint last_retcode,
                                 const int retry_attempt,
                                 SPfcdOrderPrecheckResult &out_precheck)
  {
   ZeroMemory(out_precheck);
   out_precheck.approved          = false;
   out_precheck.retry_allowed     = false;
   out_precheck.normalized_volume = 0.0;
   out_precheck.backoff_ms        = 0;
   out_precheck.retry_attempt     = retry_attempt;
   out_precheck.reason_code       = "REJECTED";

   if(!MathIsValidNumber(volume) || !MathIsValidNumber(volume_min) ||
      !MathIsValidNumber(volume_max) || !MathIsValidNumber(volume_step) ||
      !MathIsValidNumber(free_margin) || !MathIsValidNumber(required_margin))
     {
      out_precheck.reason_code = "INVALID_NUMERIC";
      return(false);
     }

   if(!(volume_min > 1e-9) || volume_max < volume_min || !(volume_step > 1e-9))
     {
      out_precheck.reason_code = "INVALID_VOLUME_CONSTRAINTS";
      return(false);
     }

   if(volume < volume_min || volume > volume_max)
     {
      out_precheck.reason_code = "VOLUME_OUT_OF_RANGE";
      return(false);
     }

   if(free_margin < 0.0 || required_margin < 0.0 || free_margin < required_margin)
     {
      out_precheck.reason_code = "INSUFFICIENT_FREE_MARGIN";
      return(false);
     }

   if(retry_attempt < 0 || retry_attempt > PFCD_MAX_RETRY_ATTEMPTS)
     {
      out_precheck.reason_code = "RETRY_CAP_EXCEEDED";
      return(false);
     }

   out_precheck.normalized_volume = PfcdNormalizeVolumeStep(volume, volume_min, volume_max, volume_step);

   if(PfcdIsTransientTradeRetcode(last_retcode))
     {
      int backoff = PfcdComputeRetryBackoffMs(retry_attempt);
      if(backoff < 0)
        {
         out_precheck.reason_code = "RETRY_EXHAUSTED";
         return(false);
        }
      out_precheck.retry_allowed = true;
      out_precheck.backoff_ms    = backoff;
      out_precheck.reason_code   = "RETRY_BACKOFF";
      return(false);
     }

   out_precheck.approved    = true;
   out_precheck.reason_code = "READY";
   return(true);
  }

//+------------------------------------------------------------------+
//| Symbol-aware order precheck wrapper using AccountFreeMargin      |
//+------------------------------------------------------------------+
bool PfcdOrderRiskPrecheck(const string symbol,
                           const double volume,
                           const double required_margin,
                           const MqlTradeResult &last_result,
                           const int retry_attempt,
                           SPfcdOrderPrecheckResult &out_precheck)
  {
   double vol_min     = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
   double vol_max     = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
   double vol_step    = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);
   double free_margin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);

   return(PfcdOrderRiskPrecheckParams(volume,
                                      vol_min,
                                      vol_max,
                                      vol_step,
                                      free_margin,
                                      required_margin,
                                      last_result.retcode,
                                      retry_attempt,
                                      out_precheck));
  }

#endif // __PROPFIRM_CONSISTENCY_AND_DRAWDOWN_CORE_MQH__
