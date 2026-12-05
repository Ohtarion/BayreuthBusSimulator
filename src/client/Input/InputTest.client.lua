print("!!! INPUT TEST SCRIPT IS RUNNING !!!")
-- Bayreuth Bus Simulator
-- Raw Gamepad Diagnostics
-- Temporary diagnostic script

local UserInputService = game:GetService("UserInputService")

print("====================================")
print("[GAMEPAD TEST] Diagnostic started")
print("====================================")

-- Check connected controllers
local connected = UserInputService:GetConnectedGamepads()

print("[GAMEPAD TEST] Connected controllers:", #connected)

for _, gamepad in ipairs(connected) do
    print("[GAMEPAD TEST] Controller:", gamepad.Name)
end

-- Controller connection events
UserInputService.GamepadConnected:Connect(function(gamepad)
    print("[GAMEPAD TEST] CONNECTED:", gamepad.Name)
end)

UserInputService.GamepadDisconnected:Connect(function(gamepad)
    print("[GAMEPAD TEST] DISCONNECTED:", gamepad.Name)
end)

-- Every gamepad button press
UserInputService.InputBegan:Connect(function(input, processed)
    if input.UserInputType == Enum.UserInputType.Gamepad1 then
        print(
            "[GAMEPAD TEST] PRESSED:",
            input.KeyCode.Name,
            "Processed:",
            processed
        )
    end
end)

-- Every gamepad button release
UserInputService.InputEnded:Connect(function(input, processed)
    if input.UserInputType == Enum.UserInputType.Gamepad1 then
        print(
            "[GAMEPAD TEST] RELEASED:",
            input.KeyCode.Name
        )
    end
end)

-- Analog sticks and triggers
UserInputService.InputChanged:Connect(function(input, processed)
    if input.UserInputType ~= Enum.UserInputType.Gamepad1 then
        return
    end

    print(
        "[GAMEPAD TEST] CHANGED:",
        input.KeyCode.Name,
        "Position:",
        input.Position
    )
end)
