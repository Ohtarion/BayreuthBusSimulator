
-- Bayreuth Bus Simulator
-- Vehicle Input Client
-- Session 04 - Fixed

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")

local player = Players.LocalPlayer

-- Remote events
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local vehicleInput = remotes:WaitForChild("VehicleInput")
local vehicleExit = remotes:WaitForChild("VehicleExit")

-- Input module
local InputController = require(
    script.Parent.Parent
        :WaitForChild("Input")
        :WaitForChild("InputController")
)

local currentInput = InputController.GetState()
local isDriving = false
local currentHumanoid = nil

InputController.Changed:Connect(function(newState)
    currentInput = newState
end)

InputController.Start()

-- Vehicle references
local bus = workspace:WaitForChild("BusPrototype")
local driverSeat = bus:WaitForChild("DriverSeat")

print("[VehicleClient] Ready")

-- Detect local player entering or leaving the driver seat
local function bindCharacter(character)
    local humanoid = character:WaitForChild("Humanoid")

    currentHumanoid = humanoid
    isDriving = false

    humanoid.Seated:Connect(function(active, seatPart)
        isDriving = active and seatPart == driverSeat

        if isDriving then
            print("[VehicleClient] Driver seat entered")
        else
            print("[VehicleClient] Driver seat left")
        end
    end)
end

player.CharacterAdded:Connect(bindCharacter)

if player.Character then
    bindCharacter(player.Character)
end

-- Exit action: Space or Xbox B
local function exitBus(_, inputState)
    if inputState ~= Enum.UserInputState.Begin then
        return Enum.ContextActionResult.Pass
    end

    if not isDriving then
        return Enum.ContextActionResult.Pass
    end

    print("[VehicleClient] Exit requested")
    vehicleExit:FireServer()

    return Enum.ContextActionResult.Sink
end

ContextActionService:BindActionAtPriority(
    "BayreuthBusExit",
    exitBus,
    false,
    Enum.ContextActionPriority.High.Value + 100,
    Enum.KeyCode.Space,
    Enum.KeyCode.ButtonB
)

-- Send input to server
local sendInterval = 0.05
local elapsed = 0

local sentFirstPacket = false

RunService.Heartbeat:Connect(function(deltaTime)
    elapsed += deltaTime

    if elapsed < sendInterval then
        return
    end

    elapsed = 0

    if not isDriving or not currentHumanoid then
        return
    end

    vehicleInput:FireServer(
        currentInput.Steering,
        currentInput.Throttle,
        currentInput.Brake
    )

    if not sentFirstPacket then
        sentFirstPacket = true
        print("[VehicleClient] First control packet sent")
    end
end)
