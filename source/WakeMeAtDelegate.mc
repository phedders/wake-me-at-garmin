import Toybox.Lang;
using Toybox.WatchUi as Ui;

class WakeMeAtDelegate extends Ui.BehaviorDelegate {
    var tracker;

    function initialize(tracker) {
        BehaviorDelegate.initialize();
        self.tracker = tracker;
    }

    function onSelect() as Boolean {
        if (tracker.isAlerting()) {
            tracker.dismissAlert();
            return true;
        }
        if (tracker.isArmed()) {
            tracker.disarm();
            return true;
        }
        if (tracker.stationName == null) {
            openPicker();
            return true;
        }
        tracker.arm();
        return true;
    }

    function onBack() as Boolean {
        if (tracker.isAlerting()) {
            tracker.dismissAlert();
            return true;
        }
        if (tracker.isArmed()) {
            tracker.disarm();
            return true;
        }
        return false;
    }

    function onNextPage() as Boolean {
        return openPicker();
    }

    function onPreviousPage() as Boolean {
        if (tracker.config.devMode && tracker.stationName != null) {
            return openDevMenu();
        }
        return openPicker();
    }

    function onMenu() as Boolean {
        if (tracker.config.devMode && tracker.stationName != null) {
            return openDevMenu();
        }
        return openPicker();
    }

    function openDevMenu() as Boolean {
        if (tracker.isAlerting()) {
            return false;
        }
        var view = new DevMenuView(tracker);
        Ui.pushView(view, new DevMenuDelegate(view, tracker), Ui.SLIDE_UP);
        return true;
    }

    function openPicker() as Boolean {
        if (tracker.isArmed() || tracker.isAlerting()) {
            return false;
        }
        var items = [];
        for (var i = 0; i < tracker.config.saved.size(); i++) {
            var code = tracker.config.saved[i];
            var record = Stations.lookup(code);
            var label = record == null ? code + " (unknown)" : record[0] + " (" + code + ")";
            items.add({"code" => code, "label" => label});
        }
        items.add({"code" => null, "label" => "Enter station code"});

        var view = new StationPickerView(items, tracker);
        Ui.pushView(view, new StationPickerDelegate(items, view, tracker), Ui.SLIDE_LEFT);
        return true;
    }
}
