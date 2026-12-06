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

-- Isolated collision-edge experiment: one verified straight feature/segment only.
local EDGE_TEST_FOLDER_NAME = "ATKISEdgeTransitionTest"
local EDGE_TEST_FEATURE_ID = "DEBYBDLMIR0002N9"
local EDGE_TEST_SEGMENT_START_INDEX = 2
local EDGE_TEST_BASEPLATE_TOP_Y_STUDS = 0
local EDGE_TEST_TRANSITION_WIDTH_STUDS = 2
local EDGE_TEST_STEP_COUNT = 5
local EDGE_TEST_TRANSITION_TYPE = "SteppedSideShoulder"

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

-- Keep the experiment in its own folder so its collision parts can be inspected
-- and removed independently of the complete road-surface preview.
local previousEdgeTest = Workspace:FindFirstChild(EDGE_TEST_FOLDER_NAME)
if previousEdgeTest then
    previousEdgeTest:Destroy()
end

local edgeTestFolder = Instance.new("Folder")
edgeTestFolder.Name = EDGE_TEST_FOLDER_NAME
edgeTestFolder:SetAttribute("FeatureId", EDGE_TEST_FEATURE_ID)
edgeTestFolder:SetAttribute("OriginalRoadWidthMeters", 5.0)
edgeTestFolder:SetAttribute("TransitionWidthStuds", EDGE_TEST_TRANSITION_WIDTH_STUDS)
edgeTestFolder:SetAttribute("TransitionType", EDGE_TEST_TRANSITION_TYPE)
edgeTestFolder:SetAttribute("SourceProvider", SOURCE_PROVIDER)
edgeTestFolder:SetAttribute("SourceLicense", SOURCE_LICENSE)
edgeTestFolder:SetAttribute("SourceFile", SOURCE_FILE)
edgeTestFolder:SetAttribute("SourceTimestamp", ATKISRoadAxesData.source.retrievedAt)
edgeTestFolder:SetAttribute("EPSG", ATKISRoadAxesData.epsg)
edgeTestFolder:SetAttribute("AssumedBaseplateTopYStuds", EDGE_TEST_BASEPLATE_TOP_Y_STUDS)
edgeTestFolder:SetAttribute("SurfaceTopYStuds", SURFACE_TOP_Y_STUDS)
edgeTestFolder:SetAttribute("StepCount", EDGE_TEST_STEP_COUNT)
edgeTestFolder:SetAttribute("SegmentStartCoordinateIndex", EDGE_TEST_SEGMENT_START_INDEX)
edgeTestFolder.Parent = Workspace

local edgeTestFeature = nil
for _, feature in ipairs(ATKISRoadAxesData.features) do
    if feature.id == EDGE_TEST_FEATURE_ID then
        edgeTestFeature = feature
        break
    end
end

assert(edgeTestFeature ~= nil, "Edge-transition test feature was not found in ATKISRoadAxesData")
local edgeTestWidth = edgeTestFeature.attributes
    and edgeTestFeature.attributes.breiteDerFahrbahn
assert(type(edgeTestWidth) == "table", "Edge-transition test feature has no delivered road width")
assert(edgeTestWidth.uom == "m", "Edge-transition test feature width is not in meters")
local edgeTestWidthMeters = tonumber(edgeTestWidth.value)
assert(edgeTestWidthMeters == 5, "Edge-transition test feature width differs from the documented 5.0 m source value")
assert(
    #edgeTestFeature.coordinates >= EDGE_TEST_SEGMENT_START_INDEX + 1,
    "Edge-transition test segment indices are outside the feature geometry"
)

local edgeTestStartCoordinate = edgeTestFeature.coordinates[EDGE_TEST_SEGMENT_START_INDEX]
local edgeTestEndCoordinate = edgeTestFeature.coordinates[EDGE_TEST_SEGMENT_START_INDEX + 1]
local edgeTestStartPosition = toWorldPosition(edgeTestStartCoordinate)
local edgeTestEndPosition = toWorldPosition(edgeTestEndCoordinate)
local edgeTestDelta = edgeTestEndPosition - edgeTestStartPosition
local edgeTestLength = edgeTestDelta.Magnitude
assert(edgeTestLength > 0, "Edge-transition test segment has zero length")

local edgeTestWidthStuds = edgeTestWidthMeters * WorldConfig.StudsPerMeter
local edgeTestBandWidthStuds = EDGE_TEST_TRANSITION_WIDTH_STUDS / EDGE_TEST_STEP_COUNT
local edgeTestFrame = CFrame.lookAt(
    (edgeTestStartPosition + edgeTestEndPosition) / 2,
    edgeTestEndPosition,
    Vector3.yAxis
)

edgeTestFolder:SetAttribute("OriginalRoadWidthMeters", edgeTestWidthMeters)
edgeTestFolder:SetAttribute("OriginalRoadWidthStuds", edgeTestWidthStuds)
edgeTestFolder:SetAttribute("TransitionBandWidthStuds", edgeTestBandWidthStuds)
edgeTestFolder:SetAttribute("SegmentLengthStuds", edgeTestLength)

local edgeTransitionPartCount = 0
for _, sideSign in ipairs({ -1, 1 }) do
    for stepIndex = 1, EDGE_TEST_STEP_COUNT do
        -- The source-width road deck ends at +/- width/2. Transition strips begin
        -- at that boundary and remain entirely outside the nominal paved width.
        local topY = SURFACE_TOP_Y_STUDS
            * (EDGE_TEST_STEP_COUNT - stepIndex + 1)
            / (EDGE_TEST_STEP_COUNT + 1)
        local centerX = sideSign * (
            edgeTestWidthStuds / 2
                + (stepIndex - 0.5) * edgeTestBandWidthStuds
        )
        local partHeight = topY - EDGE_TEST_BASEPLATE_TOP_Y_STUDS

        local transitionPart = Instance.new("Part")
        transitionPart.Name = string.format("SideStep_%s_%d", sideSign < 0 and "Left" or "Right", stepIndex)
        transitionPart.Size = Vector3.new(edgeTestBandWidthStuds, partHeight, edgeTestLength)
        transitionPart.CFrame = edgeTestFrame * CFrame.new(
            centerX,
            (EDGE_TEST_BASEPLATE_TOP_Y_STUDS + topY) / 2 - SURFACE_CENTER_Y_STUDS,
            0
        )
        transitionPart.Anchored = true
        transitionPart.CanCollide = true
        transitionPart.CanTouch = false
        transitionPart.CanQuery = true
        transitionPart.CastShadow = false
        transitionPart.Material = Enum.Material.Asphalt
        transitionPart.Color = SURFACE_COLOR
        transitionPart:SetAttribute("FeatureId", edgeTestFeature.id)
        transitionPart:SetAttribute("OriginalRoadWidthMeters", edgeTestWidthMeters)
        transitionPart:SetAttribute("OriginalRoadWidthStuds", edgeTestWidthStuds)
        transitionPart:SetAttribute("TransitionWidthStuds", EDGE_TEST_TRANSITION_WIDTH_STUDS)
        transitionPart:SetAttribute("TransitionType", EDGE_TEST_TRANSITION_TYPE)
        transitionPart:SetAttribute("TransitionStepIndex", stepIndex)
        transitionPart:SetAttribute("TransitionTopYStuds", topY)
        transitionPart:SetAttribute("SourceProvider", SOURCE_PROVIDER)
        transitionPart:SetAttribute("SourceLicense", SOURCE_LICENSE)
        transitionPart:SetAttribute("SourceFile", SOURCE_FILE)
        transitionPart.Parent = edgeTestFolder
        edgeTransitionPartCount += 1
    end
end

print(string.format(
    "[RoadSurfacePreview] Isolated edge test: feature=%s | width=%.2f m | segment=%.2f studs | transition parts=%d | two stepped shoulders, %.2f studs wide each",
    edgeTestFeature.id,
    edgeTestWidthMeters,
    edgeTestLength,
    edgeTransitionPartCount,
    EDGE_TEST_TRANSITION_WIDTH_STUDS
))
