import Toybox.Lang;
using Toybox.Graphics as Gfx;
using Toybox.WatchUi as Ui;

// Main screen: destination, live distance and arm/alert state.
class WakeMeAtView extends Ui.View {
    var tracker;

    function initialize(tracker) {
        View.initialize();
        self.tracker = tracker;
    }

    function onShow() as Void {
        if (tracker.isIdle()) {
            tracker.resolveDestination();
        }
    }

    function fitText(dc, text as String, font, maxWidth as Number) as String {
        if (dc.getTextWidthInPixels(text, font) <= maxWidth) {
            return text;
        }
        var cut = text;
        while (cut.length() > 3 && dc.getTextWidthInPixels(cut + "...", font) > maxWidth) {
            cut = cut.substring(0, cut.length() - 1);
        }
        return cut + "...";
    }

    function centered(dc, y as Number, font, text as String) as Void {
        dc.drawText(dc.getWidth() / 2, y, font, text, Gfx.TEXT_JUSTIFY_CENTER);
    }


    function drawDistance(dc, cx as Number, y as Number, numberFont, unitFont) as Void {
        var text = Geo.formatDistance(tracker.distance);
        var number = text;
        var unit = "";
        var space = text.find(" ");
        if (space != null) {
            number = text.substring(0, space);
            unit = text.substring(space + 1, text.length());
        }
        var numberWidth = dc.getTextWidthInPixels(number, numberFont);
        var unitWidth = unit.length() > 0 ? dc.getTextWidthInPixels(unit, unitFont) : 0;
        var gap = unit.length() > 0 ? 10 : 0;
        var x = cx - (numberWidth + gap + unitWidth) / 2;
        dc.drawText(x, y, numberFont, number, Gfx.TEXT_JUSTIFY_LEFT);
        if (unit.length() > 0) {
            var unitY = y + (dc.getFontHeight(numberFont) - dc.getFontHeight(unitFont)) / 2 + 2;
            dc.drawText(x + numberWidth + gap, unitY, unitFont, unit, Gfx.TEXT_JUSTIFY_LEFT);
        }
    }

    function onUpdate(dc as Gfx.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var big = w >= 320;

        if (tracker.isAlerting()) {
            drawAlert(dc, w, h, big);
            return;
        }

        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_BLACK);
        dc.clear();
        // drawText fills its text box with the background colour, so the
        // background must stay transparent or solid glyphs cover the text.
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);

        var tiny = Gfx.FONT_XTINY;
        var small = Gfx.FONT_TINY;
        var medium = Gfx.FONT_SMALL;

        centered(dc, h * 9 / 100, tiny, "WAKE ME AT");

        if (tracker.stationName == null) {
            centered(dc, h * 34 / 100, medium, "No destination");
            if (tracker.error != null) {
                dc.setColor(Gfx.COLOR_RED, Gfx.COLOR_TRANSPARENT);
                centered(dc, h * 44 / 100, tiny, tracker.error);
                dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
            }
            centered(dc, h * 49 / 100, tiny, "Set a code in Garmin");
            centered(dc, h * 58 / 100, tiny, "Connect, or press UP.");
            dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
            centered(dc, h * 80 / 100, tiny, "UP: pick station");
            centered(dc, h * 87 / 100, tiny, "BACK: exit");
            return;
        }

        var nameFont = big ? Gfx.FONT_TINY : Gfx.FONT_SMALL;
        var nameY = h * 18 / 100;
        centered(dc, nameY, nameFont,
            fitText(dc, tracker.stationName, nameFont, w * 80 / 100));
        var codeY = nameY + dc.getFontHeight(nameFont) + 2;
        centered(dc, codeY, tiny, tracker.stationCode);

        var distanceFont = Gfx.FONT_NUMBER_MILD;
        if (tracker.distance == null) {
            distanceFont = medium;
        }
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
        drawDistance(dc, w / 2, h * 34 / 100, distanceFont, tiny);

        var info = "Alert at " + Geo.formatDistance(tracker.config.range);
        if (tracker.bearing != null && tracker.distance != null) {
            info += "  " + Geo.compassPoint(tracker.bearing);
        }
        centered(dc, h * 60 / 100, tiny, info);

        var status = "";
        if (tracker.isArmed()) {
            if (tracker.devRouteName != null) {
                status = "SIM: " + tracker.devRouteName;
            } else if (tracker.distance == null) {
                status = "Waiting for GPS...";
            } else if (tracker.accuracy != null && tracker.accuracy > 30) {
                status = "GPS +/-" + tracker.accuracy + " m";
            } else {
                status = "Tracking";
            }
        } else if (tracker.isArrived()) {
            status = "Arrived - START re-arms";
        } else {
            status = "START to arm";
        }
        centered(dc, h * 67 / 100, small, status);

        var hint = "UP: stations";
        var hint2 = null;
        if (tracker.isArmed()) {
            hint = "START: cancel";
        } else if (tracker.isArrived()) {
            hint = "START: re-arm";
        } else if (tracker.config.devMode) {
            hint2 = "DOWN: dev";
        }
        dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
        centered(dc, h * 80 / 100, tiny, hint);
        if (hint2 != null) {
            centered(dc, h * 88 / 100, tiny, hint2);
        }
    }

    function drawAlert(dc, w as Number, h as Number, big as Boolean) as Void {
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_WHITE);
        dc.clear();
        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_TRANSPARENT);

        var large = Gfx.FONT_LARGE;
        var medium = Gfx.FONT_SMALL;
        var tiny = Gfx.FONT_XTINY;

        centered(dc, h * 12 / 100, large, "WAKE UP");
        if (tracker.stationName != null) {
            centered(dc, h * 28 / 100, medium,
                fitText(dc, tracker.stationName, medium, w * 80 / 100));
            centered(dc, h * 38 / 100, tiny, tracker.stationCode);
        }
        drawDistance(dc, w / 2, h * 47 / 100, Gfx.FONT_NUMBER_MILD,
            big ? Gfx.FONT_TINY : Gfx.FONT_SMALL);
        centered(dc, h * 68 / 100, tiny, "Near your stop");
        centered(dc, h * 80 / 100, Gfx.FONT_TINY, "START to stop");
    }
}
