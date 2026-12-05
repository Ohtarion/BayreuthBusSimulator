
-- Bayreuth Bus Simulator
-- Vehicle Input Client
-- Session 04

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- Remote connection
local vehicleInput = ReplicatedStorage
    :WaitForChild("Remotes")
    :WaitForChild("VehicleInput")

-- Input module
local InputController = require(
    script.Parent.Parent
        :WaitForChild("Input")
        :WaitForChild("InputController")
)

local currentInput = InputController.GetState()

InputController.Changed:Connect(function(newState)
    currentInput = newState
end)

InputController.Start()

-- Wait for prototype vehicle
local bus = workspace:WaitForChild("BusPrototype")
local driverSeat = bus:WaitForChild("DriverSeat")

print("[VehicleClient] Ready")

-- Send control values while driving
local sendInterval = 0.05
local elapsed = 0

RunService.Heartbeat:Connect(function(deltaTime)
    elapsed += deltaTime

    if elapsed < sendInterval then
        return
    end

    elapsed = 0

    local character = player.Character

    if not character then
        return
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if not humanoid then
        return
    end

    -- Only send input while occupying the driver seat
    if driverSeat.Occupant == humanoid then
        vehicleInput:FireServer(
            currentInput.Steering,
            currentInput.Throttle,
            currentInput.Brake
        )
    end
end)
