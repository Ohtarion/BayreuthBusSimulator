-- Temporary visual debug preview of the imported ATKIS road axis centerlines.
-- This does not create road surfaces, road widths, intersections, or a geographic origin.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local WorldConfig = require(Shared:WaitForChild("Config"):WaitForChild("WorldConfig"))
local ATKISRoadAxesData = require(Shared:WaitForChild("Data"):WaitForChild("ATKISRoadAxesData"))

local PREVIEW_FOLDER_NAME = "ATKISRoadAxisPreview"
local SEGMENT_THICKNESS_STUDS = 0.12
local PREVIEW_HEIGHT_STUDS = 0.19
local ZERO_LENGTH_DISPLAY_STUDS = 0.01
local PREVIEW_COLOR = Color3.fromRGB(255, 155, 40)

assert(ATKISRoadAxesData.epsg == WorldConfig.EPSG, "ATKIS road axis EPSG does not match WorldConfig")
assert(type(ATKISRoadAxesData.features) == "table", "ATKISRoadAxesData.features must be a table")

local minimumEasting = math.huge
local maximumEasting = -math.huge
local minimumNorthing = math.huge
local maximumNorthing = -math.huge
local coordinateCount = 0

for _, feature in ipairs(ATKISRoadAxesData.features) do
    for _, coordinate in ipairs(feature.coordinates) do
        local easting = coordinate[1]
        local northing = coordinate[2]
        assert(type(easting) == "number" and type(northing) == "number", "Road axis coordinate must be a numeric pair")
        minimumEasting = math.min(minimumEasting, easting)
        maximumEasting = math.max(maximumEasting, easting)
        minimumNorthing = math.min(minimumNorthing, northing)
        maximumNorthing = math.max(maximumNorthing, northing)
        coordinateCount += 1
    end
end

assert(coordinateCount > 0, "No road axis coordinates were provided")

-- Temporary local preview origin: midpoint of the actual imported coordinate extent.
-- It is intentionally not written to WorldConfig and is not a permanent map origin.
local originEasting = (minimumEasting + maximumEasting) / 2
local originNorthing = (minimumNorthing + maximumNorthing) / 2

local function toPreviewPosition(coordinate)
    local eastOffsetStuds = (coordinate[1] - originEasting) * WorldConfig.StudsPerMeter
    local northOffsetStuds = (coordinate[2] - originNorthing) * WorldConfig.StudsPerMeter
    return Vector3.new(eastOffsetStuds, PREVIEW_HEIGHT_STUDS, -northOffsetStuds)
end

local previousPreview = Workspace:FindFirstChild(PREVIEW_FOLDER_NAME)
if previousPreview then
    previousPreview:Destroy()
end

local previewFolder = Instance.new("Folder")
previewFolder.Name = PREVIEW_FOLDER_NAME
previewFolder:SetAttribute("TemporaryOriginEasting", originEasting)
previewFolder:SetAttribute("TemporaryOriginNorthing", originNorthing)
previewFolder:SetAttribute("CoordinateSystem", "EPSG:25832")
previewFolder:SetAttribute("PreviewHeightStuds", PREVIEW_HEIGHT_STUDS)
previewFolder.Parent = Workspace

local segmentCount = 0
for _, feature in ipairs(ATKISRoadAxesData.features) do
    for index = 1, #feature.coordinates - 1 do
        local startPosition = toPreviewPosition(feature.coordinates[index])
        local endPosition = toPreviewPosition(feature.coordinates[index + 1])
        local delta = endPosition - startPosition
        local segmentLength = delta.Magnitude

        local segment = Instance.new("Part")
        segment.Name = "AxisSegment_" .. feature.id .. "_" .. tostring(index)
        segment.Anchored = true
        segment.CanCollide = false
        segment.CanTouch = false
        segment.CanQuery = false
        segment.Material = Enum.Material.Neon
        segment.Color = PREVIEW_COLOR
        segment.Size = Vector3.new(
            SEGMENT_THICKNESS_STUDS,
            SEGMENT_THICKNESS_STUDS,
            math.max(segmentLength, ZERO_LENGTH_DISPLAY_STUDS)
        )
        if segmentLength > 0 then
            segment.CFrame = CFrame.lookAt((startPosition + endPosition) / 2, endPosition)
        else
            segment.CFrame = CFrame.new(startPosition)
        end
        segment:SetAttribute("FeatureId", feature.id)
        segment.Parent = previewFolder
        segmentCount += 1
    end
end

print(string.format(
    "[MapPreview] Displayed %d ATKIS road axis features as %d debug segments (%d coordinate pairs). Temporary EPSG:25832 origin: E %.2f / N %.2f; no final WorldConfig origin set.",
    #ATKISRoadAxesData.features,
    segmentCount,
    coordinateCount,
    originEasting,
    originNorthing
))
