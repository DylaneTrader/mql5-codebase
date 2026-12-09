# Two Stochastic Custom Filling Alert

- **Catégorie** : Indicators
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2022-05-28T07:06Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/39523
- **Fichiers** : `Two_Stochastic_Custom_Filling_Alert.mq5`

> Two 'Main' lines from two iStochastic (Stochastic Oscillator, STO) indicators with filled areas between the lines. Line crossing notifications (Sound, Alert, mail, push)

## Description

### The idea of the indicator

Two iStochastic (Stochastic Oscillator, STO) indicators - 'Fast' and 'Slow' (more precisely, the 'Main' lines of these indicators) in one subwindow. Areas are filled between lines. The level settings are included in the input parameters - it can be useful when used in an Expert Advisor and when visualizing in a strategy tester. Added Notifications when crossing lines (Sound, Alert, mail, push)

```
input group             "Alerts"
input string               InpSoundName               = "alert.wav"; // Sound Name
input uchar                InpSoundRepetitions        = 3;           // Repetitions
input uchar                InpSoundPause              = 3;           // Pause, in seconds
input bool                 InpUseSound                = false;       // Use Sound
input bool                 InpUseAlert                = true;        // Use Alert
input bool                 InpUseMail                 = true;        // Use Send mail
input bool                 InpUseNotification         = true;        // Use Send notification
```

![Two Stochastic Custom Filling Alert](https://c.mql5.com/18/296/2022-05-28_08h00_58__1.png "Two Stochastic Custom Filling Alert")

Rice. 1. Two Stochastic Custom Filling Alert
