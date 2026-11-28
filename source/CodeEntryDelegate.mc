import Toybox.Lang;
using Toybox.WatchUi as Ui;

class CodeEntryDelegate extends Ui.BehaviorDelegate {
    var view;
    var tracker;

    function initialize(view, tracker) {
        BehaviorDelegate.initialize();
        self.view = view;
        self.tracker = tracker;
    }

    function onNextPage() as Boolean {
        view.shift(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        view.shift(-1);
        return true;
    }

    function onSelect() as Boolean {
        if (view.pos < 2) {
            view.next();
            return true;
        }
        var code = view.code();
        if (Stations.lookup(code) == null) {
            view.error = "No station with code " + code;
            Ui.requestUpdate();
            return true;
        }
        tracker.setDestination(code);
        // Pop the code entry, then the picker.
        Ui.popView(Ui.SLIDE_RIGHT);
        Ui.popView(Ui.SLIDE_RIGHT);
        return true;
    }

    function onBack() as Boolean {
        if (view.pos > 0) {
            view.previous();
            return true;
        }
        Ui.popView(Ui.SLIDE_RIGHT);
        return true;
    }
}
