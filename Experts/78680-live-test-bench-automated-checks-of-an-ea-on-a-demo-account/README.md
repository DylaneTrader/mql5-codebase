# Live Test Bench: automated checks of an EA on a demo account

- **Catégorie** : Experts
- **Auteur** : [Mohamed-amine Baddir](https://www.mql5.com/en/users/hitzeo)
- **Publié** : 2026-10-22T21:44Z
- **Mis à jour** : 2026-10-25T13:21Z
- **Source** : https://www.mql5.com/en/code/78680
- **Fichiers** : `LiveTestDriver.mq5`, `ExampleDailyLock.mq5`, `ExampleDailyLock_DemoTest.mq5`

> Automated checks of an Expert Advisor on a live demo chart (restart, second copy, server history, chart button) with a PASS/FAIL report.

## Description

The Strategy Tester cannot check what happens on a live chart: a terminal restart, Expert Advisors that start before the account is connected, a second copy of the same EA on another chart, the account history on the server, or a click on a chart button. This bench checks these automatically on a demo account and writes a PASS/FAIL report.

![Report of a real run: 26 checks passed in three phases](https://c.mql5.com/18/560/1_test_report.png "Picture 1. Report of a real run on a demo account")

#### Files

* **LiveTestDriver.mq5**: the test driver. It reads the phase (A, B or C) from MQL5\Files\LiveTestBench\phase.txt, runs the checks of that phase and closes the terminal with TerminalClose(). It refuses to run on anything but a demo account.
* **ExampleDailyLock.mq5**: the example EA under test, a daily loss lock that keeps its state in global variables, allows one copy per account (GlobalVariableSetOnCondition) and has an Unlock button.
* **ExampleDailyLock\_DemoTest.mq5**: a demo-only build of the example. It defines DEMO\_ONLY and includes the EA, so the source of the EA does not change.
* **run\_live\_test.ps1** (in the zip): a PowerShell launcher that writes a start-up configuration, starts the portable terminal for one phase and prints the report.

#### Phases

* **A**: start, one copy per account, the lock, how fast a locked EA closes a new position. Ends by closing the terminal.
* **B**: after the restart: the chart is restored from the profile, the saved state is identical, the lock is still enforced, the day-start balance is rebuilt from the history.
* **C**: a person clicks Unlock on the chart. Chart objects ignore posted mouse messages, so this step needs a real click; the driver shows an instruction and waits up to 10 minutes.

![The bench: driver, EA under test and launcher](https://c.mql5.com/18/560/2_test_bench.png "Picture 2. The test bench")

Phase C on the demo chart. The EA under test is locked after the daily loss (top left: day start 3489.93, daily loss 3.20 of 1.00, LOCKED), and the driver asks a person to click Unlock. In this run the click came after 146 seconds and the phase passed (last lines of the report above).

![Phase C on the demo chart](https://c.mql5.com/18/560/3_phase_c_unlock.png "Phase C on the demo chart")

#### How to use

1. Copy terminal64.exe to a new folder, start it with the /portable key and log in to a **demo** account with the password saved.
2. Put the three .mq5 files in MQL5\Experts\LiveTestBench of that terminal and compile them.
3. Close the terminal, then run: .\run\_live\_test.ps1 -Terminal "D:\MT5\_demo" -Phase A , then B, then C.

To test your own EA, add the demo-only check to its OnInit(), create a second file with #define DEMO\_ONLY and #include, and change EA\_NAME, EA\_PATH, the inputs written by Attach() and the checks in the driver.

A real run on a demo account passed 26 checks in three phases (picture 1). Phase C found a real bug in the first version of the example: after Unlock the EA locked again within the same second, because the loss of the day was still above the limit.
