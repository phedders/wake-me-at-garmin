import Toybox.Lang;

// Chooses how often to take a GPS fix while tracking.
//
// Far from the destination the watch sleeps between one-shot fixes; as the
// remaining distance shrinks the checks get closer together, and the last
// couple of kilometres run continuously so the alert cannot be missed.
module GpsPolicy {
    // Returns the delay in milliseconds before the next one-shot fix.
    // A result of 1000 means "switch to continuous tracking".
    function intervalFor(distance as Numeric?, range as Number) as Number {
        if (distance == null) {
            return 1000;
        }
        var d = distance.toNumber();
        if (d <= range * 2) {
            return 1000;
        }
        if (d <= range * 4) {
            return 5000;
        }
        if (d <= 1000) {
            return 10000;
        }
        if (d <= 2000) {
            return 15000;
        }
        if (d <= 5000) {
            return 30000;
        }
        if (d <= 10000) {
            return 60000;
        }
        if (d <= 20000) {
            return 120000;
        }
        return 300000;
    }
}
