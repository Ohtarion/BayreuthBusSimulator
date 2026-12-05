
-- Bayreuth Bus Simulator
-- Input System Test

print("================================")
print("[INPUT TEST] Starting")
print("================================")

local InputController = require(
    script.Parent:WaitForChild("InputController")
)

-- Listen for input changes
InputController.Changed:Connect(function(input)

    print("--------------------------------")
    print("Device:   ", input.InputDevice)
    print("Steering: ", input.Steering)
    print("Throttle: ", input.Throttle)
    print("Brake:    ", input.Brake)
    print("--------------------------------")

end)

-- Start central input system
InputController.Start()

print("[INPUT TEST] Ready")
