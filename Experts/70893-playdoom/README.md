# PlayDOOM

- **Catégorie** : Experts
- **Auteur** : [Muhammad Minhas Qamar](https://www.mql5.com/en/users/ayantrader)
- **Publié** : 2026-03-22T20:44Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/70893
- **Fichiers** : `DoomEA.mq5`

> This Expert Allows You To Run and Play DOOM (The Game) on MetaTrader5! It's A Take On The Infamous "Can It Run Doom?" Challenge.

## Description

This Expert Advisor runs the original DOOM (1993) inside MetaTrader 5's chart window. The game renders directly onto the chart using [ObjectCreate](/en/docs/objects/objectcreate) with a bitmap label and [ResourceCreate](/en/docs/resources/resourcecreate), while keyboard input is captured via [OnChartEvent](/en/docs/chart_operations/chartevent) and forwarded to the DOOM engine running inside a custom DLL.

**IMPORTANT — Read Before Use:** The DoomEA.mq5 file alone will NOT run the game. You **must** download the **MQL5.zip** file attached to this publication. This zip contains the precompiled DLL (doomlib.dll), the DOOM shareware WAD file (doom1.wad), the full DLL source code, and build instructions. Without these files properly deployed, the EA will fail to initialize.

![](https://c.mql5.com/18/178/4276147997142.png)

### How It Works

The project has two components. The first is a Windows DLL that wraps the [PureDOOM](https://github.com/Daivuk/PureDOOM "https://github.com/Daivuk/PureDOOM") engine — a single-header, zero-dependency, pure C source port of DOOM designed to run on any platform. The DLL runs the game loop on a background thread, maintains a double-buffered framebuffer, and exposes simple exported functions for initialization, framebuffer retrieval, and key input. The second component is the MQL5 Expert Advisor, which calls the DLL every ~33ms via [EventSetMillisecondTimer](/en/docs/eventfunctions/ontimer), copies the DOOM framebuffer (320x200 ARGB pixels) into a bitmap resource on the chart, and forwards keyboard events from the chart to the engine.

Since MQL5 does not provide CHARTEVENT\_KEYUP events, key releases are detected by polling **GetAsyncKeyState** from user32.dll on each timer tick — a well-known workaround in the MQL5 community. The game runs at a smooth ~30 FPS, which matches DOOM's original 35hz tick rate closely.

### Setup Instructions

Follow these steps carefully to get DOOM running on your chart:

1. **Download MQL5.zip** from the files attached to this publication.
2. Extract the zip. Inside you will find: **Libraries\doomlib.dll**, **Experts**\**Doom\doom1.wad** and the "For Devs" source code folder. **Ignore this folder** if you are **not** a developer.
3. Copy **doomlib.dll** to your terminal's **MQL5\Libraries\** folder.
4. Create a folder called **Doom** inside **MQL5\Experts\** and copy **doom1.wad** into it.
5. Compile **DoomEA.mq5** in MetaEditor.
6. Attach the EA to any chart. In the EA settings dialog, check **"Allow DLL imports"**.
7. The DOOM title screen should appear on the chart. Press Enter to start a new game.

**DLL Imports Required:** This EA requires DLL imports to be enabled. The DLL is open source — full C source code and CMakeLists.txt build configuration are included in MQL5.zip so you can inspect and compile the DLL yourself if you prefer not to use the precompiled binary. Building requires CMake and a C compiler (Visual Studio or MinGW).

### Controls

| Key | Action |
| --- | --- |
| W | Move forward |
| S | Move backward |
| A | Strafe left |
| D | Strafe right |
| Left / Right Arrow | Turn |
| Ctrl | Fire weapon |
| E | Open doors / Use |
| Shift | Run |
| 1-7 | Select weapon |
| Tab | Automap |
| Escape | Menu |
| Enter | Confirm / Menu select |

### Technical Details

* **Engine:** PureDOOM — a single-header C port of the original DOOM source code (id Software, 1993). No external dependencies.
* **Rendering:** The DLL provides a 320x200 ARGB framebuffer each frame. The EA writes it to a chart bitmap object via ResourceCreate with COLOR\_FORMAT\_ARGB\_NORMALIZE.
* **Threading:** The DOOM game loop runs on a dedicated background thread inside the DLL. Double buffering with CRITICAL\_SECTION synchronization ensures the EA can safely read the framebuffer at any time.
* **Input:** Keyboard events are captured in OnChartEvent (key-down) and polled via GetAsyncKeyState from user32.dll (key-up). A ring buffer inside the DLL queues input events for the game thread.
* **Game data:** Uses doom1.wad, the freely distributable shareware version (Episode 1: Knee-Deep in the Dead, 9 levels).

### Files

**Reminder:** You MUST download **MQL5.zip** below. The EA requires doomlib.dll in your Libraries folder and doom1.wad in your Experts\Doom folder. Without these, the EA will not function. The full DLL source code is included for transparency.

| File name | Description |
| --- | --- |
| **MQL5.zip** | **REQUIRED.** Contains doomlib.dll, doom1.wad, and full DLL source code (doomlib.c, PureDOOM.h, CMakeLists.txt) |
| DoomEA.mq5 | The Expert Advisor source code + Instructions. Handles rendering, input, and DLL communication. Will **not** function without the files from MQL5.zip. |
