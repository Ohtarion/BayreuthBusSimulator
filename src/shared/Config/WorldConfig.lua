-- Shared world coordinate and scale configuration.
-- The geographic origin is intentionally not defined until map data is reviewed.

local WorldConfig = {}

WorldConfig.MetersPerStud = 0.28
WorldConfig.StudsPerMeter = 1 / WorldConfig.MetersPerStud
WorldConfig.EPSG = 25832

WorldConfig.AxisConvention = {
    X = "East",
    NegativeZ = "North",
    Y = "Height",
}

function WorldConfig.MetersToStuds(meters: number): number
    return meters * WorldConfig.StudsPerMeter
end

function WorldConfig.StudsToMeters(studs: number): number
    return studs * WorldConfig.MetersPerStud
end

return WorldConfig