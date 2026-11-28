import Toybox.Lang;
using Toybox.Attention;

// Vibrate and/or beep. Devices without a speaker (e.g. vivoactive 4) simply
// ignore the tone.
module Alerts {
    function pattern() as Array {
        return [
            new Attention.VibeProfile(100, 350),
            new Attention.VibeProfile(0, 150),
            new Attention.VibeProfile(100, 350),
            new Attention.VibeProfile(0, 150),
            new Attention.VibeProfile(100, 500)
        ];
    }

    function fire(mode as String) as Void {
        if (mode.equals("vibrate") || mode.equals("both")) {
            try {
                Attention.vibrate(pattern());
            } catch (e) {
            }
        }
        if (mode.equals("tone") || mode.equals("both")) {
            try {
                Attention.playTone(Attention.TONE_ALARM);
            } catch (e) {
            }
        }
    }
}
