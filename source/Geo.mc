import Toybox.Lang;
using Toybox.Math;

// Great-circle helpers. Coordinates are degrees, distances are metres.
module Geo {
    const EARTH_RADIUS = 6371000.0;

    function toRadians(degrees as Numeric) as Double {
        return degrees * Math.PI / 180.0;
    }

    function distance(lat1 as Numeric, lon1 as Numeric, lat2 as Numeric, lon2 as Numeric) as Double {
        var dLat = toRadians(lat2 - lat1);
        var dLon = toRadians(lon2 - lon1);
        var a = Math.sin(dLat / 2.0) * Math.sin(dLat / 2.0)
            + Math.cos(toRadians(lat1)) * Math.cos(toRadians(lat2))
            * Math.sin(dLon / 2.0) * Math.sin(dLon / 2.0);
        return 2.0 * EARTH_RADIUS * Math.atan2(Math.sqrt(a), Math.sqrt(1.0 - a));
    }

    // Initial bearing, 0..359 degrees.
    function bearing(lat1 as Numeric, lon1 as Numeric, lat2 as Numeric, lon2 as Numeric) as Double {
        var y = Math.sin(toRadians(lon2 - lon1)) * Math.cos(toRadians(lat2));
        var x = Math.cos(toRadians(lat1)) * Math.sin(toRadians(lat2))
            - Math.sin(toRadians(lat1)) * Math.cos(toRadians(lat2)) * Math.cos(toRadians(lon2 - lon1));
        var degrees = Math.atan2(y, x) * 180.0 / Math.PI;
        while (degrees < 0.0) {
            degrees += 360.0;
        }
        while (degrees >= 360.0) {
            degrees -= 360.0;
        }
        return degrees;
    }

    function compassPoint(degrees as Numeric?) as String {
        if (degrees == null) {
            return "";
        }
        var points = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"];
        var index = ((degrees + 22.5) / 45.0).toNumber() % 8;
        return points[index];
    }

    // 843 m, 1.2 km, 12 km
    function formatDistance(metres as Numeric?) as String {
        if (metres == null) {
            return "--";
        }
        var m = metres.toNumber();
        if (m < 0) {
            m = 0;
        }
        if (m < 1000) {
            return m.toString() + " m";
        }
        var tenths = ((m + 50) / 100).toNumber();
        var whole = (tenths / 10).toNumber();
        var fraction = tenths - whole * 10;
        return whole.toString() + "." + fraction.toString() + " km";
    }
}
