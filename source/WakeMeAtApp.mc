import Toybox.Lang;
using Toybox.Application as App;
using Toybox.WatchUi as Ui;

class WakeMeAtApp extends App.AppBase {
    var tracker;

    function initialize() {
        AppBase.initialize();
        tracker = new Tracker(new Config());
    }

    function getInitialView() {
        return [new WakeMeAtView(tracker), new WakeMeAtDelegate(tracker)];
    }

    function onSettingsChanged() as Void {
        tracker.onSettingsChanged();
    }

    function onStop(state as Dictionary?) as Void {
        tracker.shutdown();
    }
}
