//+------------------------------------------------------------------+
//|                                       MarginExposureAnalyzer.mqh |
//|                                  Copyright 2026, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property strict

//+------------------------------------------------------------------+
//| Structure to hold per-currency net exposure                      |
//+------------------------------------------------------------------+
struct SCurrencyExposure
  {
   string            currency;
   double            long_lots;
   double            short_lots;
   double            net_lots;
   double            net_contract_value;
  };

//+------------------------------------------------------------------+
//| Structure to hold hedge simulation results                       |
//+------------------------------------------------------------------+
struct SHedgeSimResult
  {
   string            symbol;
   double            sim_volume;
   bool              is_hedged_pair;
   double            hedge_margin_per_lot;
   bool              use_larger_leg;
   double            current_margin;
   double            projected_margin;
   double            margin_delta;
   double            projected_free_margin;
   double            projected_margin_level;
   double            stop_out_buffer_money;
  };

//+------------------------------------------------------------------+
//| Core class for Net Currency Exposure & Hedged Margin Analysis    |
//+------------------------------------------------------------------+
class CMarginExposureAnalyzer
  {
private:
   SCurrencyExposure m_exposures[];

   int               FindOrAddCurrency(const string curr)
     {
      int total = ArraySize(m_exposures);
      for(int i = 0; i < total; i++)
        {
         if(m_exposures[i].currency == curr)
            return(i);
        }
      ArrayResize(m_exposures, total + 1);
      m_exposures[total].currency           = curr;
      m_exposures[total].long_lots          = 0.0;
      m_exposures[total].short_lots         = 0.0;
      m_exposures[total].net_lots           = 0.0;
      m_exposures[total].net_contract_value = 0.0;
      return(total);
     }

   bool              ExtractCurrencies(const string symbol, string &base_curr, string &profit_curr)
     {
      base_curr   = SymbolInfoString(symbol, SYMBOL_CURRENCY_BASE);
      profit_curr = SymbolInfoString(symbol, SYMBOL_CURRENCY_PROFIT);

      if(StringLen(base_curr) == 0)
        {
         if(StringLen(symbol) >= 6)
            base_curr = StringSubstr(symbol, 0, 3);
         else
            base_curr = symbol;
        }

      if(StringLen(profit_curr) == 0)
         profit_curr = AccountInfoString(ACCOUNT_CURRENCY);

      return(true);
     }

   double            CalculateSafeMargin(const string symbol,
                                         const ENUM_ORDER_TYPE order_type,
                                         const double volume,
                                         const double price)
     {
      double margin = 0.0;
      if(OrderCalcMargin(order_type, symbol, volume, price, margin) && margin > 0.0)
         return(margin);

      //--- Fallback formula for instruments where OrderCalcMargin returns 0/false
      double contract_size = SymbolInfoDouble(symbol, SYMBOL_TRADE_CONTRACT_SIZE);
      if(contract_size <= 0.0)
         contract_size = 1.0;

      double init_rate = 0.0, maint_rate = 0.0;
      SymbolInfoMarginRate(symbol, order_type, init_rate, maint_rate);

      long leverage = AccountInfoInteger(ACCOUNT_LEVERAGE);
      if(leverage <= 0)
         leverage = 100;

      long calc_mode = SymbolInfoInteger(symbol, SYMBOL_TRADE_CALC_MODE);
      if(calc_mode == SYMBOL_CALC_MODE_FOREX || calc_mode == SYMBOL_CALC_MODE_FOREX_NO_LEVERAGE)
        {
         double lev = (calc_mode == SYMBOL_CALC_MODE_FOREX_NO_LEVERAGE) ? 1.0 : (double)leverage;
         margin = (volume * contract_size) / lev;
        }
      else
        {
         double rate = (init_rate > 0.0) ? init_rate : (1.0 / (double)leverage);
         margin = volume * contract_size * price * rate;
        }

      return(margin);
     }

public:
                     CMarginExposureAnalyzer(void) { ArrayResize(m_exposures, 0); }
                    ~CMarginExposureAnalyzer(void) { ArrayFree(m_exposures); }

   int               AnalyzeOpenPositions(void)
     {
      ArrayResize(m_exposures, 0);
      int pos_total = PositionsTotal();

      for(int i = 0; i < pos_total; i++)
        {
         ulong ticket = PositionGetTicket(i);
         if(ticket == 0)
            continue;

         string symbol = PositionGetString(POSITION_SYMBOL);
         double volume = PositionGetDouble(POSITION_VOLUME);
         long   ptype  = PositionGetInteger(POSITION_TYPE);
         double price  = PositionGetDouble(POSITION_PRICE_CURRENT);

         string base_curr = "", profit_curr = "";
         if(!ExtractCurrencies(symbol, base_curr, profit_curr))
            continue;

         double contract_size = SymbolInfoDouble(symbol, SYMBOL_TRADE_CONTRACT_SIZE);
         if(contract_size <= 0.0)
            contract_size = 1.0;

         int idx_base   = FindOrAddCurrency(base_curr);
         int idx_profit = FindOrAddCurrency(profit_curr);

         if(ptype == POSITION_TYPE_BUY)
           {
            m_exposures[idx_base].long_lots            += volume;
            m_exposures[idx_base].net_lots             += volume;
            m_exposures[idx_base].net_contract_value   += volume * contract_size;

            if(base_curr != profit_curr)
              {
               m_exposures[idx_profit].short_lots          += volume;
               m_exposures[idx_profit].net_lots            -= volume;
               m_exposures[idx_profit].net_contract_value  -= volume * contract_size * price;
              }
           }
         else if(ptype == POSITION_TYPE_SELL)
           {
            m_exposures[idx_base].short_lots           += volume;
            m_exposures[idx_base].net_lots             -= volume;
            m_exposures[idx_base].net_contract_value   -= volume * contract_size;

            if(base_curr != profit_curr)
              {
               m_exposures[idx_profit].long_lots           += volume;
               m_exposures[idx_profit].net_lots            += volume;
               m_exposures[idx_profit].net_contract_value  += volume * contract_size * price;
              }
           }
        }

      return(ArraySize(m_exposures));
     }

   int               GetCurrencyCount(void) const { return(ArraySize(m_exposures)); }

   bool              GetCurrencyExposure(const int index, SCurrencyExposure &out_data) const
     {
      if(index < 0 || index >= ArraySize(m_exposures))
         return(false);
      out_data = m_exposures[index];
      return(true);
     }

   bool              SimulateOrderMargin(const string symbol,
                                         const ENUM_ORDER_TYPE order_type,
                                         const double volume,
                                         SHedgeSimResult &sim_out)
     {
      if(volume <= 0.0)
         return(false);

      double price = (order_type == ORDER_TYPE_BUY) ?
                     SymbolInfoDouble(symbol, SYMBOL_ASK) :
                     SymbolInfoDouble(symbol, SYMBOL_BID);
      if(price <= 0.0)
         price = iClose(symbol, PERIOD_CURRENT, 0);
      if(price <= 0.0)
         return(false);

      double standalone_margin = CalculateSafeMargin(symbol, order_type, volume, price);
      if(standalone_margin <= 0.0)
         return(false);

      double existing_buy_vol  = 0.0;
      double existing_sell_vol = 0.0;
      int pos_total = PositionsTotal();

      for(int i = 0; i < pos_total; i++)
        {
         if(PositionGetTicket(i) == 0)
            continue;
         if(PositionGetString(POSITION_SYMBOL) != symbol)
            continue;

         long ptype = PositionGetInteger(POSITION_TYPE);
         double vol = PositionGetDouble(POSITION_VOLUME);
         if(ptype == POSITION_TYPE_BUY)
            existing_buy_vol += vol;
         else if(ptype == POSITION_TYPE_SELL)
            existing_sell_vol += vol;
        }

      double hedge_margin_spec = SymbolInfoDouble(symbol, SYMBOL_MARGIN_HEDGED);
      bool   use_larger_leg    = (bool)SymbolInfoInteger(symbol, SYMBOL_MARGIN_HEDGED_USE_LEG);
      double contract_size     = SymbolInfoDouble(symbol, SYMBOL_TRADE_CONTRACT_SIZE);

      double unit_margin = standalone_margin / volume;
      double hedge_unit_margin = 0.0;
      if(contract_size > 0.0 && hedge_margin_spec > 0.0)
         hedge_unit_margin = (hedge_margin_spec / contract_size) * unit_margin;

      double old_matched   = MathMin(existing_buy_vol, existing_sell_vol);
      double old_unmatched = MathAbs(existing_buy_vol - existing_sell_vol);

      double new_buy_vol  = existing_buy_vol  + ((order_type == ORDER_TYPE_BUY)  ? volume : 0.0);
      double new_sell_vol = existing_sell_vol + ((order_type == ORDER_TYPE_SELL) ? volume : 0.0);

      double new_matched   = MathMin(new_buy_vol, new_sell_vol);
      double new_unmatched = MathAbs(new_buy_vol - new_sell_vol);

      double old_sym_margin = 0.0;
      double new_sym_margin = 0.0;

      if(use_larger_leg)
        {
         old_sym_margin = MathMax(existing_buy_vol, existing_sell_vol) * unit_margin;
         new_sym_margin = MathMax(new_buy_vol, new_sell_vol) * unit_margin;
        }
      else
        {
         old_sym_margin = (old_unmatched * unit_margin) + (old_matched * 2.0 * hedge_unit_margin);
         new_sym_margin = (new_unmatched * unit_margin) + (new_matched * 2.0 * hedge_unit_margin);
        }

      double margin_delta   = new_sym_margin - old_sym_margin;
      double current_margin = AccountInfoDouble(ACCOUNT_MARGIN);
      double equity         = AccountInfoDouble(ACCOUNT_EQUITY);
      double stop_out_level = AccountInfoDouble(ACCOUNT_MARGIN_SO_SO);
      long   so_mode        = AccountInfoInteger(ACCOUNT_MARGIN_SO_MODE);

      double projected_margin = MathMax(0.0, current_margin + margin_delta);
      double projected_free   = equity - projected_margin;
      double projected_level  = (projected_margin > 0.0) ? (equity / projected_margin) * 100.0 : 0.0;

      double stop_out_money = 0.0;
      if(so_mode == ACCOUNT_STOPOUT_MODE_PERCENT && projected_margin > 0.0)
         stop_out_money = equity - (projected_margin * (stop_out_level / 100.0));
      else
         stop_out_money = equity - stop_out_level;

      sim_out.symbol                 = symbol;
      sim_out.sim_volume             = volume;
      sim_out.is_hedged_pair         = (new_matched > old_matched);
      sim_out.hedge_margin_per_lot   = hedge_unit_margin;
      sim_out.use_larger_leg         = use_larger_leg;
      sim_out.current_margin         = current_margin;
      sim_out.projected_margin       = projected_margin;
      sim_out.margin_delta           = margin_delta;
      sim_out.projected_free_margin  = projected_free;
      sim_out.projected_margin_level = projected_level;
      sim_out.stop_out_buffer_money  = stop_out_money;

      return(true);
     }

   void              PrintDiagnosticReport(const SHedgeSimResult &sim_buy, const SHedgeSimResult &sim_sell) const
     {
      Print("=== Margin & Net Currency Exposure Diagnostic Report ===");
      PrintFormat("Account Equity: %.2f %s | Used Margin: %.2f | Free Margin: %.2f | Margin Level: %.2f%%",
                  AccountInfoDouble(ACCOUNT_EQUITY),
                  AccountInfoString(ACCOUNT_CURRENCY),
                  AccountInfoDouble(ACCOUNT_MARGIN),
                  AccountInfoDouble(ACCOUNT_MARGIN_FREE),
                  AccountInfoDouble(ACCOUNT_MARGIN_LEVEL));

      int count = ArraySize(m_exposures);
      if(count == 0)
        {
         Print("Open Positions: None (Zero active currency exposure).");
        }
      else
        {
         for(int i = 0; i < count; i++)
           {
            PrintFormat("Currency [%s] -> Long: %.2f lots | Short: %.2f lots | Net: %+.2f lots",
                        m_exposures[i].currency,
                        m_exposures[i].long_lots,
                        m_exposures[i].short_lots,
                        m_exposures[i].net_lots);
           }
        }

      PrintFormat("Simulation [%s %.2f lots BUY] -> Margin Delta: %+.2f | New Margin: %.2f | New Level: %.2f%% | Buffer to Stop-Out: %.2f",
                  sim_buy.symbol, sim_buy.sim_volume, sim_buy.margin_delta,
                  sim_buy.projected_margin, sim_buy.projected_margin_level, sim_buy.stop_out_buffer_money);

      PrintFormat("Simulation [%s %.2f lots SELL] -> Margin Delta: %+.2f | New Margin: %.2f | New Level: %.2f%% | Buffer to Stop-Out: %.2f",
                  sim_sell.symbol, sim_sell.sim_volume, sim_sell.margin_delta,
                  sim_sell.projected_margin, sim_sell.projected_margin_level, sim_sell.stop_out_buffer_money);
     }
  };
//+------------------------------------------------------------------+