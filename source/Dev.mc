import Toybox.Lang;
import Toybox.Math;
import Toybox.Timer;

// Developer-mode test support: seeded GPS routes and a replay driver.
//
// The routes are built relative to the active destination, so they work for
// any station: an approach from `startMetres` due north, a pass `sideMetres`
// to the east, or a jump straight to the station.
module Dev {
    const METRES_PER_DEGREE = 111320.0;

    function north(lat as Numeric, metres as Numeric) as Double {
        return lat.toDouble() + metres.toDouble() / METRES_PER_DEGREE;
    }

    function east(lon as Numeric, lat as Numeric, metres as Numeric) as Double {
        var metresPerDegree = METRES_PER_DEGREE * Math.cos(lat.toDouble() * Math.PI / 180.0);
        return lon.toDouble() + metres.toDouble() / metresPerDegree;
    }

    // Halving distances due north, from `startMetres` down to `endMetres`.
    function approachRoute(lat as Numeric, lon as Numeric,
            startMetres as Numeric, endMetres as Numeric) as Array {
        var points = [];
        var metres = startMetres.toDouble();
        while (metres > endMetres.toDouble()) {
            points.add([north(lat, metres), lon, 10]);
            metres = metres / 2.0;
        }
        points.add([north(lat, endMetres), lon, 10]);
        points.add([north(lat, endMetres.toDouble() / 2.0), lon, 10]);
        return points;
    }

    // Moves north but stays `sideMetres` east of the station, so the alert
    // must not fire.
    function passRoute(lat as Numeric, lon as Numeric,
            sideMetres as Numeric, startMetres as Numeric) as Array {
        var points = [];
        var offset = east(lon, lat, sideMetres);
        var metres = startMetres.toDouble();
        while (metres > 100.0) {
            points.add([north(lat, metres), offset, 10]);
            metres = metres / 2.0;
        }
        points.add([north(lat, 100.0), offset, 10]);
        return points;
    }

    function atStationRoute(lat as Numeric, lon as Numeric) as Array {
        return [[lat, lon, 5], [lat, lon, 5]];
    }
}

// Replays a seeded route into the tracker, one fix every two seconds.
class SimulatedGps {
    var tracker;
    var points as Array;
    var index = 0;
    var timer = null;

    function initialize(tracker) {
        self.tracker = tracker;
        points = [];
    }

    function start(route as Array) as Void {
        stop();
        points = route;
        index = 0;
        timer = new Timer.Timer();
        timer.start(method(:tick), 2000, true);
        tick();
    }

    function stop() as Void {
        if (timer != null) {
            try {
                timer.stop();
            } catch (e) {
            }
            timer = null;
        }
    }

    function tick() as Void {
        if (index >= points.size()) {
            stop();
            return;
        }
        var point = points[index];
        index += 1;
        tracker.handleFix(point[0], point[1], point[2]);
    }
}
