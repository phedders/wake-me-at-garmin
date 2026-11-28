import Toybox.Lang;
using Toybox.Graphics as Gfx;
using Toybox.WatchUi as Ui;

// Scrolling list of saved stations, plus "Enter station code".
class StationPickerView extends Ui.View {
    var items as Array;
    var tracker;
    var index = 0;

    function initialize(items, tracker) {
        View.initialize();
        self.items = items;
        self.tracker = tracker;

        var current = tracker.config.destination;
        for (var i = 0; i < items.size(); i++) {
            var code = items[i]["code"];
            if (current != null && code != null && code.equals(current)) {
                index = i;
            }
        }
    }

    function move(delta as Number) as Void {
        index = (index + delta + items.size()) % items.size();
        Ui.requestUpdate();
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

    function onUpdate(dc as Gfx.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var big = w >= 320;

        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_BLACK);
        dc.clear();
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);

        var titleFont = Gfx.FONT_TINY;
        var rowFont = big ? Gfx.FONT_XTINY : Gfx.FONT_XTINY;
        var tiny = Gfx.FONT_XTINY;

        dc.drawText(w / 2, h * 10 / 100, titleFont, "Choose station", Gfx.TEXT_JUSTIFY_CENTER);

        var rowHeight = dc.getFontHeight(rowFont) + (big ? 14 : 8);
        var startY = h * 23 / 100;
        var footerY = h * 82 / 100;
        var maxRows = (footerY - startY) / rowHeight;
        if (maxRows < 1) {
            maxRows = 1;
        }
        var first = 0;
        if (index >= maxRows) {
            first = index - maxRows + 1;
        }
        if (first > items.size() - maxRows) {
            first = items.size() - maxRows;
        }
        if (first < 0) {
            first = 0;
        }

        var y = startY;
        for (var i = first; i < items.size() && i < first + maxRows; i++) {
            if (i == index) {
                dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
                dc.fillRectangle(0, y, w, rowHeight);
                dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_TRANSPARENT);
            } else {
                dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
            }
            var textY = y + (rowHeight - dc.getFontHeight(rowFont)) / 2;
            dc.drawText(w * 8 / 100, textY, rowFont,
                fitText(dc, items[i]["label"], rowFont, w * 80 / 100), Gfx.TEXT_JUSTIFY_LEFT);
            y += rowHeight;
        }

        dc.setColor(Gfx.COLOR_LT_GRAY, Gfx.COLOR_TRANSPARENT);
        dc.drawText(w / 2, footerY, tiny, "START: select   BACK", Gfx.TEXT_JUSTIFY_CENTER);
    }
}
