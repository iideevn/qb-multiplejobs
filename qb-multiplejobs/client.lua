local menuOpen = false
local QBCore = nil
local ESX = nil

local function loadFramework()
    if Config.Framework == 'qb' or Config.Framework == 'auto' then
        if GetResourceState('qb-core') == 'started' then
            QBCore = exports['qb-core']:GetCoreObject()
            return 'qb'
        end
    end

    if Config.Framework == 'esx' or Config.Framework == 'auto' then
        if GetResourceState('es_extended') == 'started' then
            ESX = exports['es_extended']:getSharedObject()
            return 'esx'
        end
    end

    return Config.Framework
end

local function notify(message, notifyType)
    local framework = loadFramework()

    if framework == 'qb' and QBCore then
        QBCore.Functions.Notify(message, notifyType or 'success')
        return
    end

    if framework == 'esx' and ESX then
        ESX.ShowNotification(message)
        return
    end

    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(message)
    EndTextCommandThefeedPostTicker(false, false)
end

local function closeMenu()
    if not menuOpen then
        return
    end

    menuOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = 'close'
    })
end

local function requestRestore()
    TriggerServerEvent('deevn_multijobs:server:restoreSavedJob')
end

RegisterCommand('deevn_multijobs_open', function()
    TriggerServerEvent('deevn_multijobs:server:requestMenu')
end, false)

RegisterKeyMapping('deevn_multijobs_open', 'Open Multiple Jobs', 'keyboard', Config.OpenKey)

RegisterNetEvent('deevn_multijobs:client:openMenu', function(payload)
    if not payload or not payload.jobs or #payload.jobs < 1 then
        return
    end

    menuOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        data = payload
    })
end)

RegisterNetEvent('deevn_multijobs:client:jobChanged', function(label)
    local message = ('Job changed to %s'):format(label)
    closeMenu()
    SendNUIMessage({
        action = 'success',
        message = message
    })
    notify(message, 'success')
end)

RegisterNetEvent('deevn_multijobs:client:failed', function(message)
    notify(message or 'Action failed', 'error')
end)

RegisterNUICallback('close', function(_, cb)
    closeMenu()
    cb(true)
end)

RegisterNUICallback('selectJob', function(data, cb)
    TriggerServerEvent('deevn_multijobs:server:selectJob', tonumber(data.index))
    cb(true)
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    Wait(1500)
    requestRestore()
end)

RegisterNetEvent('esx:playerLoaded', function()
    Wait(1500)
    requestRestore()
end)

CreateThread(function()
    Wait(5000)
    requestRestore()
end)
