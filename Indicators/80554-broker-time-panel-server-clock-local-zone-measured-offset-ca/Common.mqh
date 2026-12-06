//+------------------------------------------------------------------+
//|                                                       Common.mqh |
//|                                  Copyright 2026, chimaster (MQL5) |
//|                               https://www.mql5.com/en/users/chimaster |
//+------------------------------------------------------------------+
#property copyright "chimaster"
#property link      "https://www.mql5.com/en/users/chimaster"
#property version   "1.00"

//--- Brand prefix for all graphical objects and chart comments
#define BRAND_PREFIX       "chimaster_"
#define BRAND_NAME         "chimaster"
#define BRAND_URL          "https://www.mql5.com/en/users/chimaster"

//--- Session Enums
enum ENUM_ICT_SESSION
{
   SESSION_ASIA,          // Asian Range (00:00 - 08:00 GMT)
   SESSION_LONDON_KZ,     // London Open Killzone (06:00 - 09:00 GMT)
   SESSION_NY_KZ,         // New York Open Killzone (11:00 - 14:00 GMT)
   SESSION_LONDON_CLOSE,  // London Close Killzone (15:00 - 17:00 GMT)
   SESSION_CUSTOM         // Custom User Defined
};

//--- Risk Calculation Modes
enum ENUM_RISK_MODE
{
   RISK_PERCENT_BALANCE,  // Percentage of Balance (% Risk)
   RISK_PERCENT_EQUITY,   // Percentage of Equity (% Risk)
   RISK_FIXED_AMOUNT,     // Fixed Money Amount ($ Risk)
   RISK_FIXED_LOT         // Fixed Lot Size
};

//+------------------------------------------------------------------+
//| Helper Class: Common Utility Functions                           |
//+------------------------------------------------------------------+
class CCommonUtils
{
public:
   //--- Normalize volume according to symbol specification
   static double NormalizeLots(const string symbol, double volume)
   {
      double minLot  = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
      double maxLot  = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
      double stepLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);

      if(stepLot <= 0.0) return volume;

      // Round down to closest lot step
      double normalized = MathFloor(volume / stepLot) * stepLot;

      if(normalized < minLot) normalized = minLot;
      if(normalized > maxLot) normalized = maxLot;

      // The number of decimals comes from the symbol's own step, so a step
      // of 0.001 keeps three decimals instead of being rounded to whole lots
      int digits = VolumeStepDigits(stepLot);

      double result = NormalizeDouble(normalized, digits);

      // The broker's minimum volume is never rounded away: a symbol whose
      // minimum is 0.001 must not be handed a size of zero
      if(result < minLot) result = minLot;

      return result;
   }

   //--- Decimal places the symbol's volume step is written with
   //
   // Derived from the step itself, so every step is handled: 0.001 gives
   // three decimals, 0.01 gives two, 0.1 gives one and 1 gives none.
   static int VolumeStepDigits(const double stepLot)
   {
      if(stepLot <= 0.0) return(0);

      int digits = 0;
      double scaled = stepLot;
      while(digits < 8 && MathAbs(scaled - MathRound(scaled)) > 1e-12)
      {
         scaled *= 10.0;
         digits++;
      }
      return(digits);
   }

   //--- Normalize price to symbol digits and tick size
   static double NormalizePrice(const string symbol, double price)
   {
      double tickSize = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
      int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);

      if(tickSize > 0.0)
      {
         return NormalizeDouble(MathRound(price / tickSize) * tickSize, digits);
      }
      return NormalizeDouble(price, digits);
   }

   //--- Translate MQL5 trade result return codes to human readable text
   static string RetcodeDescription(const uint retcode)
   {
      switch(retcode)
      {
         case 10004: return "Requote";
         case 10006: return "Request rejected";
         case 10007: return "Request canceled by trader";
         case 10008: return "Order placed successfully";
         case 10009: return "Request executed successfully";
         case 10010: return "Request executed partially";
         case 10011: return "Request processing error";
         case 10012: return "Request timed out";
         case 10013: return "Invalid request";
         case 10014: return "Invalid volume";
         case 10015: return "Invalid price";
         case 10016: return "Invalid stops (SL/TP)";
         case 10017: return "Trade is disabled";
         case 10018: return "Market is closed";
         case 10019: return "Not enough money to complete request";
         case 10020: return "Prices changed";
         case 10021: return "No quotes to process request";
         case 10022: return "Invalid order expiration date";
         case 10023: return "Order state changed";
         case 10024: return "Too frequent requests";
         case 10025: return "No changes in request";
         case 10026: return "Autotrading disabled by client terminal";
         case 10027: return "Autotrading disabled by server";
         case 10028: return "Request locked for processing";
         case 10029: return "Order or position frozen";
         case 10030: return "Unsupported filling mode";
         case 10031: return "No connection with trade server";
         case 10032: return "Operation allowed only for live accounts";
         case 10033: return "Maximum allowed pending orders reached";
         case 10034: return "Volume limit reached for symbol";
         default:    return StringFormat("Unknown code (%u)", retcode);
      }
   }
};
//+------------------------------------------------------------------+
