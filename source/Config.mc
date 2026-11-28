import Toybox.Lang;
using Toybox.Application as App;

// Reads the app settings that Garmin Connect sends to the watch.
class Config {
    const DEFAULT_RANGE = 500;
    const DEFAULT_ALERT = "both";
    const MAX_SAVED = 8;

    var destination;      // String (three-letter CRS code) or null
    var range;            // Number, metres
    var alertMode;        // "vibrate", "tone" or "both"
    var saved as Array;   // three-letter CRS codes
    var devMode as Boolean;

    function initialize() {
        destination = null;
        range = DEFAULT_RANGE;
        alertMode = DEFAULT_ALERT;
        saved = [];
        devMode = false;
        reload();
    }

    function reload() as Void {
        destination = cleanCode(property("destination"));
        range = parseRange(property("range"));
        alertMode = parseAlert(property("alert"));
        saved = parseSaved(property("stations"));
        devMode = parseBool(property("devMode"));
        if (devMode && saved.size() == 0) {
            // Dev builds seed the picker so it can be tested without typing
            // codes on the watch first.
            saved = ["CDS", "BFR", "LBG", "ECR"];
        }
    }

    function parseBool(value) as Boolean {
        if (value == null) {
            return false;
        }
        if (value == true) {
            return true;
        }
        return value.toString().toLower().equals("true") || value.toString().equals("1");
    }

    function property(key as String) {
        try {
            return App.Properties.getValue(key);
        } catch (e) {
            return null;
        }
    }

    function saveDestination(code as String) as Void {
        destination = code;
        try {
            App.Properties.setValue("destination", code);
        } catch (e) {
        }
    }

    // Accepts a shortcode with optional spaces, e.g. " cds ".
    function cleanCode(value) {
        if (value == null) {
            return null;
        }
        var text = value.toUpper();
        var out = "";
        for (var i = 0; i < text.length(); i++) {
            var c = text.substring(i, i + 1);
            if ("ABCDEFGHIJKLMNOPQRSTUVWXYZ".find(c) != null) {
                out += c;
            } else if (c.equals(" ") || c.equals("\t") || c.equals("\n") || c.equals("\r")) {
                // ignore padding
            } else {
                return null;
            }
        }
        if (out.length() == 3) {
            return out;
        }
        return null;
    }

    function parseRange(value) {
        var result = DEFAULT_RANGE;
        if (value != null) {
            var n = value.toString().toNumber();
            if (n != null && n >= 50 && n <= 5000) {
                result = n;
            }
        }
        return result;
    }

    function parseAlert(value) {
        if (value == null) {
            return DEFAULT_ALERT;
        }
        // The settings list stores 0 = vibrate, 1 = tone, 2 = both.
        var number = value.toString().toNumber();
        if (number == 0) {
            return "vibrate";
        }
        if (number == 1) {
            return "tone";
        }
        if (number == 2) {
            return "both";
        }
        var mode = value.toString();
        if (mode.equals("vibrate") || mode.equals("tone") || mode.equals("both")) {
            return mode;
        }
        return DEFAULT_ALERT;
    }

    // "CDS, BTN; VIC" -> ["CDS", "BTN", "VIC"]
    function parseSaved(value) {
        var result = [];
        if (value == null) {
            return result;
        }
        var text = value.toString();
        var token = "";
        for (var i = 0; i <= text.length(); i++) {
            var c = "";
            if (i < text.length()) {
                c = text.substring(i, i + 1);
            }
            if (i == text.length() || c.equals(",") || c.equals(";") || c.equals("\n") || c.equals(" ") || c.equals("\t")) {
                var code = cleanCode(token);
                if (code != null && !contains(result, code) && result.size() < MAX_SAVED) {
                    result.add(code);
                }
                token = "";
            } else {
                token += c;
            }
        }
        return result;
    }

    function contains(list as Array, code as String) as Boolean {
        for (var i = 0; i < list.size(); i++) {
            if (list[i].equals(code)) {
                return true;
            }
        }
        return false;
    }
}
