import Toybox.Lang;
using Toybox.Graphics as Gfx;
using Toybox.WatchUi as Ui;

// Developer menu: replay a seeded GPS route against the current destination.
class DevMenuView extends Ui.View {
    var tracker;
    var items as Array;
    var index = 0;

    function initialize(tracker) {
        View.initialize();
        self.tracker = tracker;
        if (tracker.stationName == null) {
            items = ["Set a destination first"];
        } else {
            items = [
                "Approach: 3 km to 90 m",
                "Pass 3 km to the side",
                "Jump to station",
                "Use real GPS"
            ];
        }
    }

    function move(delta as Number) as Void {
        index = (index + delta + items.size()) % items.size();
        Ui.requestUpdate();
    }

    function onUpdate(dc as Gfx.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var big = w >= 320;

        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_BLACK);
        dc.clear();
        dc.setColor(Gfx.COLOR_RED, Gfx.COLOR_TRANSPARENT);

        var titleFont = Gfx.FONT_TINY;
        var rowFont = Gfx.FONT_XTINY;
        var tiny = Gfx.FONT_XTINY;

        dc.drawText(w / 2, h * 10 / 100, titleFont, "Developer", Gfx.TEXT_JUSTIFY_CENTER);

        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_TRANSPARENT);
        var rowHeight = dc.getFontHeight(rowFont) + (big ? 24 : 16);
        var startY = h * 22 / 100;
        var y = startY;
        for (var i = 0; i < items.size(); i++) {
            if (i == index) {
                dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
                dc.fillRectangle(0, y, w, rowHeight);
                dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_TRANSPARENT);
            } else {
                dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
            }
            var textY = y + (rowHeight - dc.getFontHeight(rowFont)) / 2;
            dc.drawText(w / 2, textY, rowFont, items[i], Gfx.TEXT_JUSTIFY_CENTER);
            y += rowHeight;
        }

        if (tracker.devRouteName != null) {
            dc.setColor(Gfx.COLOR_RED, Gfx.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 74 / 100, tiny,
                "Active: " + tracker.devRouteName, Gfx.TEXT_JUSTIFY_CENTER);
        }

        dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 82 / 100, tiny, "START: run   BACK",
            Gfx.TEXT_JUSTIFY_CENTER);
    }
}
