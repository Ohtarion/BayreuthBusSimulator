
-- Bayreuth Bus Simulator
-- Input System Test

local InputController = require(
    script.Parent:WaitForChild("InputController")
)

InputController.Changed:Connect(function(input)
    print(
        "Steering:", input.Steering,
        "| Throttle:", input.Throttle,
        "| Brake:", input.Brake,
        "| Device:", input.InputDevice
    )
end)

InputController.Start()