import Toybox.Lang;
using Toybox.WatchUi as Ui;

class DevMenuDelegate extends Ui.BehaviorDelegate {
    var view;
    var tracker;

    function initialize(view, tracker) {
        BehaviorDelegate.initialize();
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
        if (tracker.stationName == null) {
            Ui.popView(Ui.SLIDE_DOWN);
            return true;
        }
        var lat = tracker.stationLat;
        var lon = tracker.stationLon;
        if (lat == null || lon == null) {
            return true;
        }
        switch (view.index) {
            case 0:
                tracker.setDevRoute("Approach", Dev.approachRoute(lat, lon, 3000, 90));
                break;
            case 1:
                tracker.setDevRoute("Pass 3 km", Dev.passRoute(lat, lon, 3000, 3000));
                break;
            case 2:
                tracker.setDevRoute("At station", Dev.atStationRoute(lat, lon));
                break;
            default:
                tracker.clearDevRoute();
                break;
        }
        Ui.popView(Ui.SLIDE_DOWN);
        return true;
    }

    function onBack() as Boolean {
        Ui.popView(Ui.SLIDE_DOWN);
        return true;
    }
}
