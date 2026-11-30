# MQL5 Programming for Traders – Source Codes from the Book. Part 1

- **Catégorie** : Experts
- **Auteur** : [MetaQuotes](https://www.mql5.com/en/users/metaquotes)
- **Publié** : 2023-12-15T14:06Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/45590
- **Fichiers** : `AccountMonitor.mqh`, `AppliedTo.mqh`, `ArrayUtils.mqh`, `AutoIndicator.mqh`, `AutoPtr.mqh`, `CalendarCache.mqh`, `CalendarDefines.mqh`, `CalendarFilter.mqh`, `CalendarFilterCached.mqh`, `ChartModeMonitor.mqh`, `ChartModeMonitorFull.mqh`, `ColorMix.mqh`, `Comments.mqh`, `ConverterT.mqh`, `CRC32.mqh`, `CustomOrder.mqh`, `CustomSymbolMonitor.mqh`, `CustomTrade.mqh`, `DateTime.mqh`, `DBSQLite.mqh`, `DealFilter.mqh`, `DealMonitor.mqh`, `Defines.mqh`, `EnumToArray.mqh`, `FileHandle.mqh`, `FileHolder.mqh`, `HTTPHeader.mqh`, `HTTPRequest.mqh`, `IndBufArray.mqh`, `IndCommon.mqh`, `IS.mqh`, `LibHoughTransform.mqh`, `LibRand.mqh`, `LotMarginExposure.mqh`, `MapArray.mqh`, `MarginProfitMeter.mqh`, `MatrixProcessor.mqh`, `MqlError.mqh`, `MqlParamBuilder.mqh`, `MqlParamStringer.mqh`, `MqlTradeSync.mqh`, `MultiSymbolMonitor.mqh`, `MultiTimer.mqh`, `ObjectMonitor.mqh`, `OptReader.mqh`, `OrderFilter.mqh`, `OrderMonitor.mqh`, `OutputStream.mqh`, `Periods.mqh`, `Permissions.mqh`, `PermutationGenerator.mqh`, `PNG.mqh`, `PositionFilter.mqh`, `PositionMonitor.mqh`, `PRTF.mqh`, `QuickSortStructT.mqh`, `QuickSortT.mqh`, `QuickSortTm.mqh`, `QuoteRefresh.mqh`, `Reservoir.mqh`, `RSquared.mqh`, `RTTI.mqh`, `SimpleArray.mqh`, `StringBenchmark.mqh`, `StringUtils.mqh`, `StructPrint.mqh`, `SymbolFilter.mqh`, `SymbolMonitor.mqh`, `Tableau.mqh`, `TickEnum.mqh`, `TickFilter.mqh`, `TickModel.mqh`, `Timing.mqh`, `toyjson.mqh`, `TplFile.mqh`, `TplFileFull.mqh`, `TradeBaseMonitor.mqh`, `TradeCache.mqh`, `TradeFilter.mqh`, `TradeGuard.mqh`, `TradeReport.mqh`, `TradeReportWriter.mqh`, `TradeRetcode.mqh`, `TradeState.mqh`, `TradeUtils.mqh`, `TrailingStop.mqh`, `Tuples.mqh`, `TypeName.mqh`, `Uninit.mqh`, `URL.mqh`, `Warnings.mqh`, `wsclient.mqh`, `wsframe.mqh`, `wsinterfaces.mqh`, `wsmessage.mqh`, `wsprotocol.mqh`, `wstools.mqh`, `wstransport.mqh`, `LibHoughTransform.mq5`, `LibRand.mq5`, `GoodTime0.mq5`, `GoodTime1.mq5`, `GoodTime2.mq5`, `Hello.mq5`, `HelloChart.mq5`, `HelloChartFunc.mq5`

> The first chapter of the book introduces the MQL5 language and development environment. One of the new features introduced in the MQL5 language compared to MQL4 (MetaTrader 4 language) is support for object-oriented programming (OOP), which makes it similar to C++.

## Description

### Part 1. Introduction to MQL5 and development environment

The first book part entitled ["Introduction to MQL5 and development environment"](/en/book/intro) describes the basics of the MQL5 languages and development environment.

One of the new features introduced in the MQL5 language compared to MQL4 (MetaTrader 4 language) is support for object-oriented programming (OOP), which makes it similar to C++. Although some OOP functions have already been transferred to MQL4 from MQL5, many users who are not familiar with programming may find OOP difficult.

The purpose of this book is to make this approach understandable and accessible. The book serves as a supplement to the MQL5 reference, covering all aspects of MQL5 programming and explaining all processes in detail. Developers can choose between object-oriented and procedural programming styles, as well as combine both.

![Editing, Compiling, and Running Programs](https://c.mql5.com/18/195/part-1__1.png "Editing, Compiling, and Running Programs")

Those who already have programming experience can skip the basics. C++ programmers will find it easier to master MQL5, but you should pay attention to language differences to avoid mistakes.

Using MQL5, you can create different types of programs, such as indicators for graphical display of data, Expert Advisors for trading automation, scripts for one-time actions, and services for background tasks.

A distinctive feature of MetaTrader 5 is the management of the entire trading system from the client terminal, in which MQL5 programs run and send trading commands to the trading server. MQL5 applications are not installed on the server.

Part 1 explains how to edit, compile, and run programs, as well as covers various data types, variables, expressions, arrays, debugging, and output.
