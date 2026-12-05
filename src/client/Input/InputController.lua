
-- Bayreuth Bus Simulator
-- Central Input Controller
-- Version 0.2.0

local UserInputService = game:GetService("UserInputService")

local InputController = {}

local DEADZONE = 0.15
local started = false

-- Current input state
local state = {
    Steering = 0,
    Throttle = 0,
    Brake = 0,
    InputDevice = "Keyboard"
}

-- Keyboard state
local keys = {
    Forward = false,
    Backward = false,
    Left = false,
    Right = false
}

-- Gamepad state
local gamepadSteering = 0
local gamepadThrottle = 0
local gamepadBrake = 0

-- Event for other systems
local changedEvent = Instance.new("BindableEvent")
InputController.Changed = changedEvent.Event

local keyMap = {
    [Enum.KeyCode.W] = "Forward",
    [Enum.KeyCode.S] = "Backward",
    [Enum.KeyCode.A] = "Left",
    [Enum.KeyCode.D] = "Right"
}

local function getState()
    return {
        Steering = state.Steering,
        Throttle = state.Throttle,
        Brake = state.Brake,
        InputDevice = state.InputDevice
    }
end

InputController.GetState = getState

local function applyDeadzone(value)
    if math.abs(value) < DEADZONE then
        return 0
    end

    return value
end

local function update(previous)
    previous = previous or getState()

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

    local current = getState()

    if previous.Steering ~= current.Steering
        or previous.Throttle ~= current.Throttle
        or previous.Brake ~= current.Brake
        or previous.InputDevice ~= current.InputDevice then

        changedEvent:Fire(current)

print(string.format(
    "[INPUT DEBUG] Device=%s | Steering=%.2f | Throttle=%.2f | Brake=%.2f",
    current.InputDevice,
    current.Steering,
    current.Throttle,
    current.Brake
))
    end
end

local function isGamepad(input)
    return string.match(input.UserInputType.Name, "^Gamepad") ~= nil
end

function InputController.Start()
    if started then
        warn("[InputController] Already started")
        return
    end

    started = true

    local connected = UserInputService:GetConnectedGamepads()

    print("[InputController] Started")
    print("[InputController] Gamepads connected:", #connected)

    -- Keyboard input
    UserInputService.InputBegan:Connect(function(input, processed)
    if UserInputService:GetFocusedTextBox() then
        return
    end

    local key = keyMap[input.KeyCode]

        if key then
            local previous = getState()

            state.InputDevice = "Keyboard"
            keys[key] = true

            update(previous)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        local key = keyMap[input.KeyCode]

        if key then
            local previous = getState()

            keys[key] = false
            update(previous)
        end
    end)

    -- Gamepad buttons
    UserInputService.InputBegan:Connect(function(input)
        if not isGamepad(input) then return end

        local previous = getState()

        state.InputDevice = "Gamepad"

        update(previous)
    end)

    -- Analog sticks and triggers
    UserInputService.InputChanged:Connect(function(input)
        if not isGamepad(input) then return end

        local previous = getState()

        state.InputDevice = "Gamepad"

        if input.KeyCode == Enum.KeyCode.Thumbstick1 then
            gamepadSteering = applyDeadzone(input.Position.X)

        elseif input.KeyCode == Enum.KeyCode.ButtonR2 then
            gamepadThrottle = math.clamp(input.Position.Z, 0, 1)

        elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
            gamepadBrake = math.clamp(input.Position.Z, 0, 1)
        end

        update(previous)
    end)

    -- Reset triggers when released
    UserInputService.InputEnded:Connect(function(input)
        if not isGamepad(input) then return end

        local previous = getState()

        state.InputDevice = "Gamepad"

        if input.KeyCode == Enum.KeyCode.ButtonR2 then
            gamepadThrottle = 0

        elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
            gamepadBrake = 0
        end

        update(previous)
    end)

    -- Reset input if controller disconnects
    UserInputService.GamepadDisconnected:Connect(function(gamepad)
        local previous = getState()

        gamepadSteering = 0
        gamepadThrottle = 0
        gamepadBrake = 0

        state.InputDevice = "Keyboard"

        update(previous)

        print("[InputController] Disconnected:", gamepad.Name)
    end)

    UserInputService.GamepadConnected:Connect(function(gamepad)
        print("[InputController] Connected:", gamepad.Name)
    end)
end

return InputController
