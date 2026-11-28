import Toybox.Lang;
using Toybox.Graphics as Gfx;
using Toybox.WatchUi as Ui;

// Three-letter CRS code entry that works on every button-only device.
class CodeEntryView extends Ui.View {
    const ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";

    var tracker;
    var letters as Array;
    var pos = 0;
    var error = null;

    function initialize(tracker) {
        View.initialize();
        self.tracker = tracker;
        letters = [0, 0, 0];
        var current = tracker.config.destination;
        if (current != null && current.length() == 3) {
            for (var i = 0; i < 3; i++) {
                var index = ALPHABET.find(current.substring(i, i + 1));
                if (index != null) {
                    letters[i] = index;
                }
            }
        }
    }

    function code() as String {
        var text = "";
        for (var i = 0; i < 3; i++) {
            text += ALPHABET.substring(letters[i], letters[i] + 1);
        }
        return text;
    }

    function shift(delta as Number) as Void {
        letters[pos] = (letters[pos] + delta + 26) % 26;
        error = null;
        Ui.requestUpdate();
    }

    function next() as Void {
        if (pos < 2) {
            pos += 1;
            error = null;
        }
        Ui.requestUpdate();
    }

    function previous() as Void {
        if (pos > 0) {
            pos -= 1;
            error = null;
        }
        Ui.requestUpdate();
    }

    function onUpdate(dc as Gfx.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var big = w >= 320;

        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_BLACK);
        dc.clear();
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);

        var titleFont = Gfx.FONT_TINY;
        var letterFont = big ? Gfx.FONT_LARGE : Gfx.FONT_MEDIUM;
        var tiny = Gfx.FONT_XTINY;

        dc.drawText(w / 2, h * 11 / 100, titleFont, "Station code", Gfx.TEXT_JUSTIFY_CENTER);

        var boxWidth = w * 18 / 100;
        var gap = w * 4 / 100;
        var total = boxWidth * 3 + gap * 2;
        var startX = (w - total) / 2;
        var boxY = h * 27 / 100;
        var boxHeight = boxWidth;

        for (var i = 0; i < 3; i++) {
            var x = startX + i * (boxWidth + gap);
            if (i == pos) {
                dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
                dc.fillRectangle(x, boxY, boxWidth, boxHeight);
                dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_TRANSPARENT);
            } else {
                dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
                dc.drawRectangle(x, boxY, boxWidth, boxHeight);
            }
            var letter = ALPHABET.substring(letters[i], letters[i] + 1);
            var textY = boxY + (boxHeight - dc.getFontHeight(letterFont)) / 2;
            dc.drawText(x + boxWidth / 2, textY, letterFont, letter, Gfx.TEXT_JUSTIFY_CENTER);
        }

        var preview = null;
        var record = Stations.lookup(code());
        if (record != null) {
            preview = record[0];
        }

        if (error != null) {
            dc.setColor(Gfx.COLOR_RED, Gfx.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 52 / 100, tiny, error, Gfx.TEXT_JUSTIFY_CENTER);
        } else if (preview != null) {
            dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 52 / 100, tiny, preview, Gfx.TEXT_JUSTIFY_CENTER);
        } else {
            dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 52 / 100, tiny, "Unknown code", Gfx.TEXT_JUSTIFY_CENTER);
        }

        dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 71 / 100, tiny, "UP/DOWN: letter", Gfx.TEXT_JUSTIFY_CENTER);
        dc.drawText(w / 2, h * 78 / 100, tiny, "START: next", Gfx.TEXT_JUSTIFY_CENTER);
        dc.drawText(w / 2, h * 86 / 100, tiny, "BACK: back", Gfx.TEXT_JUSTIFY_CENTER);
    }
}
