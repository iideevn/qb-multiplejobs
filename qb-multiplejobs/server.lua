local QBCore = nil
local ESX = nil
local loadedFramework = nil
local savedSelections = {}
local resourceName = GetCurrentResourceName()

local function loadFramework()
    if loadedFramework then
        return loadedFramework
    end

    if Config.Framework == 'qb' or Config.Framework == 'auto' then
        if GetResourceState('qb-core') == 'started' then
            QBCore = exports['qb-core']:GetCoreObject()
            loadedFramework = 'qb'
            return loadedFramework
        end
    end

    if Config.Framework == 'esx' or Config.Framework == 'auto' then
        if GetResourceState('es_extended') == 'started' then
            ESX = exports['es_extended']:getSharedObject()
            loadedFramework = 'esx'
            return loadedFramework
        end
    end

    loadedFramework = Config.Framework
    return loadedFramework
end

local function getIdentifiers(source)
    local identifiers = {}

    for _, identifier in ipairs(GetPlayerIdentifiers(source)) do
        identifiers[identifier] = true
        identifiers[identifier:gsub('^license:', '')] = true
    end

    return identifiers
end

local function getPrimaryLicense(source)
    for _, identifier in ipairs(GetPlayerIdentifiers(source)) do
        if identifier:find('license:') == 1 then
            return identifier
        end
    end

    return nil
end

local function getAllowedJobs(source)
    local identifiers = getIdentifiers(source)

    for identifier, jobs in pairs(Config.Users) do
        if identifiers[identifier] or identifiers[identifier:gsub('^license:', '')] then
            return jobs, identifier
        end
    end

    return nil, nil
end

local function getCurrentJob(source)
    local framework = loadFramework()

    if framework == 'qb' and QBCore then
        local player = QBCore.Functions.GetPlayer(source)
        if not player or not player.PlayerData or not player.PlayerData.job then
            return nil, nil
        end

        local job = player.PlayerData.job
        local grade = job.grade

        if type(grade) == 'table' then
            grade = grade.level or grade.grade or grade.name
        end

        return job.name, tonumber(grade)
    end

    if framework == 'esx' and ESX then
        local player = ESX.GetPlayerFromId(source)
        if not player or not player.job then
            return nil, nil
        end

        return player.job.name, tonumber(player.job.grade)
    end

    return nil, nil
end

local function setJob(source, jobName, grade)
    local framework = loadFramework()

    if framework == 'qb' and QBCore then
        local player = QBCore.Functions.GetPlayer(source)
        if not player then
            return false
        end

        player.Functions.SetJob(jobName, tonumber(grade))
        return true
    end

    if framework == 'esx' and ESX then
        local player = ESX.GetPlayerFromId(source)
        if not player then
            return false
        end

        player.setJob(jobName, tonumber(grade))
        return true
    end

    return false
end

local function loadSelections()
    if not Config.SaveSelections then
        savedSelections = {}
        return
    end

    local raw = LoadResourceFile(resourceName, Config.DataFile)

    if not raw or raw == '' then
        savedSelections = {}
        SaveResourceFile(resourceName, Config.DataFile, json.encode(savedSelections), -1)
        return
    end

    savedSelections = json.decode(raw) or {}
end

local function saveSelections()
    if not Config.SaveSelections then
        return
    end

    SaveResourceFile(resourceName, Config.DataFile, json.encode(savedSelections), -1)
end

local function savePlayerSelection(source, job)
    if not Config.SaveSelections then
        return
    end

    local license = getPrimaryLicense(source)

    if not license then
        return
    end

    savedSelections[license] = {
        name = job.name,
        grade = tonumber(job.grade) or 0,
        updatedAt = os.time()
    }

    saveSelections()
end

local function restorePlayerJob(source)
    if not Config.SaveSelections then
        return
    end

    local jobs = getAllowedJobs(source)
    if not jobs or #jobs < 1 then
        return
    end

    local license = getPrimaryLicense(source)
    if not license then
        return
    end

    local savedJob = savedSelections[license]
    if not savedJob or not savedJob.name then
        return
    end

    for _, job in ipairs(jobs) do
        local jobGrade = tonumber(job.grade) or 0
        if job.name == savedJob.name and jobGrade == (tonumber(savedJob.grade) or 0) then
            local currentJob, currentGrade = getCurrentJob(source)
            if currentJob == job.name and currentGrade == jobGrade then
                return
            end

            setJob(source, job.name, jobGrade)
            return
        end
    end
end

local function buildPayload(source, jobs)
    local currentJob, currentGrade = getCurrentJob(source)
    local payloadJobs = {}

    for index, job in ipairs(jobs) do
        payloadJobs[#payloadJobs + 1] = {
            index = index,
            name = job.name,
            label = job.label or job.name,
            grade = tonumber(job.grade) or 0,
            rank = job.rank or tostring(job.grade or 0),
            salary = tonumber(job.salary) or 0,
            description = job.description or '',
            active = currentJob == job.name and currentGrade == (tonumber(job.grade) or 0)
        }
    end

    return {
        title = Config.MenuTitle,
        category = Config.CategoryTitle,
        brand = Config.Brand,
        jobs = payloadJobs
    }
end

CreateThread(function()
    loadSelections()
end)

RegisterNetEvent('deevn_multijobs:server:requestMenu', function()
    local source = source
    restorePlayerJob(source)

    local jobs = getAllowedJobs(source)

    if not jobs or #jobs < 1 then
        return
    end

    TriggerClientEvent('deevn_multijobs:client:openMenu', source, buildPayload(source, jobs))
end)

RegisterNetEvent('deevn_multijobs:server:selectJob', function(index)
    local source = source
    local jobs = getAllowedJobs(source)

    if not jobs or #jobs < 1 then
        return
    end

    index = tonumber(index)
    local job = index and jobs[index] or nil

    if not job or not job.name then
        return
    end

    local success = setJob(source, job.name, tonumber(job.grade) or 0)

    if not success then
        TriggerClientEvent('deevn_multijobs:client:failed', source, 'Unable to change job')
        return
    end

    savePlayerSelection(source, job)
    TriggerClientEvent('deevn_multijobs:client:jobChanged', source, job.label or job.name)
end)

RegisterNetEvent('deevn_multijobs:server:restoreSavedJob', function()
    restorePlayerJob(source)
end)
