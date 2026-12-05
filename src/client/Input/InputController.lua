
-- Bayreuth Bus Simulator
-- Central Input Controller

local UserInputService = game:GetService("UserInputService")

local InputController = {}

local DEADZONE = 0.15

local state = {
    Steering = 0,
    Throttle = 0,
    Brake = 0,
    InputDevice = "Keyboard"
}

local keys = {
    Forward = false,
    Backward = false,
    Left = false,
    Right = false
}

local gamepadSteering = 0
local gamepadThrottle = 0
local gamepadBrake = 0

local changedEvent = Instance.new("BindableEvent")
InputController.Changed = changedEvent.Event

local function applyDeadzone(value)
    if math.abs(value) < DEADZONE then
        return 0
    end

    return value
end

function InputController.GetState()
    return {
        Steering = state.Steering,
        Throttle = state.Throttle,
        Brake = state.Brake,
        InputDevice = state.InputDevice
    }
end

local function update()
    local old = InputController.GetState()

    local keyboardSteering = 0
    local keyboardThrottle = 0
    local keyboardBrake = 0

    if keys.Left then keyboardSteering -= 1 end
    if keys.Right then keyboardSteering += 1 end
    if keys.Forward then keyboardThrottle = 1 end
    if keys.Backward then keyboardBrake = 1 end

    if state.InputDevice == "Gamepad" then
        state.Steering = gamepadSteering
        state.Throttle = gamepadThrottle
        state.Brake = gamepadBrake
    else
        state.Steering = keyboardSteering
        state.Throttle = keyboardThrottle
        state.Brake = keyboardBrake
    end

    local new = InputController.GetState()

    if old.Steering ~= new.Steering
        or old.Throttle ~= new.Throttle
        or old.Brake ~= new.Brake
        or old.InputDevice ~= new.InputDevice then

        changedEvent:Fire(new)
    end
end

local function useGamepad()
    if state.InputDevice ~= "Gamepad" then
        state.InputDevice = "Gamepad"
    end
end

function InputController.Start()

    -- Check already connected controllers
    local connected = UserInputService:GetConnectedGamepads()

    print("[InputController] Connected gamepads:", #connected)

    -- Keyboard
    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end

        if input.UserInputType == Enum.UserInputType.Keyboard then
            state.InputDevice = "Keyboard"

            if input.KeyCode == Enum.KeyCode.W then
                keys.Forward = true
            elseif input.KeyCode == Enum.KeyCode.S then
                keys.Backward = true
            elseif input.KeyCode == Enum.KeyCode.A then
                keys.Left = true
            elseif input.KeyCode == Enum.KeyCode.D then
                keys.Right = true
            end

            update()
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.W then
                keys.Forward = false
            elseif input.KeyCode == Enum.KeyCode.S then
                keys.Backward = false
            elseif input.KeyCode == Enum.KeyCode.A then
                keys.Left = false
            elseif input.KeyCode == Enum.KeyCode.D then
                keys.Right = false
            end

            update()
        end
    end)

    -- Gamepad
    UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Gamepad1 then
            useGamepad()
            update()
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Gamepad1 then
            return
        end

        useGamepad()

        if input.KeyCode == Enum.KeyCode.Thumbstick1 then
            gamepadSteering = applyDeadzone(input.Position.X)

        elseif input.KeyCode == Enum.KeyCode.ButtonR2 then
            gamepadThrottle = math.clamp(input.Position.Z, 0, 1)

        elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
            gamepadBrake = math.clamp(input.Position.Z, 0, 1)
        end

        update()
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Gamepad1 then
            return
        end

        if input.KeyCode == Enum.KeyCode.ButtonR2 then
            gamepadThrottle = 0
        elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
            gamepadBrake = 0
        end

        update()
    end)

    print("[InputController] Input system started")
end

return InputController
