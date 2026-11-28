import Toybox.Lang;
using Toybox.Position;
using Toybox.Timer;
using Toybox.WatchUi as Ui;

// Owns the destination, the GPS session and the alert state machine.
class Tracker {
    const STATE_IDLE = 0;
    const STATE_ARMED = 1;
    const STATE_ALERTING = 2;
    const STATE_ARRIVED = 3;

    var config;
    var state = STATE_IDLE;
    var stationCode = null;
    var stationName = null;
    var stationLat = null;
    var stationLon = null;
    var distance = null;
    var accuracy = null;
    var bearing = null;
    var error = null;
    var gpsActive = false;
    var insideCount = 0;
    var repeatTimer = null;
    var devPoints = null;
    var devRouteName = null;
    var sim = null;
    var checkTimer = null;
    var fixTimer = null;
    var continuous = false;

    function initialize(config) {
        self.config = config;
        resolveDestination();
    }

    function resolveDestination() as Boolean {
        stationCode = config.destination;
        stationName = null;
        stationLat = null;
        stationLon = null;
        distance = null;
        bearing = null;
        accuracy = null;
        error = null;
        if (stationCode == null) {
            return false;
        }
        var record = Stations.lookup(stationCode);
        if (record == null) {
            error = "Unknown code " + stationCode;
            return false;
        }
        stationName = record[0];
        stationLat = record[1];
        stationLon = record[2];
        return true;
    }

    function setDestination(code as String) as Void {
        config.saveDestination(code);
        resolveDestination();
        devPoints = null;
        devRouteName = null;
        insideCount = 0;
        if (state == STATE_ARRIVED) {
            state = STATE_IDLE;
        }
        Ui.requestUpdate();
    }

    function isIdle() as Boolean {
        return state == STATE_IDLE;
    }

    function isAlerting() as Boolean {
        return state == STATE_ALERTING;
    }

    function isArmed() as Boolean {
        return state == STATE_ARMED;
    }

    function isArrived() as Boolean {
        return state == STATE_ARRIVED;
    }

    function arm() as Boolean {
        if (!resolveDestination()) {
            Ui.requestUpdate();
            return false;
        }
        state = STATE_ARMED;
        insideCount = 0;
        distance = null;
        bearing = null;
        accuracy = null;
        startGps();
        Ui.requestUpdate();
        return true;
    }

    function disarm() as Void {
        stopAlerts();
        state = STATE_IDLE;
        stopGps();
        Ui.requestUpdate();
    }

    function dismissAlert() as Void {
        stopAlerts();
        state = STATE_ARRIVED;
        stopGps();
        Ui.requestUpdate();
    }

    function setDevRoute(name as String, route as Array) as Void {
        if (state == STATE_ALERTING) {
            dismissAlert();
        }
        devRouteName = name;
        devPoints = route;
        insideCount = 0;
        if (isArmed()) {
            stopGps();
            startGps();
        } else {
            arm();
        }
        Ui.requestUpdate();
    }

    function clearDevRoute() as Void {
        devRouteName = null;
        devPoints = null;
        if (isArmed()) {
            stopGps();
            startGps();
        } else {
            stopGps();
        }
        Ui.requestUpdate();
    }

    function onSettingsChanged() as Void {
        config.reload();
        if (state == STATE_IDLE || state == STATE_ARRIVED) {
            state = STATE_IDLE;
            resolveDestination();
        } else if (state == STATE_ARMED && gpsActive && !continuous) {
            // A new alert range may mean we should check sooner.
            scheduleNext(distance);
        }
        Ui.requestUpdate();
    }

    function shutdown() as Void {
        stopAlerts();
        stopGps();
    }

    function onPosition(info as Position.Info) as Void {
        if (!gpsActive) {
            return;
        }
        if (info == null || info.position == null) {
            return;
        }
        stopTimer(fixTimer);
        fixTimer = null;

        var degrees = info.position.toDegrees();
        handleFix(degrees[0], degrees[1], info.accuracy);

        if (!gpsActive) {
            return;
        }
        if (state == STATE_ALERTING) {
            enableContinuous();
        } else if (state == STATE_ARMED) {
            scheduleNext(distance);
        }
    }

    // Separated from the Position callback so it can be unit tested.
    function handleFix(lat as Numeric, lon as Numeric, acc as Numeric?) as Void {
        accuracy = acc;
        if (stationLat == null) {
            return;
        }
        distance = Geo.distance(lat, lon, stationLat, stationLon);
        bearing = Geo.bearing(lat, lon, stationLat, stationLon);

        var goodFix = accuracy == null || accuracy <= 100;
        if (state == STATE_ARMED && goodFix) {
            if (distance <= config.range) {
                // Two fixes in a row, so a single stray fix cannot wake you.
                insideCount += 1;
                if (insideCount >= 2) {
                    triggerAlert();
                }
            } else {
                insideCount = 0;
            }
        }
        Ui.requestUpdate();
    }

    function triggerAlert() as Void {
        if (state == STATE_ALERTING) {
            return;
        }
        state = STATE_ALERTING;
        enableContinuous();
        Alerts.fire(config.alertMode);
        repeatTimer = new Timer.Timer();
        repeatTimer.start(method(:onAlertRepeat), 15000, true);
        Ui.requestUpdate();
    }

    function onAlertRepeat() as Void {
        if (state == STATE_ALERTING) {
            Alerts.fire(config.alertMode);
            Ui.requestUpdate();
        }
    }

    function stopAlerts() as Void {
        if (repeatTimer != null) {
            try {
                repeatTimer.stop();
            } catch (e) {
            }
            repeatTimer = null;
        }
    }

    function startGps() as Void {
        if (gpsActive) {
            return;
        }
        if (config.devMode && devPoints != null) {
            gpsActive = true;
            sim = new SimulatedGps(self);
            sim.start(devPoints);
            return;
        }
        gpsActive = true;
        continuous = false;
        requestFix();
    }

    // Ask for a single fix. The GPS is off between fixes while far from the
    // destination, which is much cheaper than continuous tracking.
    function requestFix() as Void {
        if (!gpsActive || continuous) {
            return;
        }
        stopTimer(checkTimer);
        checkTimer = null;
        startFixWatchdog();
        try {
            Position.enableLocationEvents(Position.LOCATION_ONE_SHOT, method(:onPosition));
        } catch (e) {
            error = "GPS unavailable";
        }
    }

    function startFixWatchdog() as Void {
        stopTimer(fixTimer);
        fixTimer = new Timer.Timer();
        fixTimer.start(method(:onFixTimeout), 30000, false);
    }

    function onFixTimeout() as Void {
        fixTimer = null;
        if (gpsActive && !continuous) {
            requestFix();
        }
    }

    function scheduleNext(d as Numeric?) as Void {
        if (!gpsActive || continuous) {
            return;
        }
        var interval = GpsPolicy.intervalFor(d, config.range);
        if (interval <= 1000) {
            enableContinuous();
            return;
        }
        stopTimer(checkTimer);
        checkTimer = new Timer.Timer();
        checkTimer.start(method(:requestFix), interval, false);
    }

    function enableContinuous() as Void {
        if (!gpsActive || continuous || sim != null) {
            return;
        }
        continuous = true;
        stopTimer(checkTimer);
        checkTimer = null;
        stopTimer(fixTimer);
        fixTimer = null;
        try {
            Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:onPosition));
        } catch (e) {
            error = "GPS unavailable";
        }
    }

    function stopTimer(t as Timer.Timer?) as Void {
        if (t != null) {
            try {
                t.stop();
            } catch (e) {
            }
        }
    }

    function stopGps() as Void {
        if (sim != null) {
            sim.stop();
            sim = null;
        }
        stopTimer(checkTimer);
        checkTimer = null;
        stopTimer(fixTimer);
        fixTimer = null;
        continuous = false;
        if (!gpsActive) {
            return;
        }
        gpsActive = false;
        try {
            Position.enableLocationEvents(Position.LOCATION_DISABLE, method(:onPosition));
        } catch (e) {
        }
    }
}
