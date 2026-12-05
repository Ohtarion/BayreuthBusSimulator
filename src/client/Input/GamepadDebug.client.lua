
-- Bayreuth Bus Simulator
-- Gamepad Input Debugger
-- Session 03

local UserInputService = game:GetService("UserInputService")

print("================================")
print(" GAMEPAD INPUT SYSTEM")
print(" Input debugger initialized")
print("================================")

-- Check connected controllers
local function checkGamepads()
    local gamepads = UserInputService:GetConnectedGamepads()

    print("Connected gamepads:", #gamepads)

    for _, gamepad in ipairs(gamepads) do
        print("Detected:", gamepad.Name)
    end
end

checkGamepads()

-- Controller connected
UserInputService.GamepadConnected:Connect(function(gamepad)
    print("GAMEPAD CONNECTED:", gamepad.Name)
end)

-- Controller disconnected
UserInputService.GamepadDisconnected:Connect(function(gamepad)
    print("GAMEPAD DISCONNECTED:", gamepad.Name)
end)

-- Button pressed
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.Gamepad1 then
        print("BUTTON PRESSED:", input.KeyCode.Name)
    end
end)

-- Button released
UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.Gamepad1 then
        print("BUTTON RELEASED:", input.KeyCode.Name)
    end
end)

-- Analog sticks and triggers
UserInputService.InputChanged:Connect(function(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.Gamepad1 then

        if input.KeyCode == Enum.KeyCode.Thumbstick1 then
            print("LEFT STICK:", input.Position)

        elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
            print("RIGHT STICK:", input.Position)

        elseif input.KeyCode == Enum.KeyCode.ButtonR2 then
            print("RIGHT TRIGGER:", input.Position.Z)

        elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
            print("LEFT TRIGGER:", input.Position.Z)
        end
    end
end)