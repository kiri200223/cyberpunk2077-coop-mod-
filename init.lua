local CyberCoop = {
    configFile = "config.json",
    playerId = "",
    playerName = "Ви",
    host = "127.0.0.1",
    port = 2077,
    isHost = true,
    autoConnect = false,
    autoConnectDone = false,
    worldLoadDelay = 2.0,
    echoTestMode = false,
    maxPlayers = 4,
    buddyTimeout = 20.0,
    keepAliveTimer = 0.0,
    keepAliveInterval = 2.0,
    autoReconnect = true,
    reconnectDelay = 0.0,
    reconnectInterval = 1.5,
    manualDisconnect = false,
    socket = nil,
    connected = false,
    showUI = false,
    openWindowAfterLoad = false,

    peers = {},
    peerOrder = {},
    selectedTradePeerKey = "",
    buddyRecords = {
        Male = "Character.Jackie",
        Female = "Character.Judy"
    },
    fallbackRecords = {
        Male = "Character.Preset_V_Male",
        Female = "Character.Preset_V_Female"
    },
    appearances = {
        Male = "v_mal_body_default",
        Female = "v_fem_body_default"
    },
    defaultGunTDBID = "Items.w_pistol_unity",

    showBuddyOnMap = true,
    mappinTimer = 0.0,

    tradeEddiesAmount = 1000,
    inventoryCache = {},
    selectedItemIndex = 0,
    tradeItemQty = 1,
    tradeFilter = "",

    showBuddyHUD = true,

    chatMessages = {},
    maxChatMessages = 45,
    chatInput = "",
    quickChatOpen = false,
    quickChatFocusPending = false,
    quickChatKeyEnabled = true,
    quickChatCooldown = 0.0,
    radioKeysEnabled = true,
    radioCooldown = 0.0,
    chatVisibleTimer = 0.0,
    alwaysShowChat = false,

    myPing = nil,
    peerPings = {},
    pingDuration = 20.0,
    pingCooldown = 0.0,
    pingKeyEnabled = true,
    summonKeyEnabled = true,
    summonCooldown = 0.0,
    pendingSummon = nil,

    -- Кооп-чекпоинт сессии и снапшот прогресса
    sessionCheckpoint = nil,
    checkpointMappinID = nil,
    localSnapshot = nil,
    snapshotSentOnConnect = false,

    -- Множитель врагов (управляется хостом): "off", "auto", "x2", "x3"
    enemyScaleMode = "auto",
    maxExtraEnemies = 12,
    enemyScanTimer = 0.0,
    enemyScanInterval = 0.85,
    enemyCleanupTimer = 0.0,
    duplicatedSourceHashes = {},
    extraEnemies = {},

    lastEnemyHpSentAt = {},
    ignoreEnemyHpUntil = {},
    enemyDamageSyncCooldown = 0.0,

    isDowned = false,
    downedTimer = 0.0,
    downedElapsed = 0.0,
    xPressedFromGameInput = false,
    maxBleedoutTime = 45.0,
    reviveTargetKey = nil,
    reviveProgress = 0.0,
    reviveDuration = 3.0,
    godModeApplied = false,

    isApplyingRemoteHack = false,
    isRidingAsPassenger = false,
    passengerTargetKey = nil,

    sendTimer = 0.0,
    sendInterval = 0.08,
    gearSyncTimer = 0.0,
    lastGearSignature = "",
    questSyncTimer = 0.0,
    bossSyncCooldown = 0.0,
    incomingQueue = {},

    remoteQuestTitle = "Нет данных",
    remoteQuestHash = 0,
    lastSentQuestHash = 0,
    debugLoggedState = false
}

local GEAR_SLOTS = {
    { key = "outfit", area = "Outfit",     slot = "AttachmentSlots.Outfit" },
    { key = "head",   area = "Head",       slot = "AttachmentSlots.Head" },
    { key = "face",   area = "Face",       slot = "AttachmentSlots.Eyes" },
    { key = "outer",  area = "OuterChest", slot = "AttachmentSlots.Chest" },
    { key = "inner",  area = "InnerChest", slot = "AttachmentSlots.Torso" },
    { key = "legs",   area = "Legs",       slot = "AttachmentSlots.Legs" },
    { key = "feet",   area = "Feet",       slot = "AttachmentSlots.Feet" }
}

local DOWNED_RESTRICTIONS = {
    "GameplayRestriction.NoCombat",
    "GameplayRestriction.NoSprint",
    "GameplayRestriction.NoJump",
    "GameplayRestriction.ForceCrouch"
}

local TACTICAL_RADIO_COMMANDS = {
    { key = "F1", short = "Нужен хил!",    text = "Нужен хил / прикрой меня!" },
    { key = "F2", short = "Мало патронов", text = "Патроны на исходе!" },
    { key = "F3", short = "Позиция чиста", text = "Позиция чиста, двигаемся дальше." },
    { key = "F4", short = "Жду у машины",  text = "Жду у транспорта, садимся." }
}

local QUICKHACK_PATTERNS = {
    "Overheat", "Contagion", "ShortCircuit", "SynapseBurnout", "SystemCollapse",
    "Suicide", "Madness", "GrenadeExplode", "Blind", "WeaponMalfunction",
    "CyberwareMalfunction", "LocomotionMalfunction", "MemoryWipe", "SonicShock",
    "Ping", "Whistle", "RequestBackup", "CommsCallIn", "BlackwallHack"
}

local ECHO_OFFSETS = {
    { x = 2.0, y = 0.0, z = 0.0 },
    { x = -2.0, y = 0.0, z = 0.0 },
    { x = 0.0, y = 2.0, z = 0.0 }
}

local CLONE_SPAWN_OFFSETS = {
    { x = 1.65, y = 0.85, z = 0.05 },
    { x = -1.65, y = 0.85, z = 0.05 },
    { x = 0.85, y = -1.65, z = 0.05 },
    { x = -0.85, y = -1.65, z = 0.05 }
}

local PROTECTED_BOSS_RECORD_PATTERNS = {
    "smasher", "oda", "sasquatch", "placide", "royce", "brick", "dum_dum",
    "maxtac", "cyberpsycho", "boss", "kurt", "hansen", "chimera", "cerberus",
    "reed", "songbird", "takemura", "rogue", "panam", "judy", "jackie",
    "river", "kerry", "alt", "johnny", "nix", "wakako", "padre", "regina",
    "dakota", "dino", "el_capitan", "hands", "dex", "tbug", "evelyn", "hanako",
    "yorinobu", "saburo", "goro", "voodoo", "netwatch_agent"
}

local function logDebug(msg)
    print("[CyberCoop] " .. tostring(msg))
end

local function resolveRedSocket()
    local mod = nil
    pcall(function()
        if type(GetMod) == "function" then
            mod = GetMod("RedSocket")
        end
    end)
    if mod then return mod end

    pcall(function()
        if type(RedSocket) == "table" then
            mod = RedSocket
        end
    end)
    if mod then return mod end

    pcall(function()
        if type(require) == "function" then
            local req = require("RedSocket")
            if type(req) == "table" then
                mod = req
            end
        end
    end)
    return mod
end

local function ensureLocalPlayerId()
    if CyberCoop.playerId and CyberCoop.playerId ~= "" then
        return CyberCoop.playerId
    end
    math.randomseed(os.time() + (tonumber(tostring({}):match("0x(%x+)"), 16) or 12345))
    local id = string.format("p_%08x_%04x", math.random(0, 0x7fffffff), math.random(0, 0xffff))
    CyberCoop.playerId = id
    return id
end

local function safeCName(val)
    if type(val) == "userdata" then return val end
    local ok, res = pcall(CName.new, tostring(val or ""))
    return ok and res or nil
end

local function safeTDBID(val)
    if type(val) == "userdata" then return val end
    local ok, res = pcall(TweakDBID.new, tostring(val or ""))
    return ok and res or nil
end

local function safeNameToStr(val)
    if not val then return "" end
    if type(val) == "string" then return val end
    local ok, res = pcall(NameToString, val)
    return (ok and type(res) == "string") and res or tostring(val)
end

local function tdbidToStr(tdbid)
    if not tdbid then return "" end
    local ok, str = pcall(TweakDBID.ToStringDEBUG, tdbid)
    if not ok or not str or str == "" or str:find("^<TDBID:") then
        return ""
    end
    return str
end

local function getScreenSizeSafe()
    local w, h = 1920, 1080
    pcall(function()
        if GetDisplayResolution then
            local rw, rh = GetDisplayResolution()
            if type(rw) == "number" and rw > 0 then w = rw end
            if type(rh) == "number" and rh > 0 then h = rh end
        end
    end)
    return w, h
end

local function isKeyHeld(keyName)
    if not ImGui or not ImGui.IsKeyDown then return false end
    local candidates = { keyName }
    if keyName == "X" then
        candidates = { "X", "Key_X" }
    end
    for _, name in ipairs(candidates) do
        local keyCode = ImGuiKey and ImGuiKey[name] or nil
        if keyCode ~= nil then
            local ok, pressed = pcall(ImGui.IsKeyDown, keyCode)
            if ok and pressed == true then return true end
        end
    end
    return false
end

local function isKeyPressedOnce(keyName)
    if not ImGui or not ImGui.IsKeyPressed then return false end
    local candidates = { keyName }
    if keyName == "X" then
        candidates = { "X", "Key_X" }
    end
    for _, name in ipairs(candidates) do
        local keyCode = ImGuiKey and ImGuiKey[name] or nil
        if keyCode ~= nil then
            local ok, pressed = pcall(ImGui.IsKeyPressed, keyCode, false)
            if ok and pressed == true then return true end
        end
    end
    return false
end

local function playUiSound(soundName)
    pcall(function()
        local audio = Game.GetAudioSystem()
        local cn = safeCName(soundName)
        if audio and cn then
            audio:Play(cn)
        end
    end)
end

local function isPreGameMenu()
    local ok, res = pcall(function()
        local sys = Game.GetSystemRequestsHandler()
        return sys ~= nil and sys:IsPreGame()
    end)
    return ok and res == true
end

local function isInGameplay()
    local ok, res = pcall(function()
        local sys = Game.GetSystemRequestsHandler()
        if not sys or sys:IsPreGame() or sys:IsGamePaused() then
            return false
        end
        local player = Game.GetPlayer()
        return player ~= nil and IsDefined(player)
    end)
    return ok and res == true
end

local function getLocalSceneDialogState()
    local inScene = false
    local sceneKind = "none"
    pcall(function()
        local player = Game.GetPlayer()
        if not player or not IsDefined(player) then return end

        local bdBB = Game.GetBlackboardSystem():Get(GetAllBlackboardDefs().Braindance)
        if bdBB and bdBB:GetBool(GetAllBlackboardDefs().Braindance.IsActive) then
            inScene = true
            sceneKind = "cutscene"
            return
        end

        local psmBB = player:GetPlayerStateMachineBlackboard()
        if psmBB then
            local sceneTier = psmBB:GetInt(GetAllBlackboardDefs().PlayerStateMachine.SceneTier)
            if sceneTier >= 4 then
                inScene = true
                sceneKind = "cutscene"
                return
            elseif sceneTier >= 2 then
                inScene = true
                sceneKind = "dialog"
                return
            end
        end

        local uiSystem = Game.GetUISystem()
        if uiSystem and uiSystem.IsInDialog and uiSystem:IsInDialog() then
            inScene = true
            sceneKind = "dialog"
            return
        end
    end)
    return inScene, sceneKind
end

local function isInCutsceneOrBD()
    local ok, res = pcall(function()
        local player = Game.GetPlayer()
        if not player then return true end
        local psmBB = player:GetPlayerStateMachineBlackboard()
        if psmBB then
            local sceneTier = psmBB:GetInt(GetAllBlackboardDefs().PlayerStateMachine.SceneTier)
            if sceneTier >= 4 then
                return true
            end
        end
        local bdBB = Game.GetBlackboardSystem():Get(GetAllBlackboardDefs().Braindance)
        if bdBB and bdBB:GetBool(GetAllBlackboardDefs().Braindance.IsActive) then
            return true
        end
        return false
    end)
    return not ok or res == true
end

local function getDist(a, b)
    if not a or not b then return 999999.0 end
    local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function getCurrentDistrictName(pos)
    local districtName = nil
    pcall(function()
        local prevSys = Game.GetPreventionSystem()
        if prevSys and prevSys.GetCurrentDistrict then
            local distRecord = prevSys:GetCurrentDistrict()
            if distRecord and distRecord.LocalizedName then
                local loc = GetLocalizedTextByKey(distRecord:LocalizedName())
                if loc and loc ~= "" and loc ~= "None" then
                    districtName = loc
                end
            end
        end
    end)
    return (districtName and districtName ~= "") and districtName or "Найт-Сити"
end

local function getCompassDirection(playerPos, targetPos)
    local ok, angle, arrowTag, dz = pcall(function()
        local camSys = Game.GetCameraSystem()
        local camPos = camSys:GetActiveCameraWorldPosition()
        local camFwd = camSys:GetActiveCameraForward()
        local camRight = camSys:GetActiveCameraRight()

        local fx, fy = camFwd.x, camFwd.y
        local fLen = math.sqrt(fx * fx + fy * fy)
        if fLen > 0.0001 then fx, fy = fx / fLen, fy / fLen else fx, fy = 0.0, 1.0 end

        local rx, ry = camRight.x, camRight.y
        local rLen = math.sqrt(rx * rx + ry * ry)
        if rLen > 0.0001 then rx, ry = rx / rLen, ry / rLen else rx, ry = 1.0, 0.0 end

        local dx = targetPos.x - camPos.x
        local dy = targetPos.y - camPos.y
        local elev = targetPos.z - playerPos.z

        local ang = math.atan2(dx * rx + dy * ry, dx * fx + dy * fy)
        local deg = math.deg(ang)
        local tag = "^"
        if deg >= -22.5 and deg < 22.5 then tag = "^"
        elseif deg >= 22.5 and deg < 67.5 then tag = "^>"
        elseif deg >= 67.5 and deg < 112.5 then tag = ">"
        elseif deg >= 112.5 and deg < 157.5 then tag = "v>"
        elseif deg >= 157.5 or deg < -157.5 then tag = "v"
        elseif deg >= -157.5 and deg < -112.5 then tag = "<v"
        elseif deg >= -112.5 and deg < -67.5 then tag = "<"
        else tag = "<^" end

        return ang, tag, elev
    end)
    if ok then return angle, arrowTag, dz end
    return 0.0, "^", 0.0
end

local function isQuickhackEffect(effectStr)
    if not effectStr or not effectStr:find("^BaseStatusEffect%.") then return false end
    for _, pat in ipairs(QUICKHACK_PATTERNS) do
        if effectStr:find(pat, 1, true) then return true end
    end
    return false
end

local function isTransferableModSlot(slotStr)
    if not slotStr or slotStr == "" then return false end
    if slotStr:find("Receiver", 1, true) or slotStr:find("Barrel", 1, true) then return false end
    return slotStr:find("Scope", 1, true) ~= nil
        or slotStr:find("PowerModule", 1, true) ~= nil
        or slotStr:find("Magazine", 1, true) ~= nil
        or slotStr:find("Mod", 1, true) ~= nil
        or slotStr:find("FabricEnhancer", 1, true) ~= nil
end

local function formatTierLabel(quality, plus)
    local q = math.floor((quality or -1) + 0.5)
    if q < 0 then return "" end
    local p = math.floor((plus or 0) + 0.5)
    local tierNum = math.min(5, math.max(1, q + 1))
    local plusStr = (p >= 2) and "++" or ((p == 1) and "+" or "")
    return string.format("Ур. %d%s", tierNum, plusStr)
end

local function formatItemSuffix(tierLabel, partsCount)
    local tags = {}
    if tierLabel and tierLabel ~= "" then table.insert(tags, tierLabel) end
    if partsCount and partsCount > 0 then table.insert(tags, string.format("%d мод.", partsCount)) end
    if #tags == 0 then return "" end
    return " [" .. table.concat(tags, ", ") .. "]"
end

local function mountEntityToVehicle(entity, vehicle, slotName)
    pcall(function()
        if not entity or not IsDefined(entity) or not vehicle or not IsDefined(vehicle) then return end
        local mountData = MountEventData.new()
        mountData.slotName = safeCName(slotName)
        mountData.mountParentEntityId = vehicle:GetEntityID()
        mountData.isInstant = true
        mountData.ignoreHLS = true

        local evt = MountEvent.new()
        evt.slotName = safeCName(slotName)
        evt.mountData = mountData
        entity:QueueEvent(evt)
    end)
end

local function unmountEntityFromVehicle(entity)
    pcall(function()
        if not entity or not IsDefined(entity) then return end
        entity:QueueEvent(UnmountEvent.new())
    end)
end

local function isAnyPeerNpc(entity)
    if not entity or not IsDefined(entity) then return false end
    local ok, h = pcall(function() return entity:GetEntityID().hash end)
    if not ok or not h then return false end
    for _, peer in pairs(CyberCoop.peers) do
        if peer.npc and IsDefined(peer.npc) then
            local ok2, nh = pcall(function() return peer.npc:GetEntityID().hash end)
            if ok2 and nh == h then return true end
        end
    end
    return false
end

local function isProtectedBossOrQuestNPC(npc)
    if not npc or not IsDefined(npc) then return true end
    local protected = false
    pcall(function()
        if npc.IsBoss and npc:IsBoss() then
            protected = true
            return
        end
        if npc.IsQuest and npc:IsQuest() then
            protected = true
            return
        end
        if npc.IsCrowd and npc:IsCrowd() then
            protected = true
            return
        end
        if npc.IsVendor and npc:IsVendor() then
            protected = true
            return
        end
        local recStr = string.lower(tdbidToStr(npc:GetRecordID()))
        if recStr == "" or not recStr:find("^character%.") then
            protected = true
            return
        end
        for _, pat in ipairs(PROTECTED_BOSS_RECORD_PATTERNS) do
            if recStr:find(pat, 1, true) then
                protected = true
                return
            end
        end
    end)
    return protected
end

-- Строго выбирает ближайшего живого враждебного NPC к указанной точке pos
local function findEnemyNear(pos, radius, expectedRecord)
    local bestTarget = nil
    if not pos then return nil end
    pcall(function()
        local player = Game.GetPlayer()
        if not player or not IsDefined(player) then return end
        local ts = Game.GetTargetingSystem()
        if not ts then return end

        local maxR = radius or 2.5
        local pPos = player:GetWorldPosition()
        local query = TSQ_NPC()
        query.maxDistance = math.max(maxR, getDist(pPos, pos) + maxR + 5.0)
        local ok, parts = ts:GetTargetParts(player, query)
        if not ok or not parts then return end

        local bestDist = maxR
        for _, part in ipairs(parts) do
            local comp = part and part:GetComponent()
            local obj = comp and comp:GetEntity() or nil
            if obj and IsDefined(obj) and obj:IsNPC() and not obj:IsDead() and not isAnyPeerNpc(obj) then
                if obj:GetAttitudeTowards(player) == EAIAttitude.AIA_Hostile then
                    local okRec = true
                    if expectedRecord and expectedRecord ~= "" then
                        okRec = (tdbidToStr(obj:GetRecordID()) == expectedRecord)
                    end
                    if okRec then
                        local d = getDist(obj:GetWorldPosition(), pos)
                        if d <= bestDist then
                            bestDist = d
                            bestTarget = obj
                        end
                    end
                end
            end
        end
    end)
    return bestTarget
end

local function findDeviceNear(pos, radius)
    local bestDev = nil
    pcall(function()
        local player = Game.GetPlayer()
        if not player then return end
        local ts = Game.GetTargetingSystem()
        local query = TSQ_ALL()
        query.maxDistance = radius or 4.5
        local ok, parts = ts:GetTargetParts(player, query)
        if not ok or not parts then return end

        local bestDist = radius or 4.5
        for _, part in ipairs(parts) do
            local obj = part:GetComponent():GetEntity()
            if obj and obj:IsDevice() then
                local d = getDist(obj:GetWorldPosition(), pos)
                if d < bestDist then
                    bestDist = d
                    bestDev = obj
                end
            end
        end
    end)
    return bestDev
end

local function registerWorldMappin(pos)
    local mappinID = nil
    pcall(function()
        local data = MappinData.new()
        data.mappinType = safeTDBID("Mappins.DefaultStaticMappin")
        data.variant = gamedataMappinVariant.CustomPositionVariant
        data.visibleThroughWalls = true
        mappinID = Game.GetMappinSystem():RegisterMappin(data, pos)
    end)
    return mappinID
end

local function unregisterWorldMappin(mappinID)
    if not mappinID then return end
    pcall(function()
        Game.GetMappinSystem():UnregisterMappin(mappinID)
    end)
end

local function makePositionSpec(vec4)
    local posSpec = AIPositionSpec.new()
    local wp = WorldPosition.new()
    wp:SetVector4(vec4)
    posSpec:SetWorldPosition(wp)
    return posSpec
end

local function resolveValidAppearanceForRecord(recName, fallbackGender)
    local chosenApp = nil
    pcall(function()
        local rec = TweakDB:GetRecord(recName)
        if rec and rec.GetAppearance then
            local appCName = rec:GetAppearance()
            local appStr = safeNameToStr(appCName)
            if appStr ~= "" and appStr ~= "None" then
                chosenApp = appStr
            end
        end
    end)
    if chosenApp then
        return chosenApp
    end
    local g = (fallbackGender == "Female") and "Female" or "Male"
    return CyberCoop.appearances[g] or "v_mal_body_default"
end

local function forceEntityOpaqueAndVisible(ent)
    if not ent or not IsDefined(ent) then return end
    pcall(function()
        if ent.ToggleVisibility then
            ent:ToggleVisibility(true, false)
        end
    end)
    pcall(function()
        if ent.IsHidden and ent:IsHidden() and ent.SetHidden then
            ent:SetHidden(false)
        end
    end)
    pcall(function()
        StatusEffectHelper.RemoveStatusEffect(ent, safeTDBID("BaseStatusEffect.OpticalCamo"))
        StatusEffectHelper.RemoveStatusEffect(ent, safeTDBID("BaseStatusEffect.Cloak"))
        StatusEffectHelper.RemoveStatusEffect(ent, safeTDBID("BaseStatusEffect.Invisibility"))
    end)
end

local function resolveFirearmTDBID(weaponStr, forceGun)
    if weaponStr and weaponStr ~= "" and not weaponStr:find("fists", 1, true) and not weaponStr:find("melee", 1, true) then
        return weaponStr
    end
    if forceGun then
        return CyberCoop.defaultGunTDBID
    end
    return weaponStr or ""
end

-- Сбор снапшота характеристик и прогресса локального персонажа
function CyberCoop:BuildPlayerSnapshot()
    if not isInGameplay() then return nil end
    local ok, snap = pcall(function()
        local player = Game.GetPlayer()
        if not player or not IsDefined(player) then return nil end

        local entID = player:GetEntityID()
        local statsSys = Game.GetStatsSystem()
        local statPools = Game.GetStatPoolsSystem()
        local pos = player:GetWorldPosition()

        local level = math.max(1, math.floor((statsSys:GetStatValue(entID, gamedataStatType.Level) or 1) + 0.5))
        local streetCred = math.max(1, math.floor((statsSys:GetStatValue(entID, gamedataStatType.StreetCred) or 1) + 0.5))
        local maxHp = math.max(1, math.floor((statsSys:GetStatValue(entID, gamedataStatType.Health) or 100) + 0.5))
        local curHp = math.max(0, math.floor((statPools:GetStatPoolValue(entID, gamedataStatPoolType.Health, false) or maxHp) + 0.5))
        local armor = math.max(0, math.floor((statsSys:GetStatValue(entID, gamedataStatType.Armor) or 0) + 0.5))

        local body = math.floor((statsSys:GetStatValue(entID, gamedataStatType.Strength) or 3) + 0.5)
        local reflexes = math.floor((statsSys:GetStatValue(entID, gamedataStatType.Reflexes) or 3) + 0.5)
        local tech = math.floor((statsSys:GetStatValue(entID, gamedataStatType.TechnicalAbility) or 3) + 0.5)
        local intelligence = math.floor((statsSys:GetStatValue(entID, gamedataStatType.Intelligence) or 3) + 0.5)
        local cool = math.floor((statsSys:GetStatValue(entID, gamedataStatType.Cool) or 3) + 0.5)
        local relic = math.floor((statsSys:GetStatValue(entID, gamedataStatType.Espionage) or 0) + 0.5)

        local eddies = self:GetPlayerEddies()
        local district = getCurrentDistrictName(pos)

        local weaponName = "Без оружия"
        pcall(function()
            local weapon = Game.GetTransactionSystem():GetItemInSlot(player, safeTDBID("AttachmentSlots.WeaponRight"))
            if weapon then
                local wTdbid = weapon:GetItemID():GetTDBID()
                local rec = TweakDBInterface.GetItemRecord(wTdbid)
                if rec then
                    local loc = GetLocalizedTextByKey(rec:DisplayName())
                    if loc and loc ~= "" and loc ~= "None" then
                        weaponName = loc
                    else
                        weaponName = tdbidToStr(wTdbid)
                    end
                end
            end
        end)

        local questTitle = self.remoteQuestTitle or "Свободное исследование"
        pcall(function()
            local jm = Game.GetJournalManager()
            local tracked = jm:GetTrackedEntry()
            if tracked then
                local parent = jm:GetParentEntry(tracked)
                if parent and parent.GetTitle then
                    local t = GetLocalizedText(parent:GetTitle(jm))
                    if t and t ~= "" then questTitle = t end
                end
            end
        end)

        return {
            name = self:GetLocalDisplayName(),
            role = self.isHost and "Хост" or "Клиент",
            level = level,
            streetCred = streetCred,
            curHp = curHp,
            maxHp = maxHp,
            armor = armor,
            body = body,
            reflexes = reflexes,
            tech = tech,
            intelligence = intelligence,
            cool = cool,
            relic = relic,
            eddies = eddies,
            district = district,
            weaponName = weaponName,
            questTitle = questTitle,
            x = pos.x,
            y = pos.y,
            z = pos.z,
            updatedAt = os.date("%H:%M:%S")
        }
    end)
    if ok and snap then
        self.localSnapshot = snap
        return snap
    end
    return nil
end

function CyberCoop:SendPlayerSnapshot(silent)
    local snap = self:BuildPlayerSnapshot()
    if not snap then return end
    if not self.connected then
        if not silent then
            self:PushChatMessage("Система", "Снапшот обновлён локально (подключитесь к серверу для отправки).", true)
        end
        return
    end
    self:SendPacket({
        type = "player_snapshot",
        snapshot = snap
    })
    if not silent then
        playUiSound("ui_jingle_quest_update")
        self:PushChatMessage("Система", string.format("Снапшот прогресса отправлен (Ур. %d, Реп. %d, %d €$).", snap.level, snap.streetCred, snap.eddies), true)
    end
end

function CyberCoop:HandlePlayerSnapshotPacket(peerKey, data)
    if not data or type(data.snapshot) ~= "table" then return end
    local snap = data.snapshot
    local displayName = self.echoTestMode and "Эхо-напарник" or (snap.name or data.senderName or "Напарник")
    self:OnPeerJoined(peerKey, displayName)
    local peer = self.peers[peerKey]
    if not peer then return end

    snap.receivedAt = os.date("%H:%M:%S")
    peer.snapshot = snap
    if not self.echoTestMode then
        self:PushChatMessage("Система", string.format("Получен снапшот от %s: Ур. %d, Реп. %d, %d €$ (%s).", peer.name, snap.level or 1, snap.streetCred or 1, snap.eddies or 0, snap.district or "Найт-Сити"), false, true)
    end
end

-- Кооп-чекпоинт сессии (сохранение общей точки сбора/прогресса хостом и возврат отряда)
function CyberCoop:ClearSessionCheckpointMappin()
    if self.checkpointMappinID then
        unregisterWorldMappin(self.checkpointMappinID)
        self.checkpointMappinID = nil
    end
end

function CyberCoop:ClearSessionCheckpoint(broadcastToPeers)
    self:ClearSessionCheckpointMappin()
    self.sessionCheckpoint = nil
    self:SaveConfig()
    playUiSound("ui_menu_map_pin_off")
    self:PushChatMessage("Чекпоинт", "Сохранённый кооп-чекпоинт удалён.", true)
    if broadcastToPeers and self.isHost and self.connected and not self.echoTestMode then
        self:SendPacket({ type = "clear_coop_checkpoint" })
    end
end

function CyberCoop:ApplySessionCheckpoint(cp, announce)
    if not cp or type(cp.x) ~= "number" or type(cp.y) ~= "number" or type(cp.z) ~= "number" then return end
    self:ClearSessionCheckpointMappin()
    self.sessionCheckpoint = {
        x = cp.x,
        y = cp.y,
        z = cp.z,
        yaw = cp.yaw or 0.0,
        district = cp.district or "Найт-Сити",
        questTitle = cp.questTitle or "Свободное исследование",
        savedBy = cp.savedBy or "Хост",
        savedAt = cp.savedAt or os.date("%H:%M:%S")
    }
    if isInGameplay() then
        local markerPos = Vector4.new(self.sessionCheckpoint.x, self.sessionCheckpoint.y, self.sessionCheckpoint.z + 1.4, 1.0)
        self.checkpointMappinID = registerWorldMappin(markerPos)
    end
    if announce then
        playUiSound("ui_jingle_quest_update")
        self:PushChatMessage("Чекпоинт", string.format("Точка сбора обновлена (%s — %s, %s).", self.sessionCheckpoint.district, self.sessionCheckpoint.questTitle, self.sessionCheckpoint.savedAt), false, true)
    end
end

function CyberCoop:SaveSessionCheckpoint()
    if not self.isHost then
        self:PushChatMessage("Чекпоинт", "Сохранять общий чекпоинт может только хост сессии.", true)
        return
    end
    if not isInGameplay() or isInCutsceneOrBD() then return end

    pcall(function()
        local player = Game.GetPlayer()
        if not player then return end
        local pos = player:GetWorldPosition()
        local yaw = player:GetWorldYaw()
        local district = getCurrentDistrictName(pos)

        local questTitle = self.remoteQuestTitle or "Свободное исследование"
        pcall(function()
            local jm = Game.GetJournalManager()
            local tracked = jm:GetTrackedEntry()
            if tracked then
                local parent = jm:GetParentEntry(tracked)
                if parent and parent.GetTitle then
                    local t = GetLocalizedText(parent:GetTitle(jm))
                    if t and t ~= "" then questTitle = t end
                end
            end
        end)

        local cp = {
            x = pos.x,
            y = pos.y,
            z = pos.z + 0.15,
            yaw = yaw,
            district = district,
            questTitle = questTitle,
            savedBy = self:GetLocalDisplayName(),
            savedAt = os.date("%H:%M:%S")
        }

        self:ApplySessionCheckpoint(cp, false)
        self:SaveConfig()
        playUiSound("ui_jingle_quest_update")
        self:PushChatMessage("Чекпоинт", string.format("Кооп-чекпоинт сохранён: %s (%s).", district, questTitle), true)

        if self.connected then
            self:SendPacket({
                type = "coop_checkpoint",
                checkpoint = cp
            })
        end
    end)
end

function CyberCoop:TeleportSelfToCheckpoint()
    local cp = self.sessionCheckpoint
    if not cp then
        self:PushChatMessage("Чекпоинт", "Кооп-чекпоинт ещё не сохранён.", true)
        return
    end
    if not isInGameplay() or isInCutsceneOrBD() or self.isDowned then return end

    pcall(function()
        local player = Game.GetPlayer()
        if not player then return end
        if Game.GetMountedVehicle(player) then
            unmountEntityFromVehicle(player)
        end
        self.isRidingAsPassenger = false
        self.passengerTargetKey = nil

        local offsetX, offsetY = 0.0, 0.0
        if not self.isHost then
            local hash = 0
            local idStr = ensureLocalPlayerId()
            for i = 1, #idStr do
                hash = (hash + string.byte(idStr, i)) % 4
            end
            local slotOff = ECHO_OFFSETS[(hash % #ECHO_OFFSETS) + 1]
            offsetX, offsetY = slotOff.x * 0.75, slotOff.y * 0.75
        end

        local dest = Vector4.new(cp.x + offsetX, cp.y + offsetY, cp.z + 0.15, 1.0)
        local rot = EulerAngles.new(0, 0, cp.yaw or 0.0)
        Game.GetTeleportationFacility():Teleport(player, dest, rot)
        playUiSound("ui_jingle_quest_update")
        self:PushChatMessage("Чекпоинт", string.format("Возврат на кооп-чекпоинт (%s).", cp.district), true)
    end)
end

function CyberCoop:RecallSquadToCheckpoint()
    if not self.isHost then return end
    if not self.sessionCheckpoint then
        self:PushChatMessage("Чекпоинт", "Сначала сохраните кооп-чекпоинт.", true)
        return
    end
    self:TeleportSelfToCheckpoint()
    if self.connected then
        self:SendPacket({
            type = "coop_checkpoint_recall",
            checkpoint = self.sessionCheckpoint
        })
    end
end

function CyberCoop:HandleCoopCheckpointPacket(data)
    if self.echoTestMode then return end
    if not data or type(data.checkpoint) ~= "table" then return end
    self:ApplySessionCheckpoint(data.checkpoint, true)
end

function CyberCoop:HandleCoopCheckpointRecallPacket(data)
    if self.echoTestMode then return end
    if data and type(data.checkpoint) == "table" then
        self:ApplySessionCheckpoint(data.checkpoint, false)
    end
    self:TeleportSelfToCheckpoint()
end

function CyberCoop:GetEffectiveEnemyMultiplier()
    local mode = self.enemyScaleMode or "auto"
    if mode == "x3" then
        return 3
    elseif mode == "x2" then
        return 2
    elseif mode == "off" then
        return 1
    end
    local totalPlayers = 1 + self:GetOnlinePeerCount()
    if totalPlayers >= 3 then
        return 3
    elseif totalPlayers == 2 then
        return 2
    end
    return 1
end

function CyberCoop:GetEnemyScaleModeLabel()
    local mode = self.enemyScaleMode or "auto"
    if mode == "x2" then return "Удвоение (x2)"
    elseif mode == "x3" then return "Утроение (x3)"
    elseif mode == "off" then return "Выкл (x1)"
    end
    return string.format("Авто (сейчас x%d)", self:GetEffectiveEnemyMultiplier())
end

function CyberCoop:IsExtraEnemyEntity(entity)
    if not entity or not IsDefined(entity) then return false end
    local ok, h = pcall(function() return entity:GetEntityID().hash end)
    if not ok or not h then return false end
    for _, item in ipairs(self.extraEnemies) do
        if item.resolvedHash == h then
            return true
        end
    end
    return false
end

function CyberCoop:GetExtraEnemyKeyByEntity(entity)
    if not entity or not IsDefined(entity) then return "" end
    local ok, h = pcall(function() return entity:GetEntityID().hash end)
    if not ok or not h then return "" end
    for _, item in ipairs(self.extraEnemies) do
        if item.resolvedHash == h then
            return item.key or ""
        end
    end
    return ""
end

function CyberCoop:FindExtraEnemyByKey(cloneKey)
    if not cloneKey or cloneKey == "" then return nil end
    for _, item in ipairs(self.extraEnemies) do
        if item.key == cloneKey then
            if not item.npc or not IsDefined(item.npc) then
                if item.entityID then
                    pcall(function()
                        local ent = Game.FindEntityByID(item.entityID)
                        if ent and IsDefined(ent) then
                            item.npc = ent
                            item.resolvedHash = ent:GetEntityID().hash
                            forceEntityOpaqueAndVisible(ent)
                        end
                    end)
                end
            end
            if item.npc and IsDefined(item.npc) and not item.npc:IsDead() then
                return item.npc
            end
        end
    end
    return nil
end

local function resolveSyncedEnemy(data, defaultRadius)
    if not data then return nil end
    if data.cloneKey and data.cloneKey ~= "" then
        local clonedNpc = CyberCoop:FindExtraEnemyByKey(data.cloneKey)
        if clonedNpc then return clonedNpc end
    end
    local targetPos = Vector4.new(data.x or 0, data.y or 0, data.z or 0, 1.0)
    local r = defaultRadius or 2.2
    if data.record and data.record ~= "" then
        local sameRecord = findEnemyNear(targetPos, r, data.record)
        if sameRecord then return sameRecord end
    end
    return findEnemyNear(targetPos, math.min(r, 1.5), nil)
end

function CyberCoop:SpawnExtraEnemyClone(recordStr, pos, yaw, cloneKey)
    if not recordStr or recordStr == "" or not pos then return nil end
    if #self.extraEnemies >= self.maxExtraEnemies then return nil end
    local spawnedID = nil
    pcall(function()
        local rec = TweakDB:GetRecord(recordStr)
        if not rec then return end
        local spec = DynamicEntitySpec.new()
        spec.recordID = safeTDBID(recordStr)
        local appStr = resolveValidAppearanceForRecord(recordStr, "Male")
        if appStr and appStr ~= "" and appStr ~= "v_mal_body_default" then
            spec.appearance = appStr
        end
        spec.position = Vector4.new(pos.x, pos.y, pos.z, 1.0)
        spec.orientation = EulerAngles.new(0, 0, yaw or 0):ToQuat()
        spec.persistState = false
        spec.persistSpawn = false
        spec.tags = { safeCName("CyberCoopExtraEnemy") }

        spawnedID = Game.GetDynamicEntitySystem():CreateEntity(spec)
        if spawnedID then
            table.insert(self.extraEnemies, {
                key = cloneKey or "",
                entityID = spawnedID,
                resolvedHash = nil,
                npc = nil,
                spawnPos = Vector4.new(pos.x, pos.y, pos.z, 1.0),
                age = 0.0,
                combatApplied = false
            })
        end
    end)
    return spawnedID
end

function CyberCoop:ClearAllExtraEnemies(broadcastToPeers)
    for _, item in ipairs(self.extraEnemies) do
        if item.entityID then
            pcall(function()
                Game.GetDynamicEntitySystem():DeleteEntity(item.entityID)
            end)
        end
    end
    self.extraEnemies = {}
    self.duplicatedSourceHashes = {}
    if broadcastToPeers and self.isHost and self.connected and not self.echoTestMode then
        self:SendPacket({ type = "clear_extra_enemies" })
    end
end

function CyberCoop:UpdateExtraEnemies(dt)
    if not isInGameplay() or isInCutsceneOrBD() then
        if #self.extraEnemies > 0 then
            self:ClearAllExtraEnemies(false)
        end
        return
    end

    local player = Game.GetPlayer()
    local playerPos = player and player:GetWorldPosition() or nil

    for i = #self.extraEnemies, 1, -1 do
        local item = self.extraEnemies[i]
        item.age = (item.age or 0) + dt

        if not item.npc or not IsDefined(item.npc) then
            if item.entityID then
                pcall(function()
                    local ent = Game.FindEntityByID(item.entityID)
                    if ent and IsDefined(ent) then
                        item.npc = ent
                        item.resolvedHash = ent:GetEntityID().hash
                        forceEntityOpaqueAndVisible(ent)
                    end
                end)
            end
        end

        local shouldDelete = false
        if item.npc and IsDefined(item.npc) then
            pcall(function()
                if not item.combatApplied then
                    local attAgent = item.npc:GetAttitudeAgent()
                    if attAgent then
                        attAgent:SetAttitudeTowards(player:GetAttitudeAgent(), EAIAttitude.AIA_Hostile)
                    end
                    NPCPuppet.ChangeHighLevelState(item.npc, gamedataNPCHighLevelState.Combat)
                    item.combatApplied = true
                end
                if item.npc:IsDead() and item.age > 25.0 then
                    shouldDelete = true
                elseif playerPos and getDist(playerPos, item.npc:GetWorldPosition()) > 95.0 then
                    shouldDelete = true
                end
            end)
        elseif item.age > 8.0 then
            shouldDelete = true
        end

        if shouldDelete then
            if item.entityID then
                pcall(function() Game.GetDynamicEntitySystem():DeleteEntity(item.entityID) end)
            end
            table.remove(self.extraEnemies, i)
        end
    end

    if not self.isHost then return end

    local mult = self:GetEffectiveEnemyMultiplier()
    if mult <= 1 then
        if #self.extraEnemies > 0 then
            self:ClearAllExtraEnemies(true)
        end
        return
    end

    if not player or not player:IsInCombat() then
        self.enemyCleanupTimer = self.enemyCleanupTimer + dt
        if self.enemyCleanupTimer >= 12.0 and #self.extraEnemies > 0 then
            self.enemyCleanupTimer = 0.0
            self:ClearAllExtraEnemies(true)
        end
        return
    end
    self.enemyCleanupTimer = 0.0

    self.enemyScanTimer = self.enemyScanTimer + dt
    if self.enemyScanTimer < self.enemyScanInterval then return end
    self.enemyScanTimer = 0.0

    if #self.extraEnemies >= self.maxExtraEnemies then return end

    pcall(function()
        local ts = Game.GetTargetingSystem()
        local query = TSQ_NPC()
        query.maxDistance = 40.0
        local ok, parts = ts:GetTargetParts(player, query)
        if not ok or not parts then return end

        local clonesToAdd = mult - 1
        for _, part in ipairs(parts) do
            if #self.extraEnemies >= self.maxExtraEnemies then break end
            local obj = part:GetComponent():GetEntity()
            if obj and obj:IsNPC() and not obj:IsDead() then
                local h = obj:GetEntityID().hash
                if h and not self.duplicatedSourceHashes[h]
                    and not isAnyPeerNpc(obj)
                    and not self:IsExtraEnemyEntity(obj)
                    and not isProtectedBossOrQuestNPC(obj)
                then
                    local isHostile = (obj:GetAttitudeTowards(player) == EAIAttitude.AIA_Hostile)
                    local npcInCombat = false
                    pcall(function() npcInCombat = obj:IsInCombat() == true end)

                    if isHostile and npcInCombat then
                        self.duplicatedSourceHashes[h] = true
                        local recStr = tdbidToStr(obj:GetRecordID())
                        local basePos = obj:GetWorldPosition()
                        local baseYaw = obj:GetWorldYaw()

                        for cIdx = 1, clonesToAdd do
                            if #self.extraEnemies >= self.maxExtraEnemies then break end
                            local off = CLONE_SPAWN_OFFSETS[((cIdx - 1) % #CLONE_SPAWN_OFFSETS) + 1]
                            local spawnVec = Vector4.new(basePos.x + off.x, basePos.y + off.y, basePos.z + off.z, 1.0)
                            local cloneKey = string.format("%s_%d", tostring(h), cIdx)
                            local spawned = self:SpawnExtraEnemyClone(recStr, spawnVec, baseYaw, cloneKey)
                            if spawned and self.connected and not self.echoTestMode then
                                self:SendPacket({
                                    type = "spawn_extra_enemy",
                                    cloneKey = cloneKey,
                                    record = recStr,
                                    x = spawnVec.x,
                                    y = spawnVec.y,
                                    z = spawnVec.z,
                                    yaw = baseYaw
                                })
                            end
                        end
                    end
                end
            end
        end
    end)
end

function CyberCoop:HandleSpawnExtraEnemyPacket(data)
    if self.isHost or self.echoTestMode then return end
    if not isInGameplay() or isInCutsceneOrBD() then return end
    if not data.record or data.record == "" then return end
    local key = data.cloneKey or ""
    if key ~= "" then
        for _, item in ipairs(self.extraEnemies) do
            if item.key == key then return end
        end
    end
    local pos = Vector4.new(data.x or 0, data.y or 0, data.z or 0, 1.0)
    self:SpawnExtraEnemyClone(data.record, pos, data.yaw or 0, key)
end

function CyberCoop:CleanupEnemyHpTables(nowClock)
    for k, expTime in pairs(self.ignoreEnemyHpUntil) do
        if expTime <= nowClock then
            self.ignoreEnemyHpUntil[k] = nil
        end
    end
    for k, sentTime in pairs(self.lastEnemyHpSentAt) do
        if (nowClock - sentTime) > 15.0 then
            self.lastEnemyHpSentAt[k] = nil
        end
    end
end

function CyberCoop:TrySendEnemyHp(npc)
    if not self.connected or not isInGameplay() or self.enemyDamageSyncCooldown > 0 then return end
    if not npc or not IsDefined(npc) or not npc:IsNPC() or npc:IsDead() or npc:IsBoss() then return end
    if isAnyPeerNpc(npc) then return end

    pcall(function()
        local player = Game.GetPlayer()
        if not player or npc:GetAttitudeTowards(player) ~= EAIAttitude.AIA_Hostile then return end

        local entID = npc:GetEntityID()
        local hKey = tostring(entID.hash)
        local now = os.clock()

        if self.ignoreEnemyHpUntil[hKey] and self.ignoreEnemyHpUntil[hKey] > now then
            return
        end
        if self.lastEnemyHpSentAt[hKey] and (now - self.lastEnemyHpSentAt[hKey]) < 0.2 then
            return
        end

        local hpPct = Game.GetStatPoolsSystem():GetStatPoolValue(entID, gamedataStatPoolType.Health, true)
        if not hpPct or hpPct <= 0 or hpPct >= 99.9 then return end

        local pos = npc:GetWorldPosition()
        local recStr = tdbidToStr(npc:GetRecordID())
        local cloneKey = self:GetExtraEnemyKeyByEntity(npc)
        self.lastEnemyHpSentAt[hKey] = now
        self.enemyDamageSyncCooldown = 0.08
        self:SendPacket({
            type = "enemy_hp",
            cloneKey = cloneKey,
            x = pos.x,
            y = pos.y,
            z = pos.z,
            hp = hpPct,
            record = recStr
        })
    end)
end

function CyberCoop:HandleEnemyHpPacket(data)
    if self.echoTestMode then return end
    if not data or type(data.hp) ~= "number" or data.hp <= 0 then return end

    local enemy = resolveSyncedEnemy(data, 2.2)
    if not enemy or not IsDefined(enemy) or enemy:IsDead() or enemy:IsBoss() then return end

    pcall(function()
        local statPools = Game.GetStatPoolsSystem()
        local entID = enemy:GetEntityID()
        local curHp = statPools:GetStatPoolValue(entID, gamedataStatPoolType.Health, true)
        if curHp and curHp > (data.hp + 0.5) then
            local hKey = tostring(entID.hash)
            self.ignoreEnemyHpUntil[hKey] = os.clock() + 0.15
            statPools:RequestSettingStatPoolValue(entID, gamedataStatPoolType.Health, data.hp, Game.GetPlayer(), true)
        end
    end)
end

function CyberCoop:ResolvePeerKey(data)
    if self.echoTestMode then
        return "echo_1"
    end
    if data and type(data.senderId) == "string" and data.senderId ~= "" then
        return data.senderId
    end
    if data and type(data.name) == "string" and data.name ~= "" then
        return "name:" .. data.name
    end
    return "peer_default"
end

function CyberCoop:GetOrCreatePeer(peerKey, name)
    if not peerKey or peerKey == "" then return nil end
    local peer = self.peers[peerKey]
    if not peer then
        local onlineCount = self:GetOnlinePeerCount()
        if not self.peers[peerKey] and onlineCount >= (self.maxPlayers - 1) then
            return nil
        end
        peer = {
            key = peerKey,
            name = (name and name ~= "") and name or "Напарник",
            online = false,
            lastPacketTime = 0.0,
            entityID = nil,
            npc = nil,
            gender = nil,
            lastPos = nil,
            lastWeaponTDBID = "",
            remoteGear = nil,
            snapshot = nil,
            hp = 100,
            maxHp = 100,
            hpPct = 100,
            armor = 0,
            inCombat = false,
            inScene = false,
            sceneKind = "none",
            loco = "idle",
            lastStance = "",
            lastAction = "none",
            inVeh = false,
            isDowned = false,
            defeatedApplied = false,
            vehEntityID = nil,
            veh = nil,
            vehRecord = "",
            mountedSlot = nil,
            moveCooldown = 0.0,
            actionCooldown = 0.0,
            mappinID = nil
        }
        self.peers[peerKey] = peer
        table.insert(self.peerOrder, peerKey)
        if self.selectedTradePeerKey == "" then
            self.selectedTradePeerKey = peerKey
        end
    elseif name and name ~= "" then
        peer.name = name
    end
    return peer
end

function CyberCoop:GetOnlinePeers()
    local list = {}
    for _, key in ipairs(self.peerOrder) do
        local p = self.peers[key]
        if p and p.online then
            table.insert(list, p)
        end
    end
    return list
end

function CyberCoop:GetOnlinePeerCount()
    return #self:GetOnlinePeers()
end

function CyberCoop:GetSelectedTradePeer()
    if self.selectedTradePeerKey ~= "" and self.peers[self.selectedTradePeerKey] and self.peers[self.selectedTradePeerKey].online then
        return self.peers[self.selectedTradePeerKey]
    end
    local online = self:GetOnlinePeers()
    if #online > 0 then
        self.selectedTradePeerKey = online[1].key
        return online[1]
    end
    return nil
end

function CyberCoop:GetEchoOffset(peerKey)
    local idx = 1
    for i, k in ipairs(self.peerOrder) do
        if k == peerKey then
            idx = i
            break
        end
    end
    return ECHO_OFFSETS[((idx - 1) % #ECHO_OFFSETS) + 1]
end

function CyberCoop:SetEchoTestMode(enabled)
    local nextVal = (enabled == true)
    if self.echoTestMode == nextVal then return end
    self.echoTestMode = nextVal
    self.debugLoggedState = false
    self.pendingSummon = nil
    self:ClearAllExtraEnemies(false)
    self:ResetAllPeers()
    if self.connected then
        self.lastGearSignature = ""
        self.snapshotSentOnConnect = true
        self:SendPacket({ type = "hello", name = self:GetLocalDisplayName() })
        self:SendPlayerSnapshot(true)
    end
end

function CyberCoop:StartCoopFromMenu()
    self.openWindowAfterLoad = true
    local loaded = false
    pcall(function()
        local sys = Game.GetSystemRequestsHandler()
        if sys and sys.LoadLastCheckpoint then
            sys:LoadLastCheckpoint(false)
            loaded = true
        end
    end)
    if not loaded then
        self.showUI = true
    end
end

function CyberCoop:GetLocalDisplayName()
    local clean = (self.playerName or ""):gsub("[\r\n]+", " "):match("^%s*(.-)%s*$")
    return clean == "" and "Ви" or clean
end

function CyberCoop:SaveConfig()
    pcall(function()
        local cfg = {
            playerId = ensureLocalPlayerId(),
            playerName = self:GetLocalDisplayName(),
            host = self.host,
            port = self.port,
            isHost = self.isHost,
            autoConnect = self.autoConnect,
            autoReconnect = self.autoReconnect,
            echoTestMode = self.echoTestMode,
            enemyScaleMode = self.enemyScaleMode,
            showBuddyHUD = self.showBuddyHUD,
            showBuddyOnMap = self.showBuddyOnMap,
            alwaysShowChat = self.alwaysShowChat,
            pingKeyEnabled = self.pingKeyEnabled,
            summonKeyEnabled = self.summonKeyEnabled,
            quickChatKeyEnabled = self.quickChatKeyEnabled,
            radioKeysEnabled = self.radioKeysEnabled,
            sessionCheckpoint = self.sessionCheckpoint
        }
        local ok, encoded = pcall(json.encode, cfg)
        if ok and encoded then
            local file = io.open(self.configFile, "w")
            if file then
                file:write(encoded)
                file:close()
            end
        end
    end)
end

function CyberCoop:LoadConfig()
    pcall(function()
        local file = io.open(self.configFile, "r")
        if not file then
            ensureLocalPlayerId()
            self:SaveConfig()
            return
        end
        local content = file:read("*a")
        file:close()
        if not content or content == "" then
            ensureLocalPlayerId()
            return
        end

        local ok, cfg = pcall(json.decode, content)
        if ok and type(cfg) == "table" then
            if type(cfg.playerId) == "string" and cfg.playerId ~= "" then self.playerId = cfg.playerId end
            if type(cfg.playerName) == "string" and cfg.playerName ~= "" then self.playerName = cfg.playerName end
            if type(cfg.host) == "string" and cfg.host ~= "" then self.host = cfg.host end
            if type(cfg.port) == "number" and cfg.port > 0 and cfg.port <= 65535 then self.port = math.floor(cfg.port) end
            if type(cfg.isHost) == "boolean" then self.isHost = cfg.isHost end
            if type(cfg.autoConnect) == "boolean" then self.autoConnect = cfg.autoConnect end
            if type(cfg.autoReconnect) == "boolean" then self.autoReconnect = cfg.autoReconnect end
            if type(cfg.echoTestMode) == "boolean" then self.echoTestMode = cfg.echoTestMode end
            if type(cfg.enemyScaleMode) == "string" and (cfg.enemyScaleMode == "off" or cfg.enemyScaleMode == "auto" or cfg.enemyScaleMode == "x2" or cfg.enemyScaleMode == "x3") then
                self.enemyScaleMode = cfg.enemyScaleMode
            end
            if type(cfg.showBuddyHUD) == "boolean" then self.showBuddyHUD = cfg.showBuddyHUD end
            if type(cfg.showBuddyOnMap) == "boolean" then self.showBuddyOnMap = cfg.showBuddyOnMap end
            if type(cfg.alwaysShowChat) == "boolean" then self.alwaysShowChat = cfg.alwaysShowChat end
            if type(cfg.pingKeyEnabled) == "boolean" then self.pingKeyEnabled = cfg.pingKeyEnabled end
            if type(cfg.summonKeyEnabled) == "boolean" then self.summonKeyEnabled = cfg.summonKeyEnabled end
            if type(cfg.quickChatKeyEnabled) == "boolean" then self.quickChatKeyEnabled = cfg.quickChatKeyEnabled end
            if type(cfg.radioKeysEnabled) == "boolean" then self.radioKeysEnabled = cfg.radioKeysEnabled end
            if type(cfg.sessionCheckpoint) == "table"
                and type(cfg.sessionCheckpoint.x) == "number"
                and type(cfg.sessionCheckpoint.y) == "number"
                and type(cfg.sessionCheckpoint.z) == "number"
            then
                self.sessionCheckpoint = {
                    x = cfg.sessionCheckpoint.x,
                    y = cfg.sessionCheckpoint.y,
                    z = cfg.sessionCheckpoint.z,
                    yaw = type(cfg.sessionCheckpoint.yaw) == "number" and cfg.sessionCheckpoint.yaw or 0.0,
                    district = type(cfg.sessionCheckpoint.district) == "string" and cfg.sessionCheckpoint.district or "Найт-Сити",
                    questTitle = type(cfg.sessionCheckpoint.questTitle) == "string" and cfg.sessionCheckpoint.questTitle or "Свободное исследование",
                    savedBy = type(cfg.sessionCheckpoint.savedBy) == "string" and cfg.sessionCheckpoint.savedBy or "Хост",
                    savedAt = type(cfg.sessionCheckpoint.savedAt) == "string" and cfg.sessionCheckpoint.savedAt or "--:--:--"
                }
            end
        end
        ensureLocalPlayerId()
    end)
end

function CyberCoop:ClearPeerMapMappin(peer)
    if peer and peer.mappinID then
        unregisterWorldMappin(peer.mappinID)
        peer.mappinID = nil
    end
end

function CyberCoop:ClearAllPeerMapMappins()
    for _, peer in pairs(self.peers) do
        self:ClearPeerMapMappin(peer)
    end
end

function CyberCoop:UpdateBuddyMapMappin(dt)
    if not self.connected or not self.showBuddyOnMap then
        self:ClearAllPeerMapMappins()
        return
    end
    self.mappinTimer = self.mappinTimer + dt
    local shouldMove = (self.mappinTimer >= 0.1)
    if shouldMove then self.mappinTimer = 0.0 end

    for _, key in ipairs(self.peerOrder) do
        local peer = self.peers[key]
        if peer then
            local pos = (peer.npc and IsDefined(peer.npc)) and peer.npc:GetWorldPosition() or peer.lastPos
            if not peer.online or not pos then
                self:ClearPeerMapMappin(peer)
            else
                local markerPos = Vector4.new(pos.x, pos.y, pos.z + 2.1, 1.0)
                if not peer.mappinID then
                    peer.mappinID = registerWorldMappin(markerPos)
                elseif shouldMove then
                    local ok = pcall(function()
                        Game.GetMappinSystem():SetMappinPosition(peer.mappinID, markerPos)
                    end)
                    if not ok then
                        self:ClearPeerMapMappin(peer)
                        peer.mappinID = registerWorldMappin(markerPos)
                    end
                end
            end
        end
    end
end

function CyberCoop:OpenQuickChat()
    if not isInGameplay() or isInCutsceneOrBD() or self.quickChatCooldown > 0 then return end
    self.quickChatOpen = true
    self.quickChatFocusPending = true
    self.chatVisibleTimer = 14.0
end

function CyberCoop:CloseQuickChat()
    self.quickChatOpen = false
    self.quickChatFocusPending = false
    self.quickChatCooldown = 0.25
end

function CyberCoop:PushChatMessage(sender, text, isSelf, silentSound)
    if not text or text == "" then return end
    table.insert(self.chatMessages, {
        sender = sender or "Ви",
        text = text,
        isSelf = isSelf == true,
        time = os.date("%H:%M")
    })
    while #self.chatMessages > self.maxChatMessages do
        table.remove(self.chatMessages, 1)
    end
    self.chatVisibleTimer = 14.0
    if not isSelf and not silentSound then
        playUiSound("ui_messenger_message_received")
    end
end

function CyberCoop:SendChatMessage(text)
    local clean = (text or ""):gsub("[\r\n]+", " "):match("^%s*(.-)%s*$")
    if clean == "" then return end
    local senderNick = self:GetLocalDisplayName()
    self:PushChatMessage(senderNick, clean, true)
    if self.connected then
        self:SendPacket({ type = "chat", sender = senderNick, text = clean })
    end
end

function CyberCoop:SendRadioCommand(cmdIndex)
    local cmd = TACTICAL_RADIO_COMMANDS[cmdIndex]
    if not cmd then return end
    if self.radioCooldown > 0 then return end
    self.radioCooldown = 1.2

    local district = "Найт-Сити"
    local px, py, pz = 0.0, 0.0, 0.0
    local hasPos = false
    if isInGameplay() then
        local p = Game.GetPlayer()
        if p then
            local pos = p:GetWorldPosition()
            if pos then
                px, py, pz = pos.x, pos.y, pos.z
                hasPos = true
                district = getCurrentDistrictName(pos)
            end
        end
    end

    local formatted = string.format("[РАДИО • %s] %s", district, cmd.text)
    local senderNick = self:GetLocalDisplayName()
    self:PushChatMessage(senderNick, formatted, true)
    playUiSound("ui_jingle_quest_update")

    if self.connected then
        self:SendPacket({
            type = "radio",
            sender = senderNick,
            cmdKey = cmd.key,
            district = district,
            text = formatted,
            x = px,
            y = py,
            z = pz,
            hasPos = hasPos
        })
    end
end

function CyberCoop:RequestSummonPeer(targetPeer)
    if not self.connected or not isInGameplay() or isInCutsceneOrBD() then return end
    if self.isDowned or self.summonCooldown > 0 then return end

    local onlinePeers = self:GetOnlinePeers()
    if #onlinePeers == 0 and not self.echoTestMode then
        self:PushChatMessage("Система", "Нет подключённых напарников для призыва.", true)
        return
    end

    self.summonCooldown = 1.5
    pcall(function()
        local player = Game.GetPlayer()
        if not player then return end
        local pos = player:GetWorldPosition()
        local fwd = player:GetWorldForward()
        local yaw = player:GetWorldYaw()
        local dest = Vector4.new(pos.x + fwd.x * 2.0, pos.y + fwd.y * 2.0, pos.z + 0.15, 1.0)

        local targetId = targetPeer and targetPeer.key or ""
        local targetName = targetPeer and targetPeer.name or "отряд"
        self:SendPacket({
            type = "summon_request",
            targetId = targetId,
            x = dest.x,
            y = dest.y,
            z = dest.z,
            yaw = yaw
        })
        playUiSound("ui_jingle_quest_update")
        self:PushChatMessage("Система", string.format("Запрос на телепортацию отправлен (%s).", targetName), true)
    end)
end

function CyberCoop:HandleSummonRequestPacket(data)
    if not isInGameplay() or isInCutsceneOrBD() or self.isDowned then return end
    if data.targetId and data.targetId ~= "" and data.targetId ~= ensureLocalPlayerId() and not self.echoTestMode then return end

    local fromId = data.senderId or ""
    local fromName = self.echoTestMode and "Эхо-напарник" or ((data.senderName and data.senderName ~= "") and data.senderName or "Напарник")
    self.pendingSummon = {
        senderId = fromId,
        senderName = fromName,
        x = data.x or 0,
        y = data.y or 0,
        z = (data.z or 0) + 0.15,
        yaw = data.yaw or 0,
        ttl = 20.0
    }
    playUiSound("ui_messenger_message_received")
    self:PushChatMessage("Система", string.format("Напарник %s хочет вас телепортировать к себе.", fromName), false, true)
end

function CyberCoop:AcceptPendingSummon()
    local req = self.pendingSummon
    if not req then return end
    self.pendingSummon = nil

    if not isInGameplay() or isInCutsceneOrBD() or self.isDowned then return end
    pcall(function()
        if self.echoTestMode then
            for _, p in ipairs(self:GetOnlinePeers()) do
                self:SpawnPeer(p, p.gender or "Male")
                p.lastPos = Vector4.new(req.x, req.y, req.z, 1.0)
            end
            playUiSound("ui_jingle_quest_update")
            self:PushChatMessage("Система", "Вы приняли телепортацию (эхо-режим).", true)
            return
        end

        local player = Game.GetPlayer()
        if not player then return end
        if Game.GetMountedVehicle(player) then
            unmountEntityFromVehicle(player)
        end
        self.isRidingAsPassenger = false
        self.passengerTargetKey = nil

        local dest = Vector4.new(req.x, req.y, req.z, 1.0)
        local rot = EulerAngles.new(0, 0, req.yaw)
        Game.GetTeleportationFacility():Teleport(player, dest, rot)
        playUiSound("ui_jingle_quest_update")
        self:PushChatMessage("Система", string.format("Вы телепортировались к %s.", req.senderName), true)
        if self.connected then
            self:SendPacket({
                type = "summon_reply",
                targetId = req.senderId,
                accepted = true
            })
        end
    end)
end

function CyberCoop:DeclinePendingSummon(isTimeout)
    local req = self.pendingSummon
    if not req then return end
    self.pendingSummon = nil

    playUiSound("ui_menu_map_pin_off")
    if isTimeout then
        self:PushChatMessage("Система", string.format("Время запроса телепортации от %s истекло.", req.senderName), true)
    else
        self:PushChatMessage("Система", string.format("Вы отклонили телепортацию от %s.", req.senderName), true)
    end
    if self.connected and not self.echoTestMode then
        self:SendPacket({
            type = "summon_reply",
            targetId = req.senderId,
            accepted = false
        })
    end
end

function CyberCoop:HandleSummonReplyPacket(data)
    if self.echoTestMode then return end
    if data.targetId and data.targetId ~= "" and data.targetId ~= ensureLocalPlayerId() then return end
    local fromName = (data.senderName and data.senderName ~= "") and data.senderName or "Напарник"
    if data.accepted then
        playUiSound("ui_jingle_quest_update")
        self:PushChatMessage("Система", string.format("%s принял запрос и телепортируется к вам.", fromName), false, true)
    else
        playUiSound("ui_menu_map_pin_off")
        self:PushChatMessage("Система", string.format("%s отклонил запрос на телепортацию.", fromName), false, true)
    end
end

function CyberCoop:UpdatePendingSummon(dt)
    if not self.pendingSummon then return end
    if not self.connected or not isInGameplay() or isInCutsceneOrBD() or self.isDowned then
        self.pendingSummon = nil
        return
    end
    self.pendingSummon.ttl = self.pendingSummon.ttl - dt
    if self.pendingSummon.ttl <= 0 then
        self:DeclinePendingSummon(true)
        return
    end
    if not self.showUI and not self.quickChatOpen then
        if isKeyPressedOnce("Y") then
            self:AcceptPendingSummon()
        elseif isKeyPressedOnce("U") then
            self:DeclinePendingSummon(false)
        end
    end
end

function CyberCoop:OnPeerJoined(peerKey, name)
    if not peerKey or peerKey == "" then return end
    local existing = self.peers[peerKey]
    local wasOnline = existing and existing.online == true
    local peer = existing or self:GetOrCreatePeer(peerKey, name)
    if not peer then return end
    if name and name ~= "" then peer.name = name end
    peer.lastPacketTime = 0.0
    if not wasOnline then
        peer.online = true
        self.lastGearSignature = ""
        playUiSound("ui_jingle_quest_update")
        self:PushChatMessage("Система", string.format("%s подключился к сессии.", peer.name), false, true)
        self:SendPlayerSnapshot(true)
        if self.isHost and self.sessionCheckpoint and self.connected then
            self:SendPacket({ type = "coop_checkpoint", checkpoint = self.sessionCheckpoint })
        end
    end
end

function CyberCoop:OnPeerLeft(peerKey, reasonSuffix)
    local peer = self.peers[peerKey]
    if not peer or not peer.online then return end
    local leftName = peer.name
    peer.online = false
    peer.isDowned = false
    peer.inCombat = false
    peer.inScene = false
    peer.sceneKind = "none"
    peer.inVeh = false
    self:ClearPeerMapMappin(peer)
    if self.peerPings[peerKey] and self.peerPings[peerKey].mappinID then
        unregisterWorldMappin(self.peerPings[peerKey].mappinID)
    end
    self.peerPings[peerKey] = nil
    self:DespawnPeer(peer)
    peer.gender = nil
    playUiSound("ui_menu_map_pin_off")
    local suffix = (reasonSuffix and reasonSuffix ~= "") and (" " .. reasonSuffix) or ""
    self:PushChatMessage("Система", string.format("%s отключился от сессии.%s", leftName, suffix), false, true)
end

function CyberCoop:ResetAllPeers()
    for _, key in ipairs(self.peerOrder) do
        local peer = self.peers[key]
        if peer then
            peer.online = false
            peer.isDowned = false
            peer.inCombat = false
            peer.inScene = false
            peer.sceneKind = "none"
            peer.inVeh = false
            self:ClearPeerMapMappin(peer)
            self:DespawnPeer(peer)
            peer.gender = nil
        end
    end
    self.peers = {}
    self.peerOrder = {}
    self.selectedTradePeerKey = ""
    for key, ping in pairs(self.peerPings) do
        if ping and ping.mappinID then unregisterWorldMappin(ping.mappinID) end
        self.peerPings[key] = nil
    end
end

function CyberCoop:GetPlayerEddies()
    local val = 0
    pcall(function()
        local player = Game.GetPlayer()
        if player and IsDefined(player) then
            local moneyID = ItemID.FromTDBID(safeTDBID("Items.money"))
            val = Game.GetTransactionSystem():GetItemQuantity(player, moneyID) or 0
        end
    end)
    return val
end

function CyberCoop:SendEddies(amount)
    if not self.connected or not isInGameplay() then return end
    local targetPeer = self:GetSelectedTradePeer()
    if not targetPeer and not self.echoTestMode then
        self:PushChatMessage("Обмен", "Нет подключённого напарника для передачи.", true)
        return
    end
    pcall(function()
        local player = Game.GetPlayer()
        local val = math.min(math.max(0, math.floor(tonumber(amount) or 0)), self:GetPlayerEddies())
        if val <= 0 then
            self:PushChatMessage("Обмен", "Недостаточно эдди для перевода.", true)
            return
        end
        local moneyID = ItemID.FromTDBID(safeTDBID("Items.money"))
        Game.GetTransactionSystem():RemoveItem(player, moneyID, val)
        playUiSound("ui_jingle_eddies_spend")
        local targetId = targetPeer and targetPeer.key or ""
        local targetName = targetPeer and targetPeer.name or "Эхо"
        self:SendPacket({ type = "trade_eddies", targetId = targetId, amount = val })
        self:PushChatMessage("Обмен", string.format("Вы перевели %s: %d €$", targetName, val), true)
    end)
end

function CyberCoop:HandleReceiveEddies(data)
    if not isInGameplay() then return end
    if data.targetId and data.targetId ~= "" and data.targetId ~= ensureLocalPlayerId() and not self.echoTestMode then return end
    pcall(function()
        local player = Game.GetPlayer()
        local val = math.floor(tonumber(data.amount) or 0)
        if val <= 0 then return end
        local moneyID = ItemID.FromTDBID(safeTDBID("Items.money"))
        Game.GetTransactionSystem():GiveItem(player, moneyID, val)
        playUiSound("ui_jingle_eddies_pickup")
        local fromName = (data.senderName and data.senderName ~= "") and data.senderName or "Напарник"
        self:PushChatMessage("Обмен", string.format("%s перевёл вам %d €$", fromName, val), false)
    end)
end

local function extractGearMetadata(itemData, baseTdbidStr)
    local isGear = false
    local quality = -1
    local plus = 0
    local parts = {}
    pcall(function()
        isGear = itemData:HasTag(safeCName("Weapon")) or itemData:HasTag(safeCName("Clothing"))
        if isGear then
            quality = math.floor((itemData:GetStatValueByType(gamedataStatType.Quality) or -1) + 0.5)
            plus = math.floor((itemData:GetStatValueByType(gamedataStatType.IsItemPlus) or 0) + 0.5)
        end
        local rawParts = itemData:GetItemParts()
        if rawParts then
            for _, part in ipairs(rawParts) do
                local pItemID = InnerItemData.GetItemID(part)
                local pTdbidStr = tdbidToStr(ItemID.GetTDBID(pItemID))
                local pSlotStr = tdbidToStr(InnerItemData.GetSlotID(part))
                if pTdbidStr ~= "" and pTdbidStr ~= baseTdbidStr and isTransferableModSlot(pSlotStr) then
                    table.insert(parts, { slot = pSlotStr, item = pTdbidStr })
                end
            end
        end
    end)
    return isGear, quality, plus, parts
end

function CyberCoop:RefreshInventoryCache()
    self.inventoryCache = {}
    self.selectedItemIndex = 0
    self.tradeItemQty = 1
    if not isInGameplay() then return end

    pcall(function()
        local player = Game.GetPlayer()
        local ts = Game.GetTransactionSystem()
        local eqData = EquipmentSystem.GetData(player)
        local ok, items = ts:GetItemList(player)
        if not ok or not items then return end

        for _, itemData in ipairs(items) do
            local itemID = itemData:GetID()
            local tdbid = ItemID.GetTDBID(itemID)
            local tdbidStr = tdbidToStr(tdbid)
            local qty = itemData:GetQuantity() or 0
            local isQuest = itemData:HasTag(safeCName("Quest"))
            local isCyberware = itemData:HasTag(safeCName("Cyberware"))
            local isEquipped = false
            if eqData then
                pcall(function() isEquipped = eqData:IsEquipped(itemID) end)
            end

            if tdbidStr ~= "" and tdbidStr ~= "Items.money" and qty > 0 and not isQuest and not isCyberware and not isEquipped then
                local displayName = tdbidStr
                pcall(function()
                    local rec = TweakDBInterface.GetItemRecord(tdbid)
                    if rec then
                        local loc = GetLocalizedTextByKey(rec:DisplayName())
                        if loc and loc ~= "" and loc ~= "None" then displayName = loc end
                    end
                end)
                local isGear, quality, plus, parts = extractGearMetadata(itemData, tdbidStr)
                local tierLabel = isGear and formatTierLabel(quality, plus) or ""
                local fullName = displayName .. formatItemSuffix(tierLabel, #parts)

                table.insert(self.inventoryCache, {
                    itemID = itemID,
                    tdbid = tdbidStr,
                    name = displayName,
                    fullName = fullName,
                    qty = qty,
                    isGear = isGear,
                    quality = quality,
                    plus = plus,
                    parts = parts
                })
            end
        end

        table.sort(self.inventoryCache, function(a, b) return a.fullName < b.fullName end)
        if #self.inventoryCache > 0 then self.selectedItemIndex = 1 end
    end)
end

function CyberCoop:SendInventoryItem(entry, qty)
    if not self.connected or not isInGameplay() or not entry then return end
    local targetPeer = self:GetSelectedTradePeer()
    if not targetPeer and not self.echoTestMode then
        self:PushChatMessage("Обмен", "Нет подключённого напарника для передачи.", true)
        return
    end
    pcall(function()
        local player = Game.GetPlayer()
        local ts = Game.GetTransactionSystem()
        local actualQty = ts:GetItemQuantity(player, entry.itemID) or 0
        local sendQty = math.min(math.max(1, math.floor(tonumber(qty) or 1)), actualQty)
        if sendQty <= 0 then
            self:RefreshInventoryCache()
            return
        end
        ts:RemoveItem(player, entry.itemID, sendQty)
        playUiSound("ui_loot_take_all")
        local targetId = targetPeer and targetPeer.key or ""
        local targetName = targetPeer and targetPeer.name or "Эхо"
        self:SendPacket({
            type = "trade_item",
            targetId = targetId,
            tdbid = entry.tdbid,
            name = entry.name,
            qty = sendQty,
            isGear = entry.isGear == true,
            quality = entry.quality or -1,
            plus = entry.plus or 0,
            parts = entry.parts or {}
        })
        self:PushChatMessage("Обмен", string.format("Вы передали %s: %s x%d", targetName, entry.fullName, sendQty), true)
        self:RefreshInventoryCache()
    end)
end

function CyberCoop:HandleReceiveItem(data)
    if not isInGameplay() or not data.tdbid or data.tdbid == "" then return end
    if data.targetId and data.targetId ~= "" and data.targetId ~= ensureLocalPlayerId() and not self.echoTestMode then return end
    pcall(function()
        local player = Game.GetPlayer()
        local ts = Game.GetTransactionSystem()
        local qty = math.max(1, math.floor(tonumber(data.qty) or 1))
        local targetTDBID = safeTDBID(data.tdbid)
        local parts = data.parts or {}

        ts:GiveItemByTDBID(player, targetTDBID, qty)
        if qty == 1 and (data.quality and data.quality >= 0) then
            local itemData = ts:GetItemData(player, ItemID.FromTDBID(targetTDBID))
            if itemData then
                local statsSys = Game.GetStatsSystem()
                local statsObjID = itemData:GetStatsObjectID()
                pcall(function()
                    statsSys:RemoveAllModifiers(statsObjID, gamedataStatType.Quality, true)
                    statsSys:AddSavedModifier(statsObjID, RPGManager.CreateStatModifier(gamedataStatType.Quality, gameStatModifierType.Additive, data.quality))
                end)
            end
        end
        playUiSound("ui_loot_take_all")
        local baseName = (data.name and data.name ~= "") and data.name or data.tdbid
        local tierLabel = data.isGear and formatTierLabel(data.quality, data.plus) or ""
        local fromName = (data.senderName and data.senderName ~= "") and data.senderName or "Напарник"
        self:PushChatMessage("Обмен", string.format("%s передал вам: %s%s x%d", fromName, baseName, formatItemSuffix(tierLabel, #parts), qty), false)
    end)
end

function CyberCoop:SetMyPing(pos, kind, senderName)
    if self.myPing and self.myPing.mappinID then unregisterWorldMappin(self.myPing.mappinID) end
    self.myPing = {
        pos = pos,
        kind = kind or "move",
        sender = senderName or self:GetLocalDisplayName(),
        ttl = self.pingDuration,
        mappinID = registerWorldMappin(pos)
    }
    playUiSound("ui_menu_map_pin_on")
end

function CyberCoop:SetPeerPing(peerKey, pos, kind, senderName)
    if not peerKey or peerKey == "" then return end
    local existing = self.peerPings[peerKey]
    if existing and existing.mappinID then unregisterWorldMappin(existing.mappinID) end
    self.peerPings[peerKey] = {
        pos = pos,
        kind = kind or "move",
        sender = senderName or "Напарник",
        ttl = self.pingDuration,
        mappinID = registerWorldMappin(pos)
    }
    playUiSound("ui_menu_map_pin_on")
end

function CyberCoop:ClearAllPings()
    if self.myPing and self.myPing.mappinID then unregisterWorldMappin(self.myPing.mappinID) end
    self.myPing = nil
    for key, ping in pairs(self.peerPings) do
        if ping and ping.mappinID then unregisterWorldMappin(ping.mappinID) end
        self.peerPings[key] = nil
    end
end

function CyberCoop:UpdatePings(dt)
    if self.myPing then
        self.myPing.ttl = self.myPing.ttl - dt
        if self.myPing.ttl <= 0 then
            if self.myPing.mappinID then unregisterWorldMappin(self.myPing.mappinID) end
            self.myPing = nil
        end
    end
    for key, ping in pairs(self.peerPings) do
        if ping then
            ping.ttl = ping.ttl - dt
            if ping.ttl <= 0 then
                if ping.mappinID then unregisterWorldMappin(ping.mappinID) end
                self.peerPings[key] = nil
            end
        end
    end
end

function CyberCoop:PlaceWorldPing()
    if not isInGameplay() or isInCutsceneOrBD() or self.pingCooldown > 0 then return end
    self.pingCooldown = 0.4
    pcall(function()
        local player = Game.GetPlayer()
        local camSys = Game.GetCameraSystem()
        local camPos = camSys:GetActiveCameraWorldPosition()
        local camFwd = camSys:GetActiveCameraForward()
        local pingPos = Vector4.new(camPos.x + camFwd.x * 20.0, camPos.y + camFwd.y * 20.0, camPos.z + camFwd.z * 20.0, 1.0)
        local pingKind = "move"

        local lookTarget = Game.GetTargetingSystem():GetLookAtObject(player, false, false)
        if lookTarget and IsDefined(lookTarget) then
            local tPos = lookTarget:GetWorldPosition()
            if lookTarget:IsNPC() and not lookTarget:IsDead() then
                pingPos = Vector4.new(tPos.x, tPos.y, tPos.z + 1.9, 1.0)
                pingKind = "enemy"
            elseif lookTarget:IsDevice() then
                pingPos = Vector4.new(tPos.x, tPos.y, tPos.z + 0.6, 1.0)
                pingKind = "hack"
            end
        end

        self:SetMyPing(pingPos, pingKind, self:GetLocalDisplayName())
        if self.connected then
            self:SendPacket({ type = "ping", kind = pingKind, x = pingPos.x, y = pingPos.y, z = pingPos.z })
        end
    end)
end

function CyberCoop:EnsureGodMode(enable)
    pcall(function()
        local player = Game.GetPlayer()
        if not player or not IsDefined(player) then return end
        local gms = Game.GetGodModeSystem()
        local entID = player:GetEntityID()
        local source = safeCName("CyberCoopRevive")
        if enable then
            if not gms:HasGodMode(entID, gameGodModeType.Immortal) then
                gms:AddGodMode(entID, gameGodModeType.Immortal, source)
            end
            self.godModeApplied = true
        else
            if self.godModeApplied or gms:HasGodMode(entID, gameGodModeType.Immortal) then
                gms:RemoveGodMode(entID, gameGodModeType.Immortal, source)
            end
            self.godModeApplied = false
        end
    end)
end

function CyberCoop:EnterDownedState()
    if self.isDowned then return end
    pcall(function()
        local player = Game.GetPlayer()
        if not player then return end
        self.isDowned = true
        self.downedTimer = self.maxBleedoutTime
        self.downedElapsed = 0.0
        self.xPressedFromGameInput = false
        if Game.GetMountedVehicle(player) then
            unmountEntityFromVehicle(player)
            self.isRidingAsPassenger = false
            self.passengerTargetKey = nil
        end
        for _, eff in ipairs(DOWNED_RESTRICTIONS) do
            StatusEffectHelper.ApplyStatusEffect(player, safeTDBID(eff))
        end
        Game.GetStatPoolsSystem():RequestSettingStatPoolValue(player:GetEntityID(), gamedataStatPoolType.Health, 1.0, player, true)
        local pos = player:GetWorldPosition()
        self:SendChatMessage(string.format("НУЖНА ПОМОЩЬ! Я в нокауте — район: %s (X: %.0f, Y: %.0f, Z: %.0f)", getCurrentDistrictName(pos), pos.x, pos.y, pos.z))
    end)
end

function CyberCoop:ExitDownedState(restoreHpPercent)
    self.isDowned = false
    self.downedTimer = 0.0
    self.downedElapsed = 0.0
    self.xPressedFromGameInput = false
    pcall(function()
        local player = Game.GetPlayer()
        if not player or not IsDefined(player) then return end
        for _, eff in ipairs(DOWNED_RESTRICTIONS) do
            StatusEffectHelper.RemoveStatusEffect(player, safeTDBID(eff))
        end
        if restoreHpPercent and restoreHpPercent > 0 then
            Game.GetStatPoolsSystem():RequestSettingStatPoolValue(player:GetEntityID(), gamedataStatPoolType.Health, restoreHpPercent, player, true)
        end
    end)
end

function CyberCoop:GiveUp()
    if not self.isDowned then return end
    self:ExitDownedState(nil)
    self:EnsureGodMode(false)
    self.reviveProgress = 0.0
    self.reviveTargetKey = nil
    pcall(function()
        local player = Game.GetPlayer()
        if player and IsDefined(player) and not player:IsDead() then
            player:Kill(player, false, false)
        end
    end)
    self:PushChatMessage("Система", "Вы сдались — состояние нокаута сброшено.", true)
end

function CyberCoop:CountOnlineDownedPeers()
    local count = 0
    for _, peer in pairs(self.peers) do
        if peer.online and peer.isDowned then
            count = count + 1
        end
    end
    return count
end

function CyberCoop:UpdateDownedState(dt)
    if not isInGameplay() then return end
    if not self.connected then
        if self.isDowned then self:ExitDownedState(25.0) end
        self:EnsureGodMode(false)
        return
    end
    self:EnsureGodMode(true)
    pcall(function()
        local player = Game.GetPlayer()
        local hp = Game.GetStatPoolsSystem():GetStatPoolValue(player:GetEntityID(), gamedataStatPoolType.Health, true)
        if not self.isDowned and hp <= 2.0 and not player:IsDead() then
            self:EnterDownedState()
        end
        if self.isDowned then
            self.downedTimer = self.downedTimer - dt
            self.downedElapsed = (self.downedElapsed or 0.0) + dt

            local onlinePeers = self:GetOnlinePeers()
            if not self.echoTestMode and #onlinePeers > 0 and self:CountOnlineDownedPeers() >= #onlinePeers and self.downedElapsed >= 2.0 then
                self:GiveUp()
                return
            end

            local pressedX = isKeyPressedOnce("X") or isKeyPressedOnce("Key_X") or self.xPressedFromGameInput
            self.xPressedFromGameInput = false
            if self.downedTimer <= 0 or (self.downedElapsed >= 0.35 and pressedX) then
                self:GiveUp()
            end
        end
    end)
end

function CyberCoop:FindNearestDownedPeer(maxDist)
    local player = Game.GetPlayer()
    if not player then return nil, 999999.0 end
    local pPos = player:GetWorldPosition()
    local bestPeer = nil
    local bestDist = maxDist or 3.0
    for _, key in ipairs(self.peerOrder) do
        local peer = self.peers[key]
        if peer and peer.online and peer.isDowned then
            local bPos = (peer.npc and IsDefined(peer.npc)) and peer.npc:GetWorldPosition() or peer.lastPos
            if bPos then
                local d = getDist(pPos, bPos)
                if d <= bestDist then
                    bestDist = d
                    bestPeer = peer
                end
            end
        end
    end
    return bestPeer, bestDist
end

function CyberCoop:UpdateReviveAction(dt)
    if not self.connected or self.isDowned then
        self.reviveProgress = 0.0
        self.reviveTargetKey = nil
        return
    end
    local targetPeer, _ = self:FindNearestDownedPeer(3.0)
    if not targetPeer then
        self.reviveProgress = 0.0
        self.reviveTargetKey = nil
        return
    end
    if self.reviveTargetKey ~= targetPeer.key then
        self.reviveTargetKey = targetPeer.key
        self.reviveProgress = 0.0
    end
    if isKeyHeld("H") then
        self.reviveProgress = self.reviveProgress + dt
        if self.reviveProgress >= self.reviveDuration then
            self.reviveProgress = 0.0
            targetPeer.isDowned = false
            self:SendPacket({ type = "revive", targetId = targetPeer.key })
            self:PushChatMessage("Система", "Вы подняли " .. targetPeer.name .. " на ноги!", true)
        end
    else
        self.reviveProgress = math.max(0.0, self.reviveProgress - dt * 1.5)
    end
end

function CyberCoop:SendPacket(tbl)
    if not self.connected or not self.socket then return end
    tbl.senderId = ensureLocalPlayerId()
    tbl.senderName = tbl.senderName or self:GetLocalDisplayName()
    if self.echoTestMode then
        tbl.echo = true
        local okCopy, encodedCopy = pcall(json.encode, tbl)
        if okCopy and encodedCopy then
            local okDec, decodedCopy = pcall(json.decode, encodedCopy)
            if okDec and type(decodedCopy) == "table" then
                table.insert(self.incomingQueue, decodedCopy)
            else
                logDebug("Ошибка json.decode в echoTestMode: " .. tostring(decodedCopy))
            end
        else
            logDebug("Ошибка json.encode в echoTestMode: " .. tostring(encodedCopy))
        end
    end
    pcall(function()
        local ok, encoded = pcall(json.encode, tbl)
        if ok and encoded then
            local clean = encoded:gsub("[\r\n]", "")
            if type(self.socket.SendCommand) == "function" then
                self.socket:SendCommand(clean)
            elseif type(self.socket.Send) == "function" then
                self.socket:Send(clean)
            end
        end
    end)
end

function CyberCoop:Connect()
    ensureLocalPlayerId()
    self.autoConnectDone = true
    self.manualDisconnect = false
    self.reconnectDelay = 0.0
    self.debugLoggedState = false
    self.snapshotSentOnConnect = false
    self:SaveConfig()

    if self.connected and self.socket then
        return
    end

    local RedSocket = resolveRedSocket()
    if not RedSocket or type(RedSocket.createSocket) ~= "function" then
        logDebug("ОШИБКА: RedSocket или createSocket не найден!")
        self:PushChatMessage("Система", "Ошибка: модуль RedSocket не найден (проверь mods/RedSocket и консоль CET).", true)
        return
    end

    local sock = RedSocket.createSocket()
    self.socket = sock

    sock:RegisterListener(
        function(cmd)
            if self.socket ~= sock then return end
            local ok, data = pcall(json.decode, cmd)
            if ok and type(data) == "table" then
                table.insert(self.incomingQueue, data)
            end
        end,
        function(status)
            if self.socket ~= sock then return end
            logDebug("Статус сокета: " .. tostring(status))
            if status == 0 then
                self.connected = true
                self.keepAliveTimer = 0.0
                self.reconnectDelay = 0.0
                self.lastGearSignature = ""
                self.snapshotSentOnConnect = true
                self:PushChatMessage("Система", "Подключено к " .. self.host .. ":" .. self.port, true)
                self:SendPacket({ type = "hello", name = self:GetLocalDisplayName() })
                self:SendPlayerSnapshot(true)
            else
                self.connected = false
                if self.autoReconnect and not self.manualDisconnect then
                    self.reconnectDelay = self.reconnectInterval
                end
            end
        end,
        function()
            if self.socket ~= sock then return end
            logDebug("Сокет закрыт.")
            self.connected = false
            self.socket = nil
            if self.autoReconnect and not self.manualDisconnect then
                self.reconnectDelay = self.reconnectInterval
            else
                self.pendingSummon = nil
                self:ClearAllExtraEnemies(false)
                self:ResetAllPeers()
                self:EnsureGodMode(false)
                self:PushChatMessage("Система", "Соединение с сервером закрыто.", true)
            end
        end
    )

    logDebug("Подключение к " .. tostring(self.host) .. ":" .. tostring(self.port))
    sock:Connect(self.host, self.port)
end

function CyberCoop:Disconnect()
    self.manualDisconnect = true
    self.reconnectDelay = 0.0
    self.keepAliveTimer = 0.0
    self.snapshotSentOnConnect = false
    self.pendingSummon = nil
    self:ClearAllExtraEnemies(true)
    if self.connected and self.socket then
        self:SendPacket({ type = "bye", name = self:GetLocalDisplayName() })
    end
    local sock = self.socket
    self.socket = nil
    if sock then
        pcall(function() sock:Disconnect() end)
    end
    self.connected = false
    self.isRidingAsPassenger = false
    self.passengerTargetKey = nil
    self:ResetAllPeers()
    if self.isDowned then self:ExitDownedState(25.0) end
    self:EnsureGodMode(false)
end

function CyberCoop:SpawnPeer(peer, gender)
    if not peer then return end
    self:DespawnPeer(peer)
    pcall(function()
        local player = Game.GetPlayer()
        if not player then
            logDebug("SpawnPeer: Game.GetPlayer() == nil")
            return
        end
        local g = (gender == "Female") and "Female" or "Male"
        peer.gender = g
        peer.lastStance = ""
        peer.lastAction = "none"
        local pos = player:GetWorldPosition()
        local fwd = player:GetWorldForward()
        local spawnPos = Vector4.new(pos.x + fwd.x * 2.5, pos.y + fwd.y * 2.5, pos.z, 1.0)

        local candidates = {
            self.buddyRecords[g],
            (g == "Female") and "Character.Judy" or "Character.Jackie",
            self.fallbackRecords[g]
        }
        local chosenRecord = nil
        for _, recName in ipairs(candidates) do
            local okRec, rec = pcall(function() return TweakDB:GetRecord(recName) end)
            if okRec and rec then
                chosenRecord = recName
                break
            end
        end
        if not chosenRecord then
            logDebug("ОШИБКА: не найден ни один валидный TweakDB-рекорд для напарника!")
            return
        end

        local spec = DynamicEntitySpec.new()
        spec.recordID = safeTDBID(chosenRecord)
        spec.appearance = resolveValidAppearanceForRecord(chosenRecord, g)
        spec.position = spawnPos
        spec.orientation = player:GetWorldOrientation()
        spec.persistState = false
        spec.persistSpawn = false
        spec.tags = { safeCName("CyberCoopBuddy") }

        peer.entityID = Game.GetDynamicEntitySystem():CreateEntity(spec)
        logDebug(string.format("SpawnPeer (%s): record=%s, app=%s, entityID=%s", g, chosenRecord, tostring(spec.appearance), tostring(peer.entityID)))
    end)
end

function CyberCoop:DespawnPeerVehicle(peer)
    if not peer then return end
    if self.isRidingAsPassenger and self.passengerTargetKey == peer.key then
        unmountEntityFromVehicle(Game.GetPlayer())
        self.isRidingAsPassenger = false
        self.passengerTargetKey = nil
    end
    if peer.npc and IsDefined(peer.npc) and peer.mountedSlot then
        unmountEntityFromVehicle(peer.npc)
    end
    peer.mountedSlot = nil
    if peer.vehEntityID then
        pcall(function() Game.GetDynamicEntitySystem():DeleteEntity(peer.vehEntityID) end)
    end
    peer.vehEntityID = nil
    peer.veh = nil
    peer.vehRecord = ""
end

function CyberCoop:DespawnPeer(peer)
    if not peer then return end
    self:DespawnPeerVehicle(peer)
    if peer.entityID then
        pcall(function() Game.GetDynamicEntitySystem():DeleteEntity(peer.entityID) end)
    end
    peer.entityID = nil
    peer.npc = nil
    peer.lastWeaponTDBID = ""
    peer.defeatedApplied = false
end

function CyberCoop:EnsurePeerReady(peer)
    if not peer then return false end
    if peer.npc and IsDefined(peer.npc) then
        forceEntityOpaqueAndVisible(peer.npc)
        return true
    end
    if peer.entityID then
        local ok, ready = pcall(function()
            local ent = Game.FindEntityByID(peer.entityID)
            if ent and IsDefined(ent) then
                peer.npc = ent
                logDebug("EnsurePeerReady: сущность найдена для " .. tostring(peer.name))
                forceEntityOpaqueAndVisible(ent)
                local attAgent = ent:GetAttitudeAgent()
                if attAgent then attAgent:SetAttitudeGroup(safeCName("player")) end
                Game.GetGodModeSystem():AddGodMode(ent:GetEntityID(), gameGodModeType.Immortal, safeCName("CyberCoopBuddy"))
                if peer.remoteGear then self:ApplyRemoteGear(peer, peer.remoteGear) end
                return true
            end
            return false
        end)
        return ok and ready == true
    end
    return false
end

function CyberCoop:EnsurePeerVehicleReady(peer, recordStr, pos, rot)
    if not peer then return false end
    local targetRec = (recordStr and recordStr ~= "") and recordStr or "Vehicle.v_standard2_archer_hella_player"
    if peer.veh and IsDefined(peer.veh) and peer.vehRecord == targetRec then
        return true
    end
    if peer.vehEntityID then self:DespawnPeerVehicle(peer) end
    peer.vehRecord = targetRec
    pcall(function()
        local spec = DynamicEntitySpec.new()
        spec.recordID = safeTDBID(targetRec)
        spec.position = pos
        spec.orientation = rot:ToQuat()
        spec.persistState = false
        spec.persistSpawn = false
        spec.tags = { safeCName("CyberCoopVehicle") }
        peer.vehEntityID = Game.GetDynamicEntitySystem():CreateEntity(spec)
    end)
    return false
end

function CyberCoop:BoardPeerVehicle(peer)
    if not peer then return end
    pcall(function()
        local player = Game.GetPlayer()
        if not player or self.isDowned or not peer.veh or not IsDefined(peer.veh) then return end
        local vPos = peer.veh:GetWorldPosition()
        Game.GetTeleportationFacility():Teleport(player, Vector4.new(vPos.x + 1.5, vPos.y, vPos.z + 0.5, 1.0), EulerAngles.new(0, 0, 0))
        mountEntityToVehicle(player, peer.veh, "seat_front_right")
        self.isRidingAsPassenger = true
        self.passengerTargetKey = peer.key
    end)
end

function CyberCoop:LeaveBuddyVehicle()
    if self.isRidingAsPassenger then
        unmountEntityFromVehicle(Game.GetPlayer())
        self.isRidingAsPassenger = false
        self.passengerTargetKey = nil
    end
end

function CyberCoop:ApplyRemoteGear(peer, gearSlots)
    if not peer then return end
    peer.remoteGear = gearSlots
    if not peer.npc or not IsDefined(peer.npc) or not gearSlots then return end
    pcall(function()
        local npc = peer.npc
        local ts = Game.GetTransactionSystem()
        for _, def in ipairs(GEAR_SLOTS) do
            local slotID = safeTDBID(def.slot)
            local itemStr = gearSlots[def.key]
            ts:RemoveItemFromSlot(npc, slotID, true, true, true)
            if itemStr and itemStr ~= "" then
                local itemID = ItemID.FromTDBID(safeTDBID(itemStr))
                if not ts:HasItem(npc, itemID) then ts:GiveItem(npc, itemID, 1) end
                ts:AddItemToSlot(npc, slotID, itemID)
            end
        end
    end)
end

function CyberCoop:SyncWeapon(peer, weaponTDBID, inVeh, forceGun)
    if not peer or not peer.npc or not IsDefined(peer.npc) then return end
    pcall(function()
        local targetID = weaponTDBID or ""
        if inVeh and targetID == "" and not forceGun then
            if peer.lastWeaponTDBID ~= "UNARMED_VEH" then
                peer.lastWeaponTDBID = "UNARMED_VEH"
                local unequipCmd = AIUnequipCommand.new()
                unequipCmd.slotId = safeTDBID("AttachmentSlots.WeaponRight")
                peer.npc:GetAIControllerComponent():SendCommand(unequipCmd)
            end
            return
        end
        targetID = resolveFirearmTDBID(targetID, forceGun)
        if targetID == "" then targetID = "Items.w_melee_004__fists_a" end
        if targetID == peer.lastWeaponTDBID then return end
        peer.lastWeaponTDBID = targetID

        local npc = peer.npc
        local ts = Game.GetTransactionSystem()
        local itemID = ItemID.FromTDBID(safeTDBID(targetID))
        if not ts:HasItem(npc, itemID) then ts:GiveItem(npc, itemID, 1) end

        local cmd = AIEquipCommand.new()
        cmd.slotId = safeTDBID("AttachmentSlots.WeaponRight")
        cmd.itemId = safeTDBID(targetID)
        cmd.failIfItemNotFound = false
        npc:GetAIControllerComponent():SendCommand(cmd)
    end)
end

function CyberCoop:SyncPeerStanceAndLook(peer, data, aimVec, skipLookOverride)
    local npc = peer.npc
    local ai = npc:GetAIControllerComponent()
    if not ai then return end

    local wantCrouch = (data.loco == "crouch")
    local stanceKey = wantCrouch and "crouch" or "stand"
    if peer.lastStance ~= stanceKey then
        peer.lastStance = stanceKey
        pcall(function()
            local targetStance = wantCrouch and gamedataNPCStanceState.Crouch or gamedataNPCStanceState.Stand
            if NPCPuppet and NPCPuppet.ChangeStanceState then
                NPCPuppet.ChangeStanceState(npc, targetStance)
            end
            local sc = npc:GetPuppetStateBlackboard()
            if sc and GetAllBlackboardDefs().PuppetState then
                sc:SetInt(GetAllBlackboardDefs().PuppetState.Stance, wantCrouch and 1 or 0)
            end
        end)
    end

    if skipLookOverride then return end

    pcall(function()
        if data.isAiming then
            local aimCmd = AIAimAtCommand.new()
            aimCmd.targetOverrideNodeRef = NodeRef.new()
            aimCmd.targetPosition = makePositionSpec(aimVec)
            aimCmd.duration = 0.25
            ai:SendCommand(aimCmd)
        else
            local lookCmd = AILookAtCommand.new()
            lookCmd.targetOverrideNodeRef = NodeRef.new()
            lookCmd.targetPosition = makePositionSpec(aimVec)
            lookCmd.duration = 0.25
            ai:SendCommand(lookCmd)
        end
    end)
end

function CyberCoop:HandleVehicleCombat(peer, data)
    pcall(function()
        local npc = peer.npc
        local ai = npc:GetAIControllerComponent()
        local wantsFire = (data.action == "shoot" or data.isAiming or data.inCombat)
        self:SyncWeapon(peer, data.weapon, true, wantsFire)
        if wantsFire then
            NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Combat)
            if data.action == "shoot" and (peer.actionCooldown or 0) <= 0 then
                local shootCmd = AIShootCommand.new()
                shootCmd.targetOverrideNodeRef = NodeRef.new()
                shootCmd.targetPosition = makePositionSpec(Vector4.new(data.ax or data.x, data.ay or data.y, data.az or data.z, 1.0))
                shootCmd.duration = 0.35
                shootCmd.once = true
                ai:SendCommand(shootCmd)
                peer.actionCooldown = 0.16
            end
        else
            NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Relaxed)
        end
    end)
end

function CyberCoop:HandleNpcHackPacket(data)
    if self.echoTestMode or not data.effect or data.effect == "" then return end
    local enemy = resolveSyncedEnemy(data, 3.5)
    if not enemy or enemy:IsDead() then return end
    self.isApplyingRemoteHack = true
    pcall(function()
        StatusEffectHelper.ApplyStatusEffect(enemy, safeTDBID(data.effect))
        for _, peer in pairs(self.peers) do
            if peer.online and peer.npc and IsDefined(peer.npc) then
                NPCPuppet.ChangeHighLevelState(peer.npc, gamedataNPCHighLevelState.Combat)
            end
        end
    end)
    self.isApplyingRemoteHack = false
end

function CyberCoop:HandleDeviceHackPacket(data)
    if self.echoTestMode then return end
    local dev = findDeviceNear(Vector4.new(data.x, data.y, data.z, 1.0), 4.0)
    if not dev then return end
    self.isApplyingRemoteHack = true
    pcall(function()
        local ps = dev:GetDevicePS()
        local act = data.action or ""
        if act == "SetFriendly" then
            local attAgent = dev:GetAttitudeAgent()
            if attAgent then attAgent:SetAttitudeGroup(safeCName("player")) end
            if ps and ps.SetIsFriendly then ps:SetIsFriendly(true) end
        elseif act == "OverloadDevice" then
            if ps and ps.OverloadDevice then ps:OverloadDevice() end
        elseif act == "QuickHackDistraction" then
            if ps and ps.TriggerDistraction then ps:TriggerDistraction() end
        else
            if ps and ps.TurnOffDevice then ps:TurnOffDevice() end
        end
    end)
    self.isApplyingRemoteHack = false
end

function CyberCoop:HandleVehicleState(peer, data)
    local handled = false
    pcall(function()
        local npc = peer.npc
        local player = Game.GetPlayer()
        if data.ridingWithBuddy and not self.echoTestMode then
            if peer.vehEntityID then self:DespawnPeerVehicle(peer) end
            local myVeh = Game.GetMountedVehicle(player)
            if myVeh and IsDefined(myVeh) then
                if peer.mountedSlot ~= "my_passenger" then
                    mountEntityToVehicle(npc, myVeh, "seat_front_right")
                    peer.mountedSlot = "my_passenger"
                end
                self:HandleVehicleCombat(peer, data)
            end
            handled = true
            return
        end
        if data.inVeh then
            local offset = self.echoTestMode and self:GetEchoOffset(peer.key) or { x = 0.0, y = 0.0, z = 0.0 }
            local vehPos = Vector4.new((data.vx or data.x) + offset.x * 2.2, (data.vy or data.y) + offset.y * 2.2, (data.vz or data.z) + offset.z, 1.0)
            local vehRot = EulerAngles.new(data.vroll or 0, data.vpitch or 0, data.vyaw or data.yaw or 0)
            peer.lastPos = vehPos
            if not peer.veh or not IsDefined(peer.veh) then
                if peer.vehEntityID then
                    local ent = Game.FindEntityByID(peer.vehEntityID)
                    if ent and IsDefined(ent) then peer.veh = ent end
                end
                if not peer.veh then
                    self:EnsurePeerVehicleReady(peer, data.vehRecord, vehPos, vehRot)
                    handled = true
                    return
                end
            elseif data.vehRecord and data.vehRecord ~= "" and data.vehRecord ~= peer.vehRecord then
                self:EnsurePeerVehicleReady(peer, data.vehRecord, vehPos, vehRot)
                handled = true
                return
            end
            Game.GetTeleportationFacility():Teleport(peer.veh, vehPos, vehRot)
            if peer.mountedSlot ~= "buddy_driver" then
                mountEntityToVehicle(npc, peer.veh, "seat_front_left")
                peer.mountedSlot = "buddy_driver"
            end
            self:HandleVehicleCombat(peer, data)
            handled = true
            return
        end
        if peer.mountedSlot then
            unmountEntityFromVehicle(npc)
            peer.mountedSlot = nil
        end
        if peer.vehEntityID then self:DespawnPeerVehicle(peer) end
    end)
    return handled
end

function CyberCoop:HandleStatePacket(data)
    local peerKey = self:ResolvePeerKey(data)
    local displayName = self.echoTestMode and "Эхо-напарник" or (data.name or data.senderName or "Напарник")
    self:OnPeerJoined(peerKey, displayName)
    local peer = self.peers[peerKey]
    if not peer then return end

    local offset = self.echoTestMode and self:GetEchoOffset(peerKey) or { x = 0.0, y = 0.0, z = 0.0 }
    local targetPos = Vector4.new((data.x or 0) + offset.x, (data.y or 0) + offset.y, (data.z or 0) + offset.z, 1.0)
    local aimVec = Vector4.new((data.ax or data.x or 0) + offset.x, (data.ay or data.y or 0) + offset.y, (data.az or data.z or 0) + offset.z, 1.0)
    peer.lastPos = targetPos

    peer.hp = data.hp or peer.hp
    peer.maxHp = data.maxHp or peer.maxHp
    peer.hpPct = data.hpPct or peer.hpPct
    peer.armor = data.armor or peer.armor
    peer.inCombat = (data.inCombat == true)
    peer.inScene = (data.inScene == true)
    peer.sceneKind = data.sceneKind or (peer.inScene and "dialog" or "none")
    peer.loco = data.loco or "idle"
    peer.inVeh = (data.inVeh == true or data.ridingWithBuddy == true)
    peer.isDowned = (data.isDowned == true)

    local incomingGender = (data.gender == "Female") and "Female" or "Male"
    if not self.debugLoggedState then
        self.debugLoggedState = true
        logDebug(string.format("HandleStatePacket: key=%s incomingGender=%s currentGender=%s", tostring(peerKey), tostring(incomingGender), tostring(peer.gender)))
    end

    if isInCutsceneOrBD() then
        return
    end

    if incomingGender ~= peer.gender then
        self:SpawnPeer(peer, incomingGender)
        return
    end

    if not self:EnsurePeerReady(peer) then return end

    pcall(function()
        local npc = peer.npc
        if peer.isDowned then
            if peer.mountedSlot then
                unmountEntityFromVehicle(npc)
                peer.mountedSlot = nil
            end
            if peer.vehEntityID then self:DespawnPeerVehicle(peer) end
            if getDist(npc:GetWorldPosition(), targetPos) > 4.0 then
                Game.GetTeleportationFacility():Teleport(npc, targetPos, EulerAngles.new(0, 0, data.yaw or 0))
            end
            if not peer.defeatedApplied then
                StatusEffectHelper.ApplyStatusEffect(npc, safeTDBID("BaseStatusEffect.Defeated"))
                peer.defeatedApplied = true
            end
            return
        elseif peer.defeatedApplied then
            StatusEffectHelper.RemoveStatusEffect(npc, safeTDBID("BaseStatusEffect.Defeated"))
            NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Relaxed)
            peer.defeatedApplied = false
        end

        if self:HandleVehicleState(peer, data) then return end

        local ai = npc:GetAIControllerComponent()
        local curPos = npc:GetWorldPosition()
        local dist = getDist(curPos, targetPos)
        local targetYaw = data.yaw or 0
        local act = data.action or "none"
        local isShootingNow = (act == "shoot")

        if dist > 15.0 then
            Game.GetTeleportationFacility():Teleport(npc, targetPos, EulerAngles.new(0, 0, targetYaw))
        elseif dist > 0.35 and not isShootingNow then
            if (peer.moveCooldown or 0) <= 0 then
                local moveCmd = AIMoveToCommand.new()
                moveCmd.movementTarget = makePositionSpec(targetPos)
                moveCmd.desiredDistanceFromTarget = 0.2
                moveCmd.finishWhenDestinationReached = true
                moveCmd.ignoreNavigation = false
                moveCmd.movementType = (data.loco == "sprint") and moveMovementType.Sprint or moveMovementType.Walk
                ai:SendCommand(moveCmd)
                peer.moveCooldown = 0.14
            end
        else
            local curYaw = npc:GetWorldYaw()
            local diffYaw = ((targetYaw - curYaw + 180) % 360) - 180
            if math.abs(diffYaw) > 4.0 then
                Game.GetTeleportationFacility():Teleport(npc, curPos, EulerAngles.new(0, 0, targetYaw))
            end
        end

        if data.loco == "jump" and peer.lastAction ~= "jump" and (peer.actionCooldown or 0) <= 0 then
            pcall(function()
                local jumpCmd = AIJumpCommand.new()
                jumpCmd.jumpTarget = makePositionSpec(Vector4.new(targetPos.x, targetPos.y, targetPos.z + 1.2, 1.0))
                ai:SendCommand(jumpCmd)
            end)
            peer.actionCooldown = 0.45
        end

        local needGun = isShootingNow or (data.isAiming == true) or (act == "reload")
        self:SyncWeapon(peer, data.weapon, false, needGun)
        self:SyncPeerStanceAndLook(peer, data, aimVec, isShootingNow)

        if data.inCombat or data.isAiming or isShootingNow or act == "melee" then
            NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Combat)
        else
            NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Relaxed)
        end

        if isShootingNow and (peer.actionCooldown or 0) <= 0 then
            local shootCmd = AIShootCommand.new()
            shootCmd.targetOverrideNodeRef = NodeRef.new()
            shootCmd.targetPosition = makePositionSpec(aimVec)
            shootCmd.duration = 0.35
            shootCmd.once = true
            ai:SendCommand(shootCmd)
            peer.actionCooldown = 0.16
        elseif act == "melee" and peer.lastAction ~= "melee" and (peer.actionCooldown or 0) <= 0 then
            local meleeCmd = AIMeleeAttackCommand.new()
            meleeCmd.targetOverrideNodeRef = NodeRef.new()
            meleeCmd.targetPosition = makePositionSpec(aimVec)
            meleeCmd.duration = 0.55
            ai:SendCommand(meleeCmd)
            peer.actionCooldown = 0.45
        elseif act == "reload" and peer.lastAction ~= "reload" and (peer.actionCooldown or 0) <= 0 then
            pcall(function()
                local reloadCmd = AIReloadCommand.new()
                ai:SendCommand(reloadCmd)
            end)
            peer.actionCooldown = 1.0
        end

        peer.lastAction = (data.loco == "jump") and "jump" or act
    end)
end

function CyberCoop:HandleKillPacket(data)
    if self.echoTestMode then return end
    local enemy = resolveSyncedEnemy(data, 2.2)
    if enemy and not enemy:IsDead() then
        pcall(function()
            local hKey = tostring(enemy:GetEntityID().hash)
            self.lastEnemyHpSentAt[hKey] = nil
            self.ignoreEnemyHpUntil[hKey] = nil
            enemy:Kill(Game.GetPlayer(), false, false)
        end)
    end
end

function CyberCoop:HandleBossHpPacket(data)
    if self.echoTestMode then return end
    local enemy = findEnemyNear(Vector4.new(data.x, data.y, data.z, 1.0), 15.0, nil)
    if not enemy or enemy:IsDead() or not enemy:IsBoss() then return end
    pcall(function()
        local statPools = Game.GetStatPoolsSystem()
        local entID = enemy:GetEntityID()
        if statPools:GetStatPoolValue(entID, gamedataStatPoolType.Health, true) > data.hp then
            statPools:RequestSettingStatPoolValue(entID, gamedataStatPoolType.Health, data.hp, Game.GetPlayer(), true)
        end
    end)
end

function CyberCoop:HandleQuestPacket(data)
    self.remoteQuestTitle = data.title or "Неизвестный квест"
    self.remoteQuestHash = data.hash or 0
    if not self.isHost and self.remoteQuestHash ~= 0 then
        pcall(function()
            local jm = Game.GetJournalManager()
            local entry = jm:GetEntry(self.remoteQuestHash)
            if entry then jm:TrackEntry(entry) end
        end)
    end
end

function CyberCoop:BuildStatePacket()
    local ok, pkt = pcall(function()
        local player = Game.GetPlayer()
        if not player then return nil end

        local entID = player:GetEntityID()
        local pos = player:GetWorldPosition()
        local yaw = player:GetWorldYaw()

        local speed, vzVel = 0.0, 0.0
        pcall(function()
            local vel = player:GetVelocity()
            if vel then
                speed = math.sqrt((vel.x or 0) * (vel.x or 0) + (vel.y or 0) * (vel.y or 0))
                vzVel = vel.z or 0.0
            end
        end)

        local resolvedGender = "Male"
        pcall(function()
            local gStr = safeNameToStr(player:GetResolvedGenderName())
            if gStr:find("Female") then
                resolvedGender = "Female"
            elseif gStr:find("Male") then
                resolvedGender = "Male"
            end
        end)

        local hpPct, curHp, maxHp, armor = 100.0, 100.0, 100.0, 0.0
        pcall(function()
            local statPools = Game.GetStatPoolsSystem()
            hpPct = statPools:GetStatPoolValue(entID, gamedataStatPoolType.Health, true) or 100.0
            curHp = statPools:GetStatPoolValue(entID, gamedataStatPoolType.Health, false) or 100.0
        end)
        pcall(function()
            local statsSys = Game.GetStatsSystem()
            maxHp = statsSys:GetStatValue(entID, gamedataStatType.Health) or 100.0
            armor = statsSys:GetStatValue(entID, gamedataStatType.Armor) or 0.0
        end)

        local inVeh = false
        local vehRecord = ""
        local vx, vy, vz = pos.x, pos.y, pos.z
        local vroll, vpitch, vyaw = 0.0, 0.0, yaw
        pcall(function()
            local veh = Game.GetMountedVehicle(player)
            if veh and IsDefined(veh) then
                inVeh = true
                vehRecord = tdbidToStr(veh:GetRecordID())
                local vPos = veh:GetWorldPosition()
                local vRot = veh:GetWorldOrientation():ToEulerAngles()
                vx, vy, vz = vPos.x, vPos.y, vPos.z
                vroll, vpitch, vyaw = vRot.roll, vRot.pitch, vRot.yaw
            else
                self.isRidingAsPassenger = false
                self.passengerTargetKey = nil
            end
        end)

        local loco = "idle"
        local action = "none"
        local isAiming = false
        pcall(function()
            local psmBB = player:GetPlayerStateMachineBlackboard()
            local defs = GetAllBlackboardDefs().PlayerStateMachine
            if psmBB and defs then
                local locoState = psmBB:GetInt(defs.Locomotion)
                if locoState == 1 then
                    loco = "crouch"
                elseif locoState == 3 or locoState == 4 or vzVel > 2.2 then
                    loco = "jump"
                elseif speed > 4.2 then
                    loco = "sprint"
                elseif speed > 0.3 then
                    loco = "walk"
                end

                local weaponState = psmBB:GetInt(defs.Weapon)
                local meleeState = psmBB:GetInt(defs.MeleeWeapon)
                local upperBodyState = psmBB:GetInt(defs.UpperBody)
                local vehicleState = psmBB:GetInt(defs.Vehicle)
                isAiming = (upperBodyState == 6) or (inVeh and vehicleState == 2)

                local isMelee = false
                pcall(function()
                    local ts = Game.GetTransactionSystem()
                    local weapon = ts:GetItemInSlot(player, safeTDBID("AttachmentSlots.WeaponRight"))
                    if weapon then
                        isMelee = WeaponObject.IsMelee(weapon)
                    end
                end)

                if not self.isDowned then
                    if weaponState == 4 then
                        action = "shoot"
                    elseif weaponState == 2 then
                        action = "reload"
                    elseif not inVeh and isMelee and (meleeState == 4 or meleeState == 5 or meleeState == 6) then
                        action = "melee"
                    end
                end
            end
        end)

        local weaponID = ""
        pcall(function()
            local weapon = Game.GetTransactionSystem():GetItemInSlot(player, safeTDBID("AttachmentSlots.WeaponRight"))
            if weapon then
                weaponID = tdbidToStr(weapon:GetItemID():GetTDBID())
            end
        end)

        local ax, ay, az = pos.x, pos.y, pos.z
        local aimDist = inVeh and 35.0 or 20.0
        pcall(function()
            local camPos = Game.GetCameraSystem():GetActiveCameraWorldPosition()
            local camFwd = Game.GetCameraSystem():GetActiveCameraForward()
            ax = camPos.x + camFwd.x * aimDist
            ay = camPos.y + camFwd.y * aimDist
            az = camPos.z + camFwd.z * aimDist
        end)

        local inCombat = false
        pcall(function() inCombat = player:IsInCombat() == true end)

        local inScene, sceneKind = getLocalSceneDialogState()

        return {
            type = "state",
            name = self:GetLocalDisplayName(),
            gender = resolvedGender,
            isDowned = self.isDowned,
            inScene = inScene,
            sceneKind = sceneKind,
            hp = math.floor(curHp + 0.5),
            maxHp = math.max(1, math.floor(maxHp + 0.5)),
            hpPct = math.floor(hpPct + 0.5),
            armor = math.floor(armor + 0.5),
            x = pos.x, y = pos.y, z = pos.z,
            yaw = yaw, loco = loco,
            inCombat = inCombat,
            isAiming = isAiming,
            weapon = weaponID, action = action,
            ax = ax, ay = ay, az = az,
            inVeh = inVeh,
            ridingWithBuddy = self.isRidingAsPassenger,
            vehRecord = vehRecord,
            vx = vx, vy = vy, vz = vz,
            vroll = vroll, vpitch = vpitch, vyaw = vyaw
        }
    end)
    if not ok then
        logDebug("Ошибка в BuildStatePacket: " .. tostring(pkt))
        return nil
    end
    return pkt
end

function CyberCoop:SyncEquippedGear(force)
    pcall(function()
        local player = Game.GetPlayer()
        if not player then return end
        local eqData = EquipmentSystem.GetData(player)
        if not eqData then return end

        local slots = {}
        local sigParts = {}
        for _, def in ipairs(GEAR_SLOTS) do
            local areaEnum = gamedataEquipmentArea and gamedataEquipmentArea[def.area]
            local itemStr = ""
            if areaEnum then
                local itemID = eqData:GetVisualItemInSlot(areaEnum)
                if ItemID.IsValid(itemID) then
                    itemStr = tdbidToStr(ItemID.GetTDBID(itemID))
                end
            end
            slots[def.key] = itemStr
            table.insert(sigParts, def.key .. "=" .. itemStr)
        end

        local signature = table.concat(sigParts, "|")
        if force or signature ~= self.lastGearSignature then
            self.lastGearSignature = signature
            self:SendPacket({ type = "gear", slots = slots })
        end
    end)
end

function CyberCoop:SyncActiveQuest()
    if not self.isHost then return end
    pcall(function()
        local jm = Game.GetJournalManager()
        local tracked = jm:GetTrackedEntry()
        if not tracked then return end
        local hash = jm:GetEntryHash(tracked)
        if hash ~= self.lastSentQuestHash then
            self.lastSentQuestHash = hash
            local title = "Активное задание"
            local parent = jm:GetParentEntry(tracked)
            if parent and parent.GetTitle then
                title = GetLocalizedText(parent:GetTitle(jm))
            end
            self:SendPacket({ type = "quest", hash = hash, title = title })
        end
    end)
end

registerForEvent("onInit", function()
    CyberCoop:LoadConfig()

    pcall(function()
        if registerHotkey then
            registerHotkey("cybercoop_toggle_ui", "CyberCoop: Открыть/закрыть окно мода", function()
                CyberCoop.showUI = not CyberCoop.showUI
                if CyberCoop.showUI and isInGameplay() then
                    CyberCoop:RefreshInventoryCache()
                    CyberCoop:BuildPlayerSnapshot()
                end
            end)
            registerHotkey("cybercoop_ping", "CyberCoop: Поставить 3D-метку (пинг)", function()
                CyberCoop:PlaceWorldPing()
            end)
            registerHotkey("cybercoop_summon", "CyberCoop: Призвать напарника к себе", function()
                CyberCoop:RequestSummonPeer(nil)
            end)
            registerHotkey("cybercoop_quick_chat", "CyberCoop: Быстрый чат", function()
                if CyberCoop.quickChatOpen then CyberCoop:CloseQuickChat() else CyberCoop:OpenQuickChat() end
            end)
            registerHotkey("cybercoop_give_up", "CyberCoop: Сдаться (в нокауте)", function()
                if CyberCoop.isDowned and (CyberCoop.downedElapsed or 0.0) >= 0.35 then
                    CyberCoop:GiveUp()
                end
            end)
        end
    end)

    pcall(function()
        Observe("PlayerPuppet", "OnAction", function(_, action)
            if not CyberCoop.isDowned then return end
            local okId, actId = pcall(function() return safeNameToStr(action:GetName()) end)
            local okType, actType = pcall(function() return safeNameToStr(action:GetType()) end)
            local nameStr = tostring(okId and actId or "")
            local typeStr = tostring(okType and actType or "")
            if (nameStr == "IK_X" or nameStr:find("Drop", 1, true) or nameStr:find("Disassemble", 1, true))
                and typeStr:find("PRESSED", 1, true)
            then
                CyberCoop.xPressedFromGameInput = true
            end
        end)
    end)

    pcall(function()
        Observe("NPCPuppet", "OnDeath", function(selfNPC)
            if not CyberCoop.connected or not isInGameplay() then return end
            if isAnyPeerNpc(selfNPC) then return end
            if selfNPC:GetAttitudeTowards(Game.GetPlayer()) == EAIAttitude.AIA_Hostile then
                local pos = selfNPC:GetWorldPosition()
                local recStr = tdbidToStr(selfNPC:GetRecordID())
                local cloneKey = CyberCoop:GetExtraEnemyKeyByEntity(selfNPC)
                local hKey = tostring(selfNPC:GetEntityID().hash)
                CyberCoop.lastEnemyHpSentAt[hKey] = nil
                CyberCoop.ignoreEnemyHpUntil[hKey] = nil
                CyberCoop:SendPacket({
                    type = "kill",
                    cloneKey = cloneKey,
                    x = pos.x,
                    y = pos.y,
                    z = pos.z,
                    record = recStr
                })
            end
        end)
    end)

    pcall(function()
        ObserveAfter("NPCPuppet", "OnHit", function(selfNPC, hitEvent)
            if not CyberCoop.connected or not isInGameplay() then return end
            if not selfNPC or not IsDefined(selfNPC) or selfNPC:IsDead() then return end
            local instigator = hitEvent and hitEvent.attackData and hitEvent.attackData:GetInstigator()
            if not instigator or not instigator:IsPlayer() then return end

            if selfNPC:IsBoss() then
                if CyberCoop.bossSyncCooldown > 0 then return end
                local hpPercent = Game.GetStatPoolsSystem():GetStatPoolValue(selfNPC:GetEntityID(), gamedataStatPoolType.Health, true)
                local pos = selfNPC:GetWorldPosition()
                CyberCoop.bossSyncCooldown = 0.25
                CyberCoop:SendPacket({ type = "boss_hp", x = pos.x, y = pos.y, z = pos.z, hp = hpPercent })
            else
                CyberCoop:TrySendEnemyHp(selfNPC)
            end
        end)
    end)

    pcall(function()
        Observe("NPCPuppet", "OnStatusEffectApplied", function(selfNPC, evt)
            if CyberCoop.isApplyingRemoteHack or not CyberCoop.connected or not isInGameplay() then return end
            if not selfNPC or not evt or not evt.staticData then return end
            if isAnyPeerNpc(selfNPC) then return end
            local player = Game.GetPlayer()
            if not player or not evt.instigatorEntityID or evt.instigatorEntityID.hash ~= player:GetEntityID().hash then return end
            local effectStr = tdbidToStr(evt.staticData:GetID())
            if isQuickhackEffect(effectStr) then
                local pos = selfNPC:GetWorldPosition()
                local recStr = tdbidToStr(selfNPC:GetRecordID())
                CyberCoop:SendPacket({ type = "hack_npc", effect = effectStr, x = pos.x, y = pos.y, z = pos.z, record = recStr })
            end
        end)
    end)

    pcall(function()
        Observe("Device", "OnPerformedAction", function(selfDevice, evt)
            if CyberCoop.isApplyingRemoteHack or not CyberCoop.connected or not isInGameplay() then return end
            if not selfDevice or not evt or not evt.action then return end
            local isQH = false
            pcall(function() isQH = evt.action:IsQuickHack() end)
            if not isQH then return end
            local pos = selfDevice:GetWorldPosition()
            CyberCoop:SendPacket({ type = "hack_device", action = safeNameToStr(evt.action:GetClassName()), x = pos.x, y = pos.y, z = pos.z })
        end)
    end)

    logDebug("Мод инициализирован (кооп-чекпоинт, снапшоты прогресса, радио-команды, синхронизация HP врагов и клонов).")
end)

registerForEvent("onUpdate", function(dt)
    pcall(function()
        if isPreGameMenu() then
            CyberCoop.autoConnectDone = false
            CyberCoop.worldLoadDelay = 2.0
            CyberCoop.pendingSummon = nil
            CyberCoop.snapshotSentOnConnect = false
            CyberCoop:ClearAllExtraEnemies(false)
            CyberCoop:ClearSessionCheckpointMappin()
            return
        end

        if not isInGameplay() then
            for _, peer in pairs(CyberCoop.peers) do
                if peer.entityID or peer.vehEntityID then
                    CyberCoop:DespawnPeer(peer)
                    peer.gender = nil
                end
            end
            CyberCoop.quickChatOpen = false
            CyberCoop.pendingSummon = nil
            CyberCoop:ClearAllExtraEnemies(false)
            CyberCoop:ClearAllPeerMapMappins()
            CyberCoop:ClearSessionCheckpointMappin()
            CyberCoop:ClearAllPings()
            return
        end

        if CyberCoop.connected and not CyberCoop.snapshotSentOnConnect then
            CyberCoop.snapshotSentOnConnect = true
            CyberCoop:SendPlayerSnapshot(true)
        end

        if CyberCoop.sessionCheckpoint and not CyberCoop.checkpointMappinID then
            local cpPos = Vector4.new(CyberCoop.sessionCheckpoint.x, CyberCoop.sessionCheckpoint.y, CyberCoop.sessionCheckpoint.z + 1.4, 1.0)
            CyberCoop.checkpointMappinID = registerWorldMappin(cpPos)
        end

        local inHeavyCutscene = isInCutsceneOrBD()
        if inHeavyCutscene then
            for _, peer in pairs(CyberCoop.peers) do
                if peer.entityID or peer.vehEntityID then
                    CyberCoop:DespawnPeer(peer)
                    peer.gender = nil
                end
            end
            CyberCoop.quickChatOpen = false
            CyberCoop.pendingSummon = nil
            CyberCoop:ClearAllExtraEnemies(false)
            CyberCoop:ClearAllPeerMapMappins()
            CyberCoop:ClearAllPings()
        end

        if CyberCoop.openWindowAfterLoad then
            CyberCoop.openWindowAfterLoad = false
            CyberCoop.showUI = true
            CyberCoop:RefreshInventoryCache()
            CyberCoop:BuildPlayerSnapshot()
        end

        if not inHeavyCutscene and isKeyPressedOnce("F9") then
            CyberCoop.showUI = not CyberCoop.showUI
            if CyberCoop.showUI then
                CyberCoop:RefreshInventoryCache()
                CyberCoop:BuildPlayerSnapshot()
            end
        end

        if CyberCoop.autoConnect and not CyberCoop.connected and not CyberCoop.autoConnectDone then
            CyberCoop.worldLoadDelay = CyberCoop.worldLoadDelay - dt
            if CyberCoop.worldLoadDelay <= 0 then
                CyberCoop.autoConnectDone = true
                CyberCoop:Connect()
            end
        end

        if CyberCoop.autoReconnect and not CyberCoop.manualDisconnect and not CyberCoop.connected and CyberCoop.reconnectDelay > 0 then
            CyberCoop.reconnectDelay = CyberCoop.reconnectDelay - dt
            if CyberCoop.reconnectDelay <= 0 then
                CyberCoop.reconnectDelay = 0.0
                CyberCoop:Connect()
            end
        end

        if CyberCoop.bossSyncCooldown > 0 then CyberCoop.bossSyncCooldown = CyberCoop.bossSyncCooldown - dt end
        if CyberCoop.enemyDamageSyncCooldown > 0 then CyberCoop.enemyDamageSyncCooldown = CyberCoop.enemyDamageSyncCooldown - dt end
        if CyberCoop.pingCooldown > 0 then CyberCoop.pingCooldown = CyberCoop.pingCooldown - dt end
        if CyberCoop.summonCooldown > 0 then CyberCoop.summonCooldown = CyberCoop.summonCooldown - dt end
        if CyberCoop.quickChatCooldown > 0 then CyberCoop.quickChatCooldown = CyberCoop.quickChatCooldown - dt end
        if CyberCoop.radioCooldown > 0 then CyberCoop.radioCooldown = CyberCoop.radioCooldown - dt end
        if CyberCoop.chatVisibleTimer > 0 then CyberCoop.chatVisibleTimer = CyberCoop.chatVisibleTimer - dt end
        CyberCoop:CleanupEnemyHpTables(os.clock())

        local timeoutLimit = CyberCoop.buddyTimeout or 20.0
        for _, key in ipairs(CyberCoop.peerOrder) do
            local peer = CyberCoop.peers[key]
            if peer then
                if (peer.moveCooldown or 0) > 0 then
                    peer.moveCooldown = peer.moveCooldown - dt
                end
                if (peer.actionCooldown or 0) > 0 then
                    peer.actionCooldown = peer.actionCooldown - dt
                end
                if CyberCoop.connected and peer.online and not CyberCoop.echoTestMode then
                    peer.lastPacketTime = (peer.lastPacketTime or 0.0) + dt
                    if peer.lastPacketTime >= timeoutLimit then
                        CyberCoop:OnPeerLeft(key, "(потеряна связь)")
                    end
                end
            end
        end

        if not inHeavyCutscene then
            if CyberCoop.quickChatKeyEnabled and not CyberCoop.showUI and not CyberCoop.quickChatOpen and isKeyPressedOnce("T") then
                CyberCoop:OpenQuickChat()
            end

            if CyberCoop.pingKeyEnabled and not CyberCoop.showUI and not CyberCoop.quickChatOpen and isKeyPressedOnce("B") then
                CyberCoop:PlaceWorldPing()
            end

            if CyberCoop.summonKeyEnabled and not CyberCoop.showUI and not CyberCoop.quickChatOpen and isKeyPressedOnce("N") then
                CyberCoop:RequestSummonPeer(nil)
            end

            if CyberCoop.radioKeysEnabled and not CyberCoop.showUI and not CyberCoop.quickChatOpen then
                for idx, cmd in ipairs(TACTICAL_RADIO_COMMANDS) do
                    if isKeyPressedOnce(cmd.key) then
                        CyberCoop:SendRadioCommand(idx)
                        break
                    end
                end
            end

            CyberCoop:UpdatePendingSummon(dt)
            CyberCoop:UpdatePings(dt)
            CyberCoop:UpdateBuddyMapMappin(dt)
            CyberCoop:UpdateExtraEnemies(dt)
        end

        while #CyberCoop.incomingQueue > 0 do
            local pkt = table.remove(CyberCoop.incomingQueue, 1)
            local pKey = CyberCoop:ResolvePeerKey(pkt)
            if pKey ~= ensureLocalPlayerId() or CyberCoop.echoTestMode then
                if pkt.type == "hello" then
                    local nick = CyberCoop.echoTestMode and "Эхо-напарник" or (pkt.name or pkt.senderName or "Напарник")
                    CyberCoop:OnPeerJoined(pKey, nick)
                elseif pkt.type == "bye" then
                    if pkt.name and pkt.name ~= "" and CyberCoop.peers[pKey] and not CyberCoop.echoTestMode then
                        CyberCoop.peers[pKey].name = pkt.name
                    end
                    CyberCoop:OnPeerLeft(pKey, "")
                elseif pkt.type == "state" then
                    CyberCoop:HandleStatePacket(pkt)
                elseif pkt.type == "gear" then
                    local peer = CyberCoop.peers[pKey]
                    if peer then CyberCoop:ApplyRemoteGear(peer, pkt.slots) end
                elseif pkt.type == "player_snapshot" then
                    CyberCoop:HandlePlayerSnapshotPacket(pKey, pkt)
                elseif pkt.type == "coop_checkpoint" then
                    CyberCoop:HandleCoopCheckpointPacket(pkt)
                elseif pkt.type == "coop_checkpoint_recall" then
                    CyberCoop:HandleCoopCheckpointRecallPacket(pkt)
                elseif pkt.type == "clear_coop_checkpoint" then
                    if not CyberCoop.echoTestMode then
                        CyberCoop:ClearSessionCheckpointMappin()
                        CyberCoop.sessionCheckpoint = nil
                        CyberCoop:PushChatMessage("Чекпоинт", "Хост очистил кооп-чекпоинт сессии.", false, true)
                    end
                elseif pkt.type == "kill" then
                    CyberCoop:HandleKillPacket(pkt)
                elseif pkt.type == "enemy_hp" then
                    CyberCoop:HandleEnemyHpPacket(pkt)
                elseif pkt.type == "boss_hp" then
                    CyberCoop:HandleBossHpPacket(pkt)
                elseif pkt.type == "quest" then
                    CyberCoop:HandleQuestPacket(pkt)
                elseif pkt.type == "hack_npc" then
                    CyberCoop:HandleNpcHackPacket(pkt)
                elseif pkt.type == "hack_device" then
                    CyberCoop:HandleDeviceHackPacket(pkt)
                elseif pkt.type == "spawn_extra_enemy" then
                    CyberCoop:HandleSpawnExtraEnemyPacket(pkt)
                elseif pkt.type == "clear_extra_enemies" then
                    if not CyberCoop.isHost and not CyberCoop.echoTestMode then
                        CyberCoop:ClearAllExtraEnemies(false)
                    end
                elseif pkt.type == "chat" then
                    local sender = CyberCoop.echoTestMode and "Эхо-напарник" or (pkt.sender or pkt.senderName or "Напарник")
                    CyberCoop:PushChatMessage(sender, pkt.text, false)
                elseif pkt.type == "radio" then
                    local sender = CyberCoop.echoTestMode and "Эхо-напарник" or (pkt.sender or pkt.senderName or "Напарник")
                    CyberCoop:PushChatMessage(sender, pkt.text or "[РАДИО]", false)

                    if (pkt.cmdKey == "F1" or pkt.cmdKey == "F4")
                        and type(pkt.x) == "number"
                        and type(pkt.y) == "number"
                        and type(pkt.z) == "number"
                        and (pkt.hasPos ~= false)
                    then
                        local offset = CyberCoop.echoTestMode and CyberCoop:GetEchoOffset(pKey) or { x = 0.0, y = 0.0, z = 0.0 }
                        local markerPos = Vector4.new(
                            pkt.x + offset.x,
                            pkt.y + offset.y,
                            pkt.z + offset.z + 1.7,
                            1.0
                        )
                        local pingKind = (pkt.cmdKey == "F1") and "enemy" or "move"
                        CyberCoop:SetPeerPing(pKey, markerPos, pingKind, sender)
                    end
                elseif pkt.type == "summon_request" or pkt.type == "summon" then
                    CyberCoop:HandleSummonRequestPacket(pkt)
                elseif pkt.type == "summon_reply" then
                    CyberCoop:HandleSummonReplyPacket(pkt)
                elseif pkt.type == "trade_eddies" then
                    CyberCoop:HandleReceiveEddies(pkt)
                elseif pkt.type == "trade_item" then
                    CyberCoop:HandleReceiveItem(pkt)
                elseif pkt.type == "ping" then
                    local sender = CyberCoop.echoTestMode and "Эхо-напарник" or (pkt.senderName or "Напарник")
                    CyberCoop:SetPeerPing(pKey, Vector4.new(pkt.x or 0, pkt.y or 0, pkt.z or 0, 1.0), pkt.kind or "move", sender)
                elseif pkt.type == "revive" then
                    if CyberCoop.isDowned and (not pkt.targetId or pkt.targetId == "" or pkt.targetId == ensureLocalPlayerId() or CyberCoop.echoTestMode) then
                        CyberCoop:ExitDownedState(50.0)
                        local reviver = (CyberCoop.peers[pKey] and CyberCoop.peers[pKey].name) or (pkt.senderName or "Напарник")
                        CyberCoop:PushChatMessage("Система", reviver .. " поднял вас на ноги!", true)
                    end
                end
            end
        end

        if not inHeavyCutscene then
            CyberCoop:UpdateDownedState(dt)
            CyberCoop:UpdateReviveAction(dt)
        end

        if CyberCoop.connected then
            CyberCoop.keepAliveTimer = CyberCoop.keepAliveTimer + dt
            if CyberCoop.keepAliveTimer >= CyberCoop.keepAliveInterval then
                CyberCoop.keepAliveTimer = 0.0
                CyberCoop:SendPacket({ type = "keepalive", name = CyberCoop:GetLocalDisplayName() })
            end

            CyberCoop.sendTimer = CyberCoop.sendTimer + dt
            if CyberCoop.sendTimer >= CyberCoop.sendInterval then
                CyberCoop.sendTimer = 0.0
                local pkt = CyberCoop:BuildStatePacket()
                if pkt then
                    CyberCoop:SendPacket(pkt)
                elseif not CyberCoop.debugLoggedState then
                    CyberCoop.debugLoggedState = true
                    logDebug("BuildStatePacket вернул nil!")
                end
            end

            if not inHeavyCutscene then
                CyberCoop.gearSyncTimer = CyberCoop.gearSyncTimer + dt
                if CyberCoop.gearSyncTimer >= 1.0 then
                    local forceSync = (CyberCoop.gearSyncTimer >= 5.0)
                    if forceSync then CyberCoop.gearSyncTimer = 0.0 end
                    CyberCoop:SyncEquippedGear(forceSync)
                end

                CyberCoop.questSyncTimer = CyberCoop.questSyncTimer + dt
                if CyberCoop.questSyncTimer >= 2.0 then
                    CyberCoop.questSyncTimer = 0.0
                    CyberCoop:SyncActiveQuest()
                end
            end
        end
    end)
end)

registerForEvent("onOverlayOpen", function()
    CyberCoop.showUI = true
    CyberCoop.quickChatOpen = false
    if isInGameplay() then
        CyberCoop:RefreshInventoryCache()
        CyberCoop:BuildPlayerSnapshot()
    end
end)

registerForEvent("onOverlayClose", function()
    CyberCoop.showUI = false
end)

local function drawMainMenuCoopLauncher()
    if not isPreGameMenu() then return end
    pcall(function()
        ImGui.SetNextWindowPos(40, 260, ImGuiCond.FirstUseEver)
        ImGui.SetNextWindowSize(310, 0, ImGuiCond.Always)
        local flags = ImGuiWindowFlags.NoResize + ImGuiWindowFlags.NoCollapse
        if ImGui.Begin("CyberCoop — Меню", flags) then
            ImGui.TextColored(0.25, 0.9, 1.0, 1.0, string.format("Кооп до %d игроков готов", CyberCoop.maxPlayers))

            local nextEcho, echoClicked = ImGui.Checkbox("Тестовый режим (эхо-соло)##menu", CyberCoop.echoTestMode)
            if echoClicked then
                CyberCoop:SetEchoTestMode(nextEcho)
                CyberCoop:SaveConfig()
            end

            if ImGui.Button("КООП: Загрузить последний сейв", -1, 34) then
                CyberCoop:StartCoopFromMenu()
            end
            if ImGui.Button(CyberCoop.showUI and "Скрыть настройки CyberCoop" or "Настройки CyberCoop", -1, 26) then
                CyberCoop.showUI = not CyberCoop.showUI
            end
        end
        ImGui.End()
    end)
end

local function drawCompassArrow(angleRad, isDowned)
    pcall(function()
        local sx, sy = ImGui.GetCursorScreenPos()
        local dl = ImGui.GetWindowDrawList()
        if not sx or not sy or not dl then return end
        local cx, cy = sx + 11, sy + 10
        local r = 9.5
        dl:AddCircleFilled(cx, cy, r, 0xB41E140F, 20)
        dl:AddCircle(cx, cy, r, 0xA0F0DCC8, 20, 1.2)
        local sinA, cosA = math.sin(angleRad), math.cos(angleRad)
        local tx, ty = cx + sinA * (r - 1.5), cy - cosA * (r - 1.5)
        local lx, ly = cx + math.sin(angleRad + 2.45) * (r - 2.5), cy - math.cos(angleRad + 2.45) * (r - 2.5)
        local rx, ry = cx + math.sin(angleRad - 2.45) * (r - 2.5), cy - math.cos(angleRad - 2.45) * (r - 2.5)
        local bx, by = cx - sinA * 2.5, cy + cosA * 2.5
        local arrowCol = isDowned and 0xFF3737FF or 0xFF28DCFF
        dl:AddTriangleFilled(tx, ty, lx, ly, bx, by, arrowCol)
        dl:AddTriangleFilled(tx, ty, bx, by, rx, ry, arrowCol)
        ImGui.Dummy(24, 20)
    end)
end

local function drawBuddyStatusHUD()
    if not CyberCoop.connected or not CyberCoop.showBuddyHUD then return end
    if not isInGameplay() or isInCutsceneOrBD() then return end

    local onlinePeers = CyberCoop:GetOnlinePeers()
    pcall(function()
        ImGui.SetNextWindowPos(24, 135, ImGuiCond.Always)
        ImGui.SetNextWindowSize(325, 0, ImGuiCond.Always)
        local flags = ImGuiWindowFlags.NoTitleBar + ImGuiWindowFlags.NoResize + ImGuiWindowFlags.NoMove + ImGuiWindowFlags.NoInputs + ImGuiWindowFlags.NoSavedSettings
        if ImGui.Begin("CyberCoopBuddyStatusHUD", flags) then
            ImGui.TextColored(0.25, 0.9, 1.0, 1.0, string.format("Отряд: %d / %d игроков", #onlinePeers + 1, CyberCoop.maxPlayers))

            if #onlinePeers == 0 then
                ImGui.TextColored(0.7, 0.7, 0.7, 1.0, "Ожидание напарников...")
            else
                local player = Game.GetPlayer()
                local playerPos = player and player:GetWorldPosition() or nil

                for idx, peer in ipairs(onlinePeers) do
                    if idx > 1 then ImGui.Separator() end
                    local genderTag = (peer.gender == "Female") and "Ж" or ((peer.gender == "Male") and "М" or "?")
                    local buddyPos = (peer.npc and IsDefined(peer.npc)) and peer.npc:GetWorldPosition() or peer.lastPos

                    local hasCoords = (playerPos and buddyPos)
                    local distStr = "--"
                    local arrowTag = ""
                    local angleRad, dz = 0.0, 0.0
                    if hasCoords then
                        distStr = string.format("%.0f м", getDist(playerPos, buddyPos))
                        angleRad, arrowTag, dz = getCompassDirection(playerPos, buddyPos)
                    end

                    ImGui.TextColored(0.95, 0.85, 0.25, 1.0, string.format("%s [%s]", peer.name, genderTag))
                    local statusText = "СПОКОЕН"
                    local sr, sg, sb = 0.3, 0.9, 0.45
                    if not peer.gender then
                        statusText = "ПОДКЛЮЧЕНИЕ"
                        sr, sg, sb = 0.7, 0.7, 0.7
                    elseif peer.isDowned then
                        statusText = "В НОКАУТЕ"
                        sr, sg, sb = 1.0, 0.2, 0.2
                    elseif peer.inScene then
                        if peer.sceneKind == "cutscene" then
                            statusText = "В КАТСЦЕНЕ"
                            sr, sg, sb = 0.95, 0.45, 0.95
                        else
                            statusText = "В ДИАЛОГЕ"
                            sr, sg, sb = 0.4, 0.85, 1.0
                        end
                    elseif peer.inCombat then
                        statusText = "В БОЮ"
                        sr, sg, sb = 1.0, 0.45, 0.15
                    elseif peer.inVeh then
                        statusText = "В ТРАНСПОРТЕ"
                        sr, sg, sb = 0.25, 0.85, 1.0
                    elseif peer.loco == "crouch" then
                        statusText = "СКРЫТНОСТЬ"
                        sr, sg, sb = 0.75, 0.5, 1.0
                    end
                    ImGui.SameLine()
                    ImGui.TextColored(sr, sg, sb, 1.0, string.format("[%s]", statusText))

                    ImGui.SameLine()
                    if CyberCoop.echoTestMode then
                        ImGui.TextColored(0.6, 0.85, 1.0, 1.0, "[ЭХО]")
                    else
                        local lag = peer.lastPacketTime or 0.0
                        local lr, lg, lb = 0.35, 0.95, 0.45
                        if lag >= 2.0 then
                            lr, lg, lb = 1.0, 0.25, 0.25
                        elseif lag >= 0.5 then
                            lr, lg, lb = 1.0, 0.85, 0.2
                        end
                        ImGui.TextColored(lr, lg, lb, 1.0, string.format("[%.1fс]", lag))
                    end

                    if hasCoords then
                        drawCompassArrow(angleRad, peer.isDowned)
                        ImGui.SameLine()
                        local elevStr = math.abs(dz) >= 3.0 and string.format(" (%+.0f м)", dz) or ""
                        ImGui.TextColored(0.35, 0.92, 1.0, 1.0, string.format("[%s] %s%s", arrowTag, distStr, elevStr))
                    end

                    local hpFrac = math.max(0.0, math.min(1.0, (peer.hpPct or 0) / 100.0))
                    local hpOverlay = string.format("HP: %d / %d (%d%%)", peer.hp or 0, peer.maxHp or 100, peer.hpPct or 0)
                    ImGui.ProgressBar(hpFrac, -1, 14, hpOverlay)

                    local armorFrac = math.max(0.0, math.min(1.0, (peer.armor or 0) / 1200.0))
                    local armorOverlay = string.format("БРОНЯ: %d", peer.armor or 0)
                    ImGui.ProgressBar(armorFrac, -1, 12, armorOverlay)
                end
            end
        end
        ImGui.End()
    end)
end

local function drawSinglePingMarker(winID, labelPrefix, ping, playerPos, camSys, screenW, screenH)
    if not ping or not ping.pos then return end
    pcall(function()
        local camPos = camSys:GetActiveCameraWorldPosition()
        local camFwd = camSys:GetActiveCameraForward()
        local camRight = camSys:GetActiveCameraRight()
        local camUp = camSys:GetActiveCameraUp()
        local fov = camSys:GetActiveCameraFOV()

        local dx = ping.pos.x - camPos.x
        local dy = ping.pos.y - camPos.y
        local dz = ping.pos.z - camPos.z

        local forwardDot = dx * camFwd.x + dy * camFwd.y + dz * camFwd.z
        if forwardDot <= 0.5 then return end

        local rightDot = dx * camRight.x + dy * camRight.y + dz * camRight.z
        local upDot = dx * camUp.x + dy * camUp.y + dz * camUp.z

        local aspect = screenW / screenH
        local tanHalfFov = math.tan(math.rad(fov * 0.5))
        local ndcX = rightDot / (forwardDot * tanHalfFov * aspect)
        local ndcY = upDot / (forwardDot * tanHalfFov)
        if math.abs(ndcX) > 1.05 or math.abs(ndcY) > 1.05 then return end

        local sx = (ndcX + 1.0) * 0.5 * screenW
        local sy = (1.0 - ndcY) * 0.5 * screenH
        local dist = playerPos and getDist(playerPos, ping.pos) or forwardDot

        local tagText, r, g, b = "СЮДА", 1.0, 0.85, 0.15
        if ping.kind == "enemy" then tagText, r, g, b = "ВРАГ", 1.0, 0.25, 0.25
        elseif ping.kind == "hack" then tagText, r, g, b = "ВЗЛОМ", 0.2, 0.95, 1.0 end

        ImGui.SetNextWindowPos(sx - 65, sy - 26, ImGuiCond.Always)
        local flags = ImGuiWindowFlags.NoTitleBar + ImGuiWindowFlags.NoResize + ImGuiWindowFlags.AlwaysAutoResize + ImGuiWindowFlags.NoMove + ImGuiWindowFlags.NoInputs + ImGuiWindowFlags.NoSavedSettings
        if ImGui.Begin(winID, flags) then
            ImGui.TextColored(r, g, b, 1.0, string.format("[%s: %s • %.0f м]", labelPrefix, tagText, dist))
        end
        ImGui.End()
    end)
end

local function drawPingsHUD()
    if not isInGameplay() or isInCutsceneOrBD() then return end
    local hasPeerPing = false
    for _, ping in pairs(CyberCoop.peerPings) do
        if ping and ping.pos then hasPeerPing = true; break end
    end
    if not CyberCoop.myPing and not hasPeerPing then return end
    pcall(function()
        local player = Game.GetPlayer()
        local playerPos = player and player:GetWorldPosition() or nil
        local camSys = Game.GetCameraSystem()
        local w, h = getScreenSizeSafe()
        drawSinglePingMarker("CyberCoopMyPingHUD", "МОЯ МЕТКА", CyberCoop.myPing, playerPos, camSys, w, h)
        for key, ping in pairs(CyberCoop.peerPings) do
            if ping and ping.pos then
                drawSinglePingMarker("CyberCoopPeerPing_" .. key, ping.sender or "Напарник", ping, playerPos, camSys, w, h)
            end
        end
    end)
end

local function drawChatHUD()
    if not isInGameplay() or isInCutsceneOrBD() then return end
    local hasHistory = (#CyberCoop.chatMessages > 0) and (
        CyberCoop.showUI or CyberCoop.quickChatOpen or CyberCoop.alwaysShowChat or CyberCoop.chatVisibleTimer > 0
    )
    if not hasHistory and not CyberCoop.quickChatOpen then return end

    pcall(function()
        local _, h = getScreenSizeSafe()
        if hasHistory then
            local histY = CyberCoop.quickChatOpen and (h - 282) or (h - 245)
            ImGui.SetNextWindowPos(24, histY, ImGuiCond.Always)
            ImGui.SetNextWindowSize(410, 175, ImGuiCond.Always)
            local histFlags = ImGuiWindowFlags.NoTitleBar + ImGuiWindowFlags.NoResize + ImGuiWindowFlags.NoMove + ImGuiWindowFlags.NoInputs + ImGuiWindowFlags.NoSavedSettings
            if ImGui.Begin("CyberCoopChatHUD", histFlags) then
                local startIdx = math.max(1, #CyberCoop.chatMessages - 7)
                for i = startIdx, #CyberCoop.chatMessages do
                    local m = CyberCoop.chatMessages[i]
                    if m.isSelf then
                        ImGui.TextColored(0.35, 0.9, 1.0, 1.0, string.format("[%s] %s:", m.time, m.sender))
                    else
                        ImGui.TextColored(1.0, 0.85, 0.25, 1.0, string.format("[%s] %s:", m.time, m.sender))
                    end
                    ImGui.SameLine()
                    ImGui.TextWrapped(m.text)
                end
            end
            ImGui.End()
        end

        if CyberCoop.quickChatOpen and not CyberCoop.showUI then
            ImGui.SetNextWindowPos(24, h - 102, ImGuiCond.Always)
            ImGui.SetNextWindowSize(410, 0, ImGuiCond.Always)
            local inputWinFlags = ImGuiWindowFlags.NoTitleBar + ImGuiWindowFlags.NoResize + ImGuiWindowFlags.AlwaysAutoResize + ImGuiWindowFlags.NoMove + ImGuiWindowFlags.NoSavedSettings
            if ImGui.Begin("CyberCoopQuickChatInput", inputWinFlags) then
                if CyberCoop.quickChatFocusPending then
                    ImGui.SetKeyboardFocusHere()
                    CyberCoop.quickChatFocusPending = false
                end
                local submitted = false
                CyberCoop.chatInput, submitted = ImGui.InputText("##QuickChatInput", CyberCoop.chatInput, 220, ImGuiInputTextFlags.EnterReturnsTrue)
                if submitted then
                    if CyberCoop.chatInput ~= "" then
                        CyberCoop:SendChatMessage(CyberCoop.chatInput)
                        CyberCoop.chatInput = ""
                    end
                    CyberCoop:CloseQuickChat()
                elseif isKeyPressedOnce("Escape") then
                    CyberCoop:CloseQuickChat()
                else
                    if ImGui.Button("Отправить") then
                        if CyberCoop.chatInput ~= "" then
                            CyberCoop:SendChatMessage(CyberCoop.chatInput)
                            CyberCoop.chatInput = ""
                        end
                        CyberCoop:CloseQuickChat()
                    end
                    ImGui.SameLine()
                    if ImGui.Button("Закрыть [Esc]") then
                        CyberCoop:CloseQuickChat()
                    end
                end
            end
            ImGui.End()
        end
    end)
end

local function drawSummonPromptHUD()
    local req = CyberCoop.pendingSummon
    if not req or not CyberCoop.connected or not isInGameplay() or isInCutsceneOrBD() then return end

    pcall(function()
        local w, _ = getScreenSizeSafe()
        local yPos = (CyberCoop.isDowned or CyberCoop:FindNearestDownedPeer(999.0) ~= nil) and 130 or 45
        ImGui.SetNextWindowPos(w * 0.5 - 210, yPos, ImGuiCond.Always)
        ImGui.SetNextWindowSize(420, 0, ImGuiCond.Always)
        local flags = ImGuiWindowFlags.NoResize + ImGuiWindowFlags.NoCollapse + ImGuiWindowFlags.NoMove + ImGuiWindowFlags.NoSavedSettings
        if ImGui.Begin("Запрос телепортации##CyberCoopSummonPrompt", flags) then
            ImGui.TextColored(0.95, 0.85, 0.25, 1.0, string.format("Напарник %s хочет вас телепортировать к себе", req.senderName))
            ImGui.TextColored(0.7, 0.85, 0.95, 1.0, string.format("Автоотклонение через %.0f сек.", math.max(0, req.ttl)))
            if ImGui.Button("Принять [Y]", 195, 28) then
                CyberCoop:AcceptPendingSummon()
            end
            ImGui.SameLine()
            if ImGui.Button("Отклонить [U]", 195, 28) then
                CyberCoop:DeclinePendingSummon(false)
            end
        end
        ImGui.End()
    end)
end

local function drawReviveHUD()
    if not CyberCoop.connected or not isInGameplay() or isInCutsceneOrBD() then return end
    local nearestDowned, nearestDist = CyberCoop:FindNearestDownedPeer(999.0)
    if not CyberCoop.isDowned and not nearestDowned then return end

    pcall(function()
        local w, _ = getScreenSizeSafe()
        ImGui.SetNextWindowPos(w * 0.5 - 185, 45, ImGuiCond.Always)
        local flags = ImGuiWindowFlags.NoTitleBar + ImGuiWindowFlags.NoResize + ImGuiWindowFlags.AlwaysAutoResize + ImGuiWindowFlags.NoMove + ImGuiWindowFlags.NoSavedSettings
        if ImGui.Begin("CyberCoopReviveHUD", flags) then
            if CyberCoop.isDowned then
                ImGui.TextColored(1.0, 0.25, 0.25, 1.0, string.format("ВЫ В НОКАУТЕ! Ждите напарников (%.0f сек.)", math.max(0, CyberCoop.downedTimer)))
                ImGui.Text("Нажмите [X], чтобы сдаться")
            elseif nearestDowned then
                ImGui.TextColored(1.0, 0.75, 0.15, 1.0, string.format("%s В НОКАУТЕ! Дистанция: %.1f м", string.upper(nearestDowned.name), nearestDist))
                if nearestDist <= 3.0 then
                    local pct = math.min(100, math.floor((CyberCoop.reviveProgress / CyberCoop.reviveDuration) * 100))
                    ImGui.Text(string.format("Удерживайте [H] чтобы поднять (%d%%)", pct))
                    ImGui.ProgressBar(CyberCoop.reviveProgress / CyberCoop.reviveDuration, 320, 14)
                else
                    ImGui.Text("Подойдите ближе 3 м для поднятия")
                end
            end
        end
        ImGui.End()
    end)
end

local function drawSnapshotAndCheckpointSection()
    if not ImGui.CollapsingHeader("Снапшот прогресса и кооп-чекпоинт") then return end

    ImGui.TextColored(0.25, 0.9, 1.0, 1.0, "Кооп-чекпоинт сессии (точка сбора отряда):")
    if CyberCoop.sessionCheckpoint then
        local cp = CyberCoop.sessionCheckpoint
        local distStr = ""
        if isInGameplay() then
            local p = Game.GetPlayer()
            if p then
                local d = getDist(p:GetWorldPosition(), Vector4.new(cp.x, cp.y, cp.z, 1.0))
                distStr = string.format(" (до точки: %.0f м)", d)
            end
        end
        ImGui.TextColored(0.35, 0.95, 0.45, 1.0, string.format("Точка: %s — %s%s", cp.district, cp.questTitle, distStr))
        ImGui.TextColored(0.7, 0.75, 0.8, 1.0, string.format("Сохранил: %s в %s (X: %.0f, Y: %.0f, Z: %.0f)", cp.savedBy, cp.savedAt, cp.x, cp.y, cp.z))
    else
        ImGui.TextColored(0.7, 0.7, 0.7, 1.0, "Чекпоинт сессии ещё не установлен хостом.")
    end

    if CyberCoop.isHost then
        if ImGui.Button("Сохранить кооп-чекпоинт здесь") then
            CyberCoop:SaveSessionCheckpoint()
        end
        if CyberCoop.sessionCheckpoint then
            ImGui.SameLine()
            if ImGui.Button("Вернуть весь отряд") then
                CyberCoop:RecallSquadToCheckpoint()
            end
        end
    end

    if CyberCoop.sessionCheckpoint and not CyberCoop.isDowned then
        if ImGui.Button("Вернуться к чекпоинту (я)") then
            CyberCoop:TeleportSelfToCheckpoint()
        end
    end

    if CyberCoop.sessionCheckpoint then
        if CyberCoop.sessionCheckpoint and not CyberCoop.isDowned then
            ImGui.SameLine()
        end
        if ImGui.Button("Очистить чекпоинт") then
            CyberCoop:ClearSessionCheckpoint(true)
        end
    end

    ImGui.Separator()

    ImGui.TextColored(0.95, 0.85, 0.25, 1.0, "Снапшоты прогресса игроков:")
    if ImGui.Button("Обновить и отправить мой снапшот") then
        CyberCoop:SendPlayerSnapshot(false)
    end

    local mySnap = CyberCoop.localSnapshot
    if mySnap then
        ImGui.Text(string.format("Вы (%s): Ур. %d | Реп. %d | HP %d/%d | Броня %d | %d €$", mySnap.name, mySnap.level, mySnap.streetCred, mySnap.curHp, mySnap.maxHp, mySnap.armor, mySnap.eddies))
        ImGui.TextColored(0.75, 0.85, 0.95, 1.0, string.format("Статы — Сила:%d Реакц:%d Техн:%d Инт:%d Хлад:%d%s", mySnap.body, mySnap.reflexes, mySnap.tech, mySnap.intelligence, mySnap.cool, (mySnap.relic and mySnap.relic > 0) and (" Рел:" .. tostring(mySnap.relic)) or ""))
    end

    local onlinePeers = CyberCoop:GetOnlinePeers()
    for _, peer in ipairs(onlinePeers) do
        ImGui.Separator()
        if peer.snapshot then
            local s = peer.snapshot
            ImGui.TextColored(0.35, 0.95, 0.45, 1.0, string.format("%s [%s]: Ур. %d | Реп. %d | %d €$", peer.name, s.role or "Игрок", s.level or 1, s.streetCred or 1, s.eddies or 0))
            ImGui.Text(string.format("Статы — Сила:%d Реакц:%d Техн:%d Инт:%d Хлад:%d%s", s.body or 3, s.reflexes or 3, s.tech or 3, s.intelligence or 3, s.cool or 3, (s.relic and s.relic > 0) and (" Рел:" .. tostring(s.relic)) or ""))
            ImGui.TextColored(0.7, 0.75, 0.8, 1.0, string.format("Район: %s | Оружие: %s (обновлён %s)", s.district or "?", s.weaponName or "?", s.receivedAt or "--"))
        else
            ImGui.TextColored(0.7, 0.7, 0.7, 1.0, string.format("%s: снапшот ещё не получен", peer.name))
        end
    end
end

local function drawTradeSection()
    if not ImGui.CollapsingHeader("Передача эдди и предметов") then return end
    local onlinePeers = CyberCoop:GetOnlinePeers()
    local selectedPeer = CyberCoop:GetSelectedTradePeer()

    if #onlinePeers > 0 then
        ImGui.Text("Кому передать:")
        for i, p in ipairs(onlinePeers) do
            if i > 1 then ImGui.SameLine() end
            if ImGui.RadioButton(p.name .. "##trade_peer_" .. tostring(i), selectedPeer and selectedPeer.key == p.key) then
                CyberCoop.selectedTradePeerKey = p.key
                selectedPeer = p
            end
        end
    elseif CyberCoop.echoTestMode then
        ImGui.TextColored(0.7, 0.9, 1.0, 1.0, "Режим эхо-теста (локальная проверка)")
    else
        ImGui.TextColored(0.7, 0.7, 0.7, 1.0, "Подключите напарника для передачи")
    end

    local eddies = CyberCoop:GetPlayerEddies()
    ImGui.TextColored(0.95, 0.85, 0.25, 1.0, string.format("Ваш баланс: %d €$", eddies))
    CyberCoop.tradeEddiesAmount = ImGui.InputInt("Сумма €$", CyberCoop.tradeEddiesAmount, 100, 1000)
    if CyberCoop.tradeEddiesAmount < 1 then CyberCoop.tradeEddiesAmount = 1 end

    if ImGui.Button("+1 000 €$") then CyberCoop.tradeEddiesAmount = CyberCoop.tradeEddiesAmount + 1000 end
    ImGui.SameLine()
    if ImGui.Button("+10 000 €$") then CyberCoop.tradeEddiesAmount = CyberCoop.tradeEddiesAmount + 10000 end
    ImGui.SameLine()
    if ImGui.Button("Перевести эдди") then
        if CyberCoop.connected then CyberCoop:SendEddies(CyberCoop.tradeEddiesAmount)
        else CyberCoop:PushChatMessage("Система", "Сначала подключитесь к серверу.", true) end
    end

    ImGui.Separator()
    if ImGui.Button("Обновить рюкзак") then CyberCoop:RefreshInventoryCache() end
    ImGui.SameLine()
    CyberCoop.tradeFilter = ImGui.InputText("Поиск", CyberCoop.tradeFilter, 64)

    local filterLower = string.lower(CyberCoop.tradeFilter or "")
    local filteredIndices = {}
    for idx, entry in ipairs(CyberCoop.inventoryCache) do
        if filterLower == "" or string.find(string.lower(entry.fullName), filterLower, 1, true) then
            table.insert(filteredIndices, idx)
        end
    end

    if ImGui.BeginChild("CyberCoopInvList", 0, 140, true) then
        if #filteredIndices == 0 then
            ImGui.Text("Нет доступных предметов")
        else
            for _, idx in ipairs(filteredIndices) do
                local entry = CyberCoop.inventoryCache[idx]
                local label = string.format("%s (x%d)##item_%d", entry.fullName, entry.qty, idx)
                if ImGui.Selectable(label, CyberCoop.selectedItemIndex == idx) then
                    CyberCoop.selectedItemIndex = idx
                    CyberCoop.tradeItemQty = 1
                end
            end
        end
    end
    ImGui.EndChild()

    local selectedEntry = CyberCoop.inventoryCache[CyberCoop.selectedItemIndex]
    if selectedEntry then
        if selectedEntry.qty > 1 then
            CyberCoop.tradeItemQty = ImGui.InputInt("Количество", CyberCoop.tradeItemQty)
            if CyberCoop.tradeItemQty < 1 then CyberCoop.tradeItemQty = 1
            elseif CyberCoop.tradeItemQty > selectedEntry.qty then CyberCoop.tradeItemQty = selectedEntry.qty end
        else
            CyberCoop.tradeItemQty = 1
        end
        if ImGui.Button(string.format("Передать: %s (x%d)", selectedEntry.fullName, CyberCoop.tradeItemQty)) then
            if CyberCoop.connected then CyberCoop:SendInventoryItem(selectedEntry, CyberCoop.tradeItemQty)
            else CyberCoop:PushChatMessage("Система", "Сначала подключитесь к серверу.", true) end
        end
    end
end

registerForEvent("onDraw", function()
    drawMainMenuCoopLauncher()
    drawBuddyStatusHUD()
    drawPingsHUD()
    drawChatHUD()
    drawReviveHUD()
    drawSummonPromptHUD()

    if not CyberCoop.showUI then return end

    pcall(function()
        ImGui.SetNextWindowPos(360, 120, ImGuiCond.FirstUseEver)
        ImGui.SetNextWindowSize(460, 0, ImGuiCond.FirstUseEver)
        if ImGui.Begin("CyberCoop") then
            local configChanged, c = false, false

            CyberCoop.playerName, c = ImGui.InputText("Ваш ник", CyberCoop.playerName, 32)
            configChanged = configChanged or c

            CyberCoop.host, c = ImGui.InputText("IP сервера", CyberCoop.host, 64)
            configChanged = configChanged or c

            CyberCoop.port, c = ImGui.InputInt("Port", CyberCoop.port)
            configChanged = configChanged or c

            CyberCoop.isHost, c = ImGui.Checkbox("Я Хост (раздаю квесты)", CyberCoop.isHost)
            configChanged = configChanged or c

            CyberCoop.autoConnect, c = ImGui.Checkbox("Автоподключение при загрузке сейва", CyberCoop.autoConnect)
            configChanged = configChanged or c

            CyberCoop.autoReconnect, c = ImGui.Checkbox("Автопереподключение при обрыве", CyberCoop.autoReconnect)
            configChanged = configChanged or c

            local nextEcho, echoClicked = ImGui.Checkbox("Тестовый режим (эхо-соло)##main", CyberCoop.echoTestMode)
            if echoClicked then
                CyberCoop:SetEchoTestMode(nextEcho)
                configChanged = true
            end

            if not CyberCoop.connected then
                if ImGui.Button("Подключиться") then CyberCoop:Connect() end
            else
                if ImGui.Button("Отключиться") then CyberCoop:Disconnect() end
            end

            local onlinePeers = CyberCoop:GetOnlinePeers()
            ImGui.Separator()
            ImGui.Text(string.format("Сервер: %s | Игроков: %d / %d", CyberCoop.connected and "Онлайн" or "Офлайн", #onlinePeers + (CyberCoop.connected and 1 or 0), CyberCoop.maxPlayers))
            if #onlinePeers > 0 then
                local names = {}
                for _, p in ipairs(onlinePeers) do
                    local lagTag = CyberCoop.echoTestMode and "эхо" or string.format("%.1fс", p.lastPacketTime or 0.0)
                    table.insert(names, string.format("%s (%s)", p.name, lagTag))
                end
                ImGui.Text("Напарники: " .. table.concat(names, ", "))
            end
            ImGui.Text("Задание хоста: " .. CyberCoop.remoteQuestTitle)

            CyberCoop.showBuddyHUD, c = ImGui.Checkbox("Показывать HUD-виджет напарника", CyberCoop.showBuddyHUD)
            configChanged = configChanged or c

            CyberCoop.showBuddyOnMap, c = ImGui.Checkbox("Показывать метку напарника на карте", CyberCoop.showBuddyOnMap)
            configChanged = configChanged or c

            drawSnapshotAndCheckpointSection()

            if ImGui.CollapsingHeader("Сложность и множитель врагов") then
                if CyberCoop.isHost then
                    ImGui.TextColored(0.95, 0.85, 0.25, 1.0, "Режим: " .. CyberCoop:GetEnemyScaleModeLabel())
                    if ImGui.RadioButton("Выкл (x1)##scale_off", CyberCoop.enemyScaleMode == "off") then
                        CyberCoop.enemyScaleMode = "off"
                        CyberCoop:ClearAllExtraEnemies(true)
                        configChanged = true
                    end
                    ImGui.SameLine()
                    if ImGui.RadioButton("Авто##scale_auto", CyberCoop.enemyScaleMode == "auto") then
                        CyberCoop.enemyScaleMode = "auto"
                        configChanged = true
                    end
                    ImGui.SameLine()
                    if ImGui.RadioButton("x2##scale_x2", CyberCoop.enemyScaleMode == "x2") then
                        CyberCoop.enemyScaleMode = "x2"
                        configChanged = true
                    end
                    ImGui.SameLine()
                    if ImGui.RadioButton("x3##scale_x3", CyberCoop.enemyScaleMode == "x3") then
                        CyberCoop.enemyScaleMode = "x3"
                        configChanged = true
                    end
                    ImGui.TextWrapped("Боссы, киберпсихи и сюжетные цели не дублируются. Активных клонов: " .. tostring(#CyberCoop.extraEnemies) .. " / " .. tostring(CyberCoop.maxExtraEnemies))
                    if #CyberCoop.extraEnemies > 0 then
                        if ImGui.Button("Очистить доп. врагов") then
                            CyberCoop:ClearAllExtraEnemies(true)
                        end
                    end
                else
                    ImGui.TextColored(0.7, 0.85, 0.95, 1.0, "Множитель врагов управляется хостом сессии.")
                    ImGui.Text("Активных доп. врагов на сцене: " .. tostring(#CyberCoop.extraEnemies))
                end
            end

            drawTradeSection()

            if ImGui.CollapsingHeader("Чат и 3D-метки") then
                CyberCoop.alwaysShowChat, c = ImGui.Checkbox("Не скрывать окно чата в игре", CyberCoop.alwaysShowChat)
                configChanged = configChanged or c

                CyberCoop.quickChatKeyEnabled, c = ImGui.Checkbox("Открывать быстрый чат по [T] в игре", CyberCoop.quickChatKeyEnabled)
                configChanged = configChanged or c

                CyberCoop.radioKeysEnabled, c = ImGui.Checkbox("Тактические радио-команды по [F1–F4] в игре", CyberCoop.radioKeysEnabled)
                configChanged = configChanged or c

                for idx, cmd in ipairs(TACTICAL_RADIO_COMMANDS) do
                    if idx > 1 and idx ~= 3 then ImGui.SameLine() end
                    if ImGui.Button(string.format("[%s] %s", cmd.key, cmd.short)) then
                        CyberCoop:SendRadioCommand(idx)
                    end
                end

                local submitted = false
                CyberCoop.chatInput, submitted = ImGui.InputText("##ChatInput", CyberCoop.chatInput, 180, ImGuiInputTextFlags.EnterReturnsTrue)
                ImGui.SameLine()
                if ImGui.Button("Отправить") or submitted then
                    if CyberCoop.chatInput ~= "" then
                        CyberCoop:SendChatMessage(CyberCoop.chatInput)
                        CyberCoop.chatInput = ""
                    end
                end

                if ImGui.Button("Иду к тебе") then CyberCoop:SendChatMessage("Иду к тебе!") end
                ImGui.SameLine()
                if ImGui.Button("В атаку!") then CyberCoop:SendChatMessage("Начинаем штурм!") end
                ImGui.SameLine()
                if ImGui.Button("Стелс") then CyberCoop:SendChatMessage("Работаем тихо, по стелсу.") end

                ImGui.Separator()
                CyberCoop.pingKeyEnabled, c = ImGui.Checkbox("Ставить 3D-метку по клавише [B]", CyberCoop.pingKeyEnabled)
                configChanged = configChanged or c

                if ImGui.Button("Поставить 3D-метку") then CyberCoop:PlaceWorldPing() end
                ImGui.SameLine()
                if ImGui.Button("Очистить метки") then CyberCoop:ClearAllPings() end
            end

            if ImGui.CollapsingHeader("Транспорт и напарники") then
                CyberCoop.summonKeyEnabled, c = ImGui.Checkbox("Призыв напарников по клавише [N]", CyberCoop.summonKeyEnabled)
                configChanged = configChanged or c

                if CyberCoop.connected and #onlinePeers > 0 and not CyberCoop.isDowned then
                    if ImGui.Button("Призвать всех к себе [N]") then
                        CyberCoop:RequestSummonPeer(nil)
                    end
                end

                if CyberCoop.isDowned then
                    if ImGui.Button("Сдаться (Обнуление)") then CyberCoop:GiveUp() end
                end
                for _, p in ipairs(onlinePeers) do
                    if p.veh and IsDefined(p.veh) and not CyberCoop.isDowned then
                        if not CyberCoop.isRidingAsPassenger then
                            if ImGui.Button("Пассажиром к: " .. p.name) then CyberCoop:BoardPeerVehicle(p) end
                        elseif CyberCoop.passengerTargetKey == p.key then
                            if ImGui.Button("Выйти из машины: " .. p.name) then CyberCoop:LeaveBuddyVehicle() end
                        end
                    end
                    if not CyberCoop.isDowned then
                        if ImGui.Button("Призвать к себе: " .. p.name) then
                            CyberCoop:RequestSummonPeer(p)
                        end
                        if p.lastPos then
                            ImGui.SameLine()
                            if ImGui.Button("Телепорт к: " .. p.name) then
                                local pos = p.lastPos
                                Game.GetTeleportationFacility():Teleport(Game.GetPlayer(), Vector4.new(pos.x + 1.5, pos.y, pos.z, 1.0), EulerAngles.new(0, 0, 0))
                            end
                        end
                    end
                end
                if CyberCoop.connected then
                    if ImGui.Button("Обновить одежду сейчас") then CyberCoop:SyncEquippedGear(true) end
                end
                ImGui.Separator()
                if ImGui.Button("Удалить всех напарников") then
                    for _, p in pairs(CyberCoop.peers) do
                        CyberCoop:DespawnPeer(p)
                        p.gender = nil
                    end
                end
            end

            if configChanged then CyberCoop:SaveConfig() end
        end
        ImGui.End()
    end)
end)

registerForEvent("onShutdown", function()
    CyberCoop:SaveConfig()
    CyberCoop:ClearAllExtraEnemies(false)
    CyberCoop:ClearAllPeerMapMappins()
    CyberCoop:ClearSessionCheckpointMappin()
    CyberCoop:ClearAllPings()
    if CyberCoop.isDowned then CyberCoop:ExitDownedState(25.0) end
    CyberCoop:EnsureGodMode(false)
    CyberCoop:Disconnect()
end)