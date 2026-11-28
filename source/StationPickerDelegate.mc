import Toybox.Lang;
using Toybox.WatchUi as Ui;

class StationPickerDelegate extends Ui.BehaviorDelegate {
    var items as Array;
    var view;
    var tracker;

    function initialize(items, view, tracker) {
        BehaviorDelegate.initialize();
        self.items = items;
        self.view = view;
        self.tracker = tracker;
    }

    function onNextPage() as Boolean {
        view.move(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        view.move(-1);
        return true;
    }

    function onSelect() as Boolean {
        var item = items[view.index];
        if (item["code"] == null) {
            var entry = new CodeEntryView(tracker);
            Ui.pushView(entry, new CodeEntryDelegate(entry, tracker), Ui.SLIDE_LEFT);
        } else {
            tracker.setDestination(item["code"]);
            Ui.popView(Ui.SLIDE_RIGHT);
        }
        return true;
    }

    function onBack() as Boolean {
        Ui.popView(Ui.SLIDE_RIGHT);
        return true;
    }
}
