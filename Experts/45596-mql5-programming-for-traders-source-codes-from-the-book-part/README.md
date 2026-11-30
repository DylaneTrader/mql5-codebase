# MQL5 Programming for Traders – Source Codes from the Book. Part 7

- **Catégorie** : Experts
- **Auteur** : [MetaQuotes](https://www.mql5.com/en/users/metaquotes)
- **Publié** : 2023-12-15T15:15Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/45596
- **Fichiers** : `BandOsMACustom.mq5`, `BandOsMACustomSignal.mq5`, `BandOsMAticks.mq5`, `CalendarTrading.mq5`, `CustomOrderSend.mq5`, `CustomTester.mq5`, `EqualVolumeBars.mq5`, `PseudoMarketBook.mq5`, `wschat.mq5`, `wsecho.mq5`, `wstradecopier.mq5`, `AccountMonitor.mqh`, `AppliedTo.mqh`, `ArrayUtils.mqh`, `AutoIndicator.mqh`, `AutoPtr.mqh`, `CalendarCache.mqh`, `CalendarDefines.mqh`, `CalendarFilter.mqh`, `CalendarFilterCached.mqh`, `ChartModeMonitor.mqh`, `ChartModeMonitorFull.mqh`, `ColorMix.mqh`, `Comments.mqh`, `ConverterT.mqh`, `CRC32.mqh`, `CustomOrder.mqh`, `CustomSymbolMonitor.mqh`, `CustomTrade.mqh`, `DateTime.mqh`, `DBSQLite.mqh`, `DealFilter.mqh`, `DealMonitor.mqh`, `Defines.mqh`, `EnumToArray.mqh`, `FileHandle.mqh`, `FileHolder.mqh`, `HTTPHeader.mqh`, `HTTPRequest.mqh`, `IndBufArray.mqh`, `IndCommon.mqh`, `IS.mqh`, `LibHoughTransform.mqh`, `LibRand.mqh`, `LotMarginExposure.mqh`, `MapArray.mqh`, `MarginProfitMeter.mqh`, `MatrixProcessor.mqh`, `MqlError.mqh`, `MqlParamBuilder.mqh`, `MqlParamStringer.mqh`, `MqlTradeSync.mqh`, `MultiSymbolMonitor.mqh`, `MultiTimer.mqh`, `ObjectMonitor.mqh`, `OptReader.mqh`, `OrderFilter.mqh`, `OrderMonitor.mqh`, `OutputStream.mqh`, `Periods.mqh`, `Permissions.mqh`, `PermutationGenerator.mqh`, `PNG.mqh`, `PositionFilter.mqh`, `PositionMonitor.mqh`, `PRTF.mqh`, `QuickSortStructT.mqh`, `QuickSortT.mqh`, `QuickSortTm.mqh`, `QuoteRefresh.mqh`, `Reservoir.mqh`, `RSquared.mqh`, `RTTI.mqh`, `SimpleArray.mqh`, `StringBenchmark.mqh`, `StringUtils.mqh`, `StructPrint.mqh`, `SymbolFilter.mqh`, `SymbolMonitor.mqh`, `Tableau.mqh`, `TickEnum.mqh`, `TickFilter.mqh`, `TickModel.mqh`, `Timing.mqh`, `toyjson.mqh`, `TplFile.mqh`, `TplFileFull.mqh`, `TradeBaseMonitor.mqh`, `TradeCache.mqh`, `TradeFilter.mqh`, `TradeGuard.mqh`, `TradeReport.mqh`, `TradeReportWriter.mqh`, `TradeRetcode.mqh`, `TradeState.mqh`, `TradeUtils.mqh`, `TrailingStop.mqh`, `Tuples.mqh`, `TypeName.mqh`, `Uninit.mqh`, `URL.mqh`, `Warnings.mqh`, `wsclient.mqh`, `wsframe.mqh`, `wsinterfaces.mqh`, `wsmessage.mqh`, `wsprotocol.mqh`, `wstools.mqh`, `wstransport.mqh`, `BmpOwner.mq5`, `BmpUser.mq5`, `CalendarMonitor.mq5`, `CalendarMonitorCached.mq5`, `CalendarRecordById.mq5`, `DeltaPrice.mq5`, `DeltaVolumeProfile.mq5`, `FaultyIndicator.mq5`, `KeyboardSpy.mq5`, `LibHoughChannel.mq5`, `MainIndicator.mq5`, `ShapesDrawing.mqh`, `SimpleDrawing.mq5`, `SimpleDrawing.mqh`, `EmbeddedIndicator.mq5`, `NonEmbeddedIndicator.mq5`, `LibHoughTransform.mq5`, `LibRand.mq5`, `ARGBbitmap.mq5`, `CalendarChangeBacktrace.mq5`, `CalendarChangeReader.mq5`, `CalendarCountries.mq5`, `CalendarEventKindsByCountry.mq5`, `CalendarEventKindsByCurrency.mq5`, `CalendarFilterPrint.mq5`, `CalendarForDates.mq5`, `CalendarStatsByEvent.mq5`, `CryptDecode.mq5`, `CryptEncode.mq5`, `CryptPNG.mq5`, `CustomSymbolCreateDelete.mq5`, `CustomSymbolFilterTicks.mq5`, `CustomSymbolProperties.mq5`, `CustomSymbolRandomRates.mq5`, `DBcreateTable.mq5`, `DBcreateTableFromStruct.mq5`, `DBfillTableFromStructArray.mq5`, `DBinit.mq5`, `DBmetaProgramming.mq5`, `DBquickStart.mq5`, `DBquickStartWithStruct.mq5`, `DBquotesImport.mq5`, `DBQuotesIntradayBackAndForward.mq5`, `DBQuotesIntradayLag.mq5`, `DBQuotesIntradayLagGroup.mq5`, `LibClipboard.mq5`, `LibRandTest.mq5`, `LibWindowTree.mq5`, `NetFtp.mq5`, `NetMail.mq5`, `NetNotification.mq5`, `Reservoir.mq5`, `ResourceFont.mq5`, `ResourceReadImage.mq5`, `ResourceShapesDraw.mq5`, `ResourceText.mq5`, `ResourceTextAnchOrientation.mq5`, `SocketConnect.mq5`, `SocketIsConnected.mq5`, `SocketReadWriteHTTP.mq5`, `SocketReadWriteHTTPS.mq5`, `WebRequestAuth.mq5`, `WebRequestCookie.mq5`, `WebRequestForm.mq5`, `WebRequestTest.mq5`, `CalendarChangeSaver.mq5`

> The final seventh part of the book discusses the advanced capabilities of the MQL5 API, which will be useful when developing programs for MetaTrader 5. These include custom financial symbols, built-in economic calendar events, and general-purpose technologies such as networking, databases, and cryptography.

## Description

### Part 7. Advanced MQL5 tools

["Part 7. Advanced MQL5 tools"](/en/book/advanced) of the "MQL5 Programming for Traders" book discusses the advanced capabilities of the MQL5 API, which will be useful when developing programs for MetaTrader 5. These include custom financial symbols, built-in economic calendar events, and general-purpose technologies such as networking, databases, and cryptography.

This part covers libraries – a special program type that provides ready-made APIs for connecting to other MQL programs. It also discusses the possibility of developing software packages and combining logically interconnected programs into projects.

Finally, this part presents integrations with other software environments, including Python.

![Advanced MQL5 tools](https://c.mql5.com/18/196/part-7__1.png "Advanced MQL5 tools")

We will start by studying resources which are files of any type that can be embedded in the program code. Resources may contain:

* Multimedia elements
* "Hard" settings from external programs
* Other MQL5 programs in compiled form

The MQL5 development environment allows the inclusion of application data arrays, images, sounds, and fonts in the source file, making the program a self-sufficient and convenient product for the end user.

Special attention will be given to graphic resources with raster images in BMP format: You will learn how to create, edit, and display them dynamically on the chart.

We will conclude the final part of the book by studying the OpenCL integration in MQL5. OpenCL is an open standard for parallel programming in multiprocessor systems, including graphics processors (GPUs) and central processing units (CPUs). It enables the acceleration of computationally intensive tasks provided that the algorithms can be parallelized. These may include training neural networks, Fourier transform, and solving systems of equations.

OpenCL utilization in MQL programs requires the presence of special drivers from the manufacturer and support for OpenCL version 1.1 and higher. The presence of a graphics card is not mandatory, as the central processor can also be used for parallel computing.
