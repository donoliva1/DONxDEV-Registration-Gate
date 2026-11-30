local Config = {
    ApiUrl = 'http://127.0.0.1:3000/api/fivem/check', -- Change to your website API address
    ApiKey = 'REPLACE_WITH_THE_SAME_FIVEM_API_KEY', -- Must match .env FIVEM_API_KEY
    RequestTimeout = 10000,
    ServerName = 'Your FiveM Server',
}

local function getIdentifiers(src)
    local identifiers = GetPlayerIdentifiers(src)
    -- send only identifiers to the backend; backend prioritizes license/license2/discord
    return identifiers
end

AddEventHandler('playerConnecting', function(playerName, setKickReason, deferrals)
    local src = source
    deferrals.defer()
    Wait(0)
    deferrals.update('Checking your DONxDEV registration...')
    local identifiers = getIdentifiers(src)
    if not identifiers or #identifiers == 0 then
        deferrals.done('Unable to read your FiveM identifiers. Please reconnect.')
        return
    end
    local completed = false
    local requestData = json.encode({ identifiers = identifiers })
    PerformHttpRequest(Config.ApiUrl, function(status, body)
        if completed then return end
        completed = true
        if status ~= 200 or not body then
            print(('[DONxDEV Gate] API request failed (HTTP %s).'):format(status or 'unknown'))
            deferrals.done('Registration service is temporarily unavailable. Please try again later.')
            return
        end
        local result = nil
        pcall(function() result = json.decode(body) end)
        if not result then
            deferrals.done('Registration service returned an invalid response. Please try again later.')
            return
        end
        if result.allow == true then
            deferrals.update('Verified. Connecting...')
            deferrals.done()
            print(('[DONxDEV Gate] Access granted: %s'):format(playerName))
            return
        end
        local msg = '\n\nDONxDEV WEB REGISTRATION REQUIRED\n'
        if result.code then
            msg = msg .. 'Your link code: ' .. result.code .. '\n\n1. Open: ' .. (result.registerUrl or Config.ApiUrl) .. '\n2. Register or login\n3. Enter the code in your dashboard\n4. Reconnect to the server\n\nCode expires in 10 minutes.'
        else
            msg = msg .. (result.reason or 'Your account is not approved.')
        end
        deferrals.done(msg)
    end, 'POST', requestData, {
        ['Content-Type'] = 'application/json',
        ['X-Gate-Key'] = Config.ApiKey
    })
    SetTimeout(Config.RequestTimeout, function()
        if completed then return end
        completed = true
        deferrals.done('Registration check timed out. Please try again later.')
    end)
end)
