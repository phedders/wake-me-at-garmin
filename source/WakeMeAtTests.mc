import Toybox.Lang;
import Toybox.Test;

class WakeMeAtTests {

    (:test)
    static function testLookup(logger as Test.Logger) as Boolean {
        var record = Stations.lookup("CDS");
        if (record == null) {
            logger.error("CDS not found");
            return false;
        }
        logger.debug("CDS -> " + record);
        var name = record[0] as String;
        var lat = record[1] as Numeric;
        var lon = record[2] as Numeric;
        if (!name.equals("Coulsdon South")) {
            logger.error("wrong name: " + name);
            return false;
        }
        if (lat < 51.31 || lat > 51.32) {
            logger.error("wrong latitude: " + lat);
            return false;
        }
        if (lon > -0.13 || lon < -0.14) {
            logger.error("wrong longitude: " + lon);
            return false;
        }
        if (Stations.lookup("cds") == null) {
            logger.error("lowercase lookup failed");
            return false;
        }
        if (Stations.lookup("ZZZ") != null) {
            logger.error("ZZZ should not exist");
            return false;
        }
        return true;
    }

    (:test)
    static function testDistance(logger as Test.Logger) as Boolean {
        var d = Geo.distance(51.30000, -0.13000, 51.31583, -0.13786);
        logger.debug("distance = " + d);
        if (d < 1800.0 || d > 1900.0) {
            return false;
        }
        var zero = Geo.distance(51.3, -0.1, 51.3, -0.1);
        return zero < 0.01;
    }

    (:test)
    static function testFormat(logger as Test.Logger) as Boolean {
        var cases = [
            [250, "250 m"],
            [500, "500 m"],
            [1000, "1.0 km"],
            [1843.0, "1.8 km"],
            [12345.0, "12.3 km"]
        ];
        for (var i = 0; i < cases.size(); i++) {
            var text = Geo.formatDistance(cases[i][0] as Numeric);
            logger.debug("format " + cases[i][0] + " = " + text);
            if (!text.equals(cases[i][1] as String)) {
                return false;
            }
        }
        return true;
    }

    (:test)
    static function testConfigParsing(logger as Test.Logger) as Boolean {
        var config = new Config();
        var cleaned = config.cleanCode(" cds ");
        if (cleaned == null) {
            logger.error("cleanCode returned null");
            return false;
        }
        if (!cleaned.equals("CDS")) {
            logger.error("cleanCode lowercase");
            return false;
        }
        if (config.cleanCode("CDSX") != null) {
            logger.error("cleanCode long code");
            return false;
        }
        if (config.cleanCode("C-D") != null) {
            logger.error("cleanCode punctuation");
            return false;
        }
        var saved = config.parseSaved("CDS, BTN;VIC\nWAT");
        logger.debug("saved = " + saved);
        if (saved.size() != 4) {
            return false;
        }
        var dupes = config.parseSaved("CDS,cds,CDS");
        return dupes.size() == 1;
    }

    (:test)
    static function testStateMachine(logger as Test.Logger) as Boolean {
        var config = new Config();
        config.destination = "CDS";
        config.range = 500;
        config.alertMode = "vibrate";
        var tracker = new Tracker(config);
        if (tracker.stationName == null) {
            logger.error("destination not resolved at start");
            return false;
        }
        if (!tracker.stationName.equals("Coulsdon South")) {
            logger.error("wrong station at start: " + tracker.stationName);
            return false;
        }
        if (!tracker.isIdle()) {
            return false;
        }
        tracker.triggerAlert();
        if (!tracker.isAlerting()) {
            logger.error("triggerAlert did not enter alerting");
            return false;
        }
        tracker.dismissAlert();
        if (!tracker.isArrived()) {
            logger.error("dismissAlert did not enter arrived");
            return false;
        }
        tracker.setDestination("BTN");
        if (tracker.stationName == null) {
            logger.error("BTN did not resolve");
            return false;
        }
        if (!tracker.stationName.equals("Brighton")) {
            logger.error("BTN resolved to: " + tracker.stationName);
            return false;
        }
        return true;
    }
    (:test)
    static function testAlertThreshold(logger as Test.Logger) as Boolean {
        var config = new Config();
        config.destination = "CDS";
        config.range = 500;
        config.alertMode = "vibrate";
        var tracker = new Tracker(config);

        tracker.arm();
        if (!tracker.isArmed()) {
            logger.error("arm failed");
            return false;
        }

        // About 460 m north of Coulsdon South: inside a 500 m range.
        tracker.handleFix(51.32000, -0.13786, 10);
        if (tracker.isAlerting()) {
            logger.error("alerted after a single fix");
            return false;
        }
        tracker.handleFix(51.32000, -0.13786, 10);
        if (!tracker.isAlerting()) {
            logger.error("did not alert after two fixes");
            return false;
        }
        tracker.dismissAlert();
        if (!tracker.isArrived()) {
            return false;
        }

        // Far away: no alert.
        tracker.arm();
        tracker.handleFix(51.50000, -0.13786, 10);
        tracker.handleFix(51.50000, -0.13786, 10);
        if (tracker.isAlerting()) {
            logger.error("alerted while far away");
            return false;
        }

        // Poor accuracy fixes are ignored for alerting.
        tracker.arm();
        tracker.handleFix(51.32000, -0.13786, 500);
        tracker.handleFix(51.32000, -0.13786, 500);
        if (tracker.isAlerting()) {
            logger.error("alerted on a poor-accuracy fix");
            return false;
        }
        tracker.shutdown();
        return true;
    }

    (:test)
    static function testDevRoutes(logger as Test.Logger) as Boolean {
        var lat = 51.31583;
        var lon = -0.13786;
        var approach = Dev.approachRoute(lat, lon, 3000, 90);
        logger.debug("approach points = " + approach.size());
        if (approach.size() < 3) {
            return false;
        }
        var previous = 100000.0;
        for (var i = 0; i < approach.size(); i++) {
            var d = Geo.distance(approach[i][0], approach[i][1], lat, lon);
            if (d > previous) {
                logger.error("approach is not monotonic at " + i);
                return false;
            }
            previous = d;
        }
        if (previous > 100.0) {
            logger.error("approach does not end near the station: " + previous);
            return false;
        }

        var pass = Dev.passRoute(lat, lon, 3000, 3000);
        logger.debug("pass points = " + pass.size());
        for (var i = 0; i < pass.size(); i++) {
            var d = Geo.distance(pass[i][0], pass[i][1], lat, lon);
            if (d < 2900.0) {
                logger.error("pass route gets too close: " + d);
                return false;
            }
        }

        var at = Dev.atStationRoute(lat, lon);
        if (at.size() != 2) {
            return false;
        }
        return Geo.distance(at[0][0], at[0][1], lat, lon) < 1.0;
    }

    (:test)
    static function testDevRouteAlerts(logger as Test.Logger) as Boolean {
        var config = new Config();
        config.destination = "CDS";
        config.range = 500;
        config.alertMode = "vibrate";
        config.devMode = true;
        var tracker = new Tracker(config);
        var lat = tracker.stationLat;
        var lon = tracker.stationLon;
        if (lat == null || lon == null) {
            return false;
        }
        var route = Dev.approachRoute(lat, lon, 3000, 90);
        tracker.arm();
        for (var i = 0; i < route.size(); i++) {
            tracker.handleFix(route[i][0], route[i][1], route[i][2]);
            if (tracker.isAlerting()) {
                logger.debug("alert fired after " + (i + 1) + " fixes");
                tracker.dismissAlert();
                tracker.shutdown();
                return true;
            }
        }
        logger.error("seeded approach did not trigger the alert");
        tracker.shutdown();
        return false;
    }

    (:test)
    static function testGpsPolicy(logger as Test.Logger) as Boolean {
        if (GpsPolicy.intervalFor(null, 500) != 1000) {
            return false;
        }
        if (GpsPolicy.intervalFor(300, 500) != 1000) {
            logger.error("near target should be continuous");
            return false;
        }
        if (GpsPolicy.intervalFor(1500, 500) != 5000) {
            logger.error("1500 m band");
            return false;
        }
        if (GpsPolicy.intervalFor(4000, 500) != 30000) {
            logger.error("4 km band");
            return false;
        }
        if (GpsPolicy.intervalFor(8000, 500) != 60000) {
            logger.error("8 km band");
            return false;
        }
        if (GpsPolicy.intervalFor(15000, 500) != 120000) {
            logger.error("15 km band");
            return false;
        }
        if (GpsPolicy.intervalFor(50000, 500) != 300000) {
            logger.error("far band");
            return false;
        }
        if (GpsPolicy.intervalFor(3000, 2000) != 1000) {
            logger.error("large range should be continuous sooner");
            return false;
        }

        // The interval must never get shorter as the distance grows.
        var previous = 0;
        for (var d = 0; d <= 60000; d += 250) {
            var value = GpsPolicy.intervalFor(d, 500);
            if (value < previous) {
                logger.error("not monotonic at " + d);
                return false;
            }
            previous = value;
        }
        return true;
    }

}
