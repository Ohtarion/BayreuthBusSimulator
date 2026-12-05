-- Approximate ATKIS asphalt surface preview based only on delivered road widths.
-- This is debug collision geometry, not a final road/intersection model.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local WorldConfig = require(Shared:WaitForChild("Config"):WaitForChild("WorldConfig"))
local ATKISRoadAxesData = require(Shared:WaitForChild("Data"):WaitForChild("ATKISRoadAxesData"))

local PREVIEW_FOLDER_NAME = "ATKISRoadSurfacePreview"
local SURFACE_TOP_Y_STUDS = 0.11
local SURFACE_THICKNESS_STUDS = 0.1
local SURFACE_CENTER_Y_STUDS = SURFACE_TOP_Y_STUDS - SURFACE_THICKNESS_STUDS / 2
local SURFACE_COLOR = Color3.fromRGB(58, 59, 61)
local SOURCE_PROVIDER = "Bayerische Vermessungsverwaltung"
local SOURCE_LICENSE = "CC BY 4.0"
local SOURCE_FILE = "docs/source/atkis/getfeature/probe_AX_Strassenachse_zoh-hbf_epsg25832_20261205_230519_680_2f504287aeb7487e9be47cf9e62d2d5f.response.xml"

assert(ATKISRoadAxesData.epsg == WorldConfig.EPSG, "ATKIS road axis EPSG does not match WorldConfig")
assert(type(ATKISRoadAxesData.features) == "table", "ATKISRoadAxesData.features must be a table")

-- Derive the same temporary horizontal origin as RoadAxisPreview from all source coordinates.
-- This origin is runtime-only and is never written to WorldConfig.
local minimumEasting = math.huge
local maximumEasting = -math.huge
local minimumNorthing = math.huge
local maximumNorthing = -math.huge
local totalFeatureCount = #ATKISRoadAxesData.features

for _, feature in ipairs(ATKISRoadAxesData.features) do
    for _, coordinate in ipairs(feature.coordinates) do
        local easting = coordinate[1]
        local northing = coordinate[2]
        assert(type(easting) == "number" and type(northing) == "number", "Road axis coordinate must be a numeric pair")
        minimumEasting = math.min(minimumEasting, easting)
        maximumEasting = math.max(maximumEasting, easting)
        minimumNorthing = math.min(minimumNorthing, northing)
        maximumNorthing = math.max(maximumNorthing, northing)
    end
end

assert(totalFeatureCount > 0 and minimumEasting < math.huge, "No ATKIS road axis data is available")

local originEasting = (minimumEasting + maximumEasting) / 2
local originNorthing = (minimumNorthing + maximumNorthing) / 2

local function toWorldPosition(coordinate)
    local eastOffsetStuds = (coordinate[1] - originEasting) * WorldConfig.StudsPerMeter
    local northOffsetStuds = (coordinate[2] - originNorthing) * WorldConfig.StudsPerMeter
    return Vector3.new(eastOffsetStuds, SURFACE_CENTER_Y_STUDS, -northOffsetStuds)
end

local previousPreview = Workspace:FindFirstChild(PREVIEW_FOLDER_NAME)
if previousPreview then
    previousPreview:Destroy()
end

local previewFolder = Instance.new("Folder")
previewFolder.Name = PREVIEW_FOLDER_NAME
previewFolder:SetAttribute("SourceProvider", SOURCE_PROVIDER)
previewFolder:SetAttribute("SourceLicense", SOURCE_LICENSE)
previewFolder:SetAttribute("SourceFile", SOURCE_FILE)
previewFolder:SetAttribute("SourceTimestamp", ATKISRoadAxesData.source.retrievedAt)
previewFolder:SetAttribute("EPSG", ATKISRoadAxesData.epsg)
previewFolder:SetAttribute("TemporaryOriginEasting", originEasting)
previewFolder:SetAttribute("TemporaryOriginNorthing", originNorthing)
previewFolder:SetAttribute("TemporaryOriginNote", "Midpoint of imported coordinate extent; not a permanent map origin")
previewFolder:SetAttribute("StudsPerMeter", WorldConfig.StudsPerMeter)
previewFolder:SetAttribute("SurfaceTopYStuds", SURFACE_TOP_Y_STUDS)
previewFolder:SetAttribute("SurfaceThicknessStuds", SURFACE_THICKNESS_STUDS)
previewFolder:SetAttribute("ApproximateDebugGeometry", true)
previewFolder:SetAttribute("FinalIntersectionGeometry", false)
previewFolder.Parent = Workspace

local featuresWithValidWidth = 0
local featuresWithoutWidth = 0
local skippedInvalidWidthCount = 0
local asphaltSegmentCount = 0
local roundConnectorCount = 0

local function configureSurfacePart(part, feature, originalWidthValue, widthMeters, partKind)
    part.Anchored = true
    part.CanCollide = true
    part.CanTouch = false
    part.CanQuery = true
    part.CastShadow = false
    part.Material = Enum.Material.Asphalt
    part.Color = SURFACE_COLOR
    part:SetAttribute("FeatureId", feature.id)
    part:SetAttribute("RoadWidthMeters", widthMeters)
    part:SetAttribute("RoadWidthValueFromSource", tostring(originalWidthValue))
    part:SetAttribute("EPSG", ATKISRoadAxesData.epsg)
    part:SetAttribute("SourceProvider", SOURCE_PROVIDER)
    part:SetAttribute("SourceLicense", SOURCE_LICENSE)
    part:SetAttribute("SourceFile", SOURCE_FILE)
    part:SetAttribute("SourceTimestamp", ATKISRoadAxesData.source.retrievedAt)
    part:SetAttribute("TemporaryOriginEasting", originEasting)
    part:SetAttribute("TemporaryOriginNorthing", originNorthing)
    part:SetAttribute("PreviewPartKind", partKind)
end

local function createRoundConnector(feature, coordinate, widthMeters, widthStuds, originalWidthValue, pointIndex)
    local connector = Instance.new("Part")
    connector.Name = "RoundJoin_" .. feature.id .. "_" .. tostring(pointIndex)
    connector.Shape = Enum.PartType.Cylinder
    connector.Size = Vector3.new(SURFACE_THICKNESS_STUDS, widthStuds, widthStuds)
    local position = toWorldPosition(coordinate)
    -- Cylinder's local X axis is rotated to world Y so its circular face is horizontal.
    connector.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
    configureSurfacePart(connector, feature, originalWidthValue, widthMeters, "RoundConnector")
    connector.Parent = previewFolder
    roundConnectorCount += 1
end

for _, feature in ipairs(ATKISRoadAxesData.features) do
    local attributes = feature.attributes
    local width = attributes and attributes.breiteDerFahrbahn

    if width == nil then
        featuresWithoutWidth += 1
        warn(string.format("[RoadSurfacePreview] Feature %s skipped: breiteDerFahrbahn is missing", tostring(feature.id)))
        continue
    end

    if type(width) ~= "table" then
        skippedInvalidWidthCount += 1
        warn(string.format("[RoadSurfacePreview] Feature %s skipped: width value is not a table", tostring(feature.id)))
        continue
    end

    local originalWidthValue = width.value
    local widthMeters = tonumber(originalWidthValue)
    if width.uom ~= "m" then
        skippedInvalidWidthCount += 1
        warn(string.format(
            "[RoadSurfacePreview] Feature %s skipped: unsupported width unit %s (expected m)",
            tostring(feature.id),
            tostring(width.uom)
        ))
        continue
    end
    if widthMeters == nil or widthMeters ~= widthMeters or widthMeters <= 0 or widthMeters == math.huge then
        skippedInvalidWidthCount += 1
        warn(string.format(
            "[RoadSurfacePreview] Feature %s skipped: invalid positive width in meters: %s",
            tostring(feature.id),
            tostring(originalWidthValue)
        ))
        continue
    end

    if type(feature.coordinates) ~= "table" or #feature.coordinates < 2 then
        warn(string.format("[RoadSurfacePreview] Feature %s skipped: fewer than two coordinates", tostring(feature.id)))
        continue
    end

    featuresWithValidWidth += 1
    local widthStuds = widthMeters * WorldConfig.StudsPerMeter

    for pointIndex, coordinate in ipairs(feature.coordinates) do
        createRoundConnector(feature, coordinate, widthMeters, widthStuds, originalWidthValue, pointIndex)
    end

    for index = 1, #feature.coordinates - 1 do
        local startPosition = toWorldPosition(feature.coordinates[index])
        local endPosition = toWorldPosition(feature.coordinates[index + 1])
        local delta = endPosition - startPosition
        local segmentLength = delta.Magnitude

        if segmentLength <= 0 then
            warn(string.format(
                "[RoadSurfacePreview] Feature %s connection %d skipped: zero-length coordinate pair",
                tostring(feature.id),
                index
            ))
            continue
        end

        local midpoint = (startPosition + endPosition) / 2
        local segment = Instance.new("Part")
        segment.Name = "AsphaltSegment_" .. feature.id .. "_" .. tostring(index)
        segment.Size = Vector3.new(widthStuds, SURFACE_THICKNESS_STUDS, segmentLength)
        -- CFrame.lookAt points local -Z down the axis; local X is therefore the road width.
        segment.CFrame = CFrame.lookAt(midpoint, endPosition, Vector3.yAxis)
        configureSurfacePart(segment, feature, originalWidthValue, widthMeters, "AsphaltSegment")
        segment.Parent = previewFolder
        asphaltSegmentCount += 1
    end
end

print(string.format(
    "[RoadSurfacePreview] Features=%d | valid widths=%d | missing widths=%d | invalid widths skipped=%d | asphalt segments=%d | round connectors=%d | temporary origin E=%.3f N=%.3f | scale=%.9f studs/m",
    totalFeatureCount,
    featuresWithValidWidth,
    featuresWithoutWidth,
    skippedInvalidWidthCount,
    asphaltSegmentCount,
    roundConnectorCount,
    originEasting,
    originNorthing,
    WorldConfig.StudsPerMeter
))
