local ESX = exports["es_extended"]:getSharedObject()
local isOpen = false
local hasState = false
local lastActive = false
local lastPayload = nil
local pendingOpen = false
local airdropProp = nil
local parachuteProp = nil
local airdropBlip = nil
local airdropCollisionProp = nil

local AIRDROP_MODEL = `supplydrop`
local PARACHUTE_MODEL = `prop_v_parachute`
local AIRDROP_LOCATIONS = {
  { coords = vector3(61.6148, -1504.0977, 29.3371), heading = 137.8559 },
  { coords = vector3(763.4875, -2064.2927, 29.3558), heading = 267.4883 },
  { coords = vector3(709.8714, -2785.2993, 6.4828), heading = 164.9858 },
  { coords = vector3(119.4543, -1869.8314, 24.2028), heading = 64.8451 },
  { coords = vector3(-404.0150, -1403.6597, 38.3721), heading = 6.0329 },
  { coords = vector3(-1078.7389, -763.8384, 19.3515), heading = 53.5929 },
  { coords = vector3(-1518.1290, 2140.6055, 56.0274), heading = 42.9092 }
}
local TEXTUI_TEXT = 'Press E to open'
local MARKER_TYPE = 29
local MARKER_COLOR = { r = 245, g = 210, b = 66, a = 180 }
local BLIP_RADIUS = 40.0
local BLIP_COLOR = 5
local currentStashId = nil
local airdropLanded = false
local currentAirdrop = nil
local airdropCleanupTimer = nil
local businessRadiusBlip = nil
local racerActive = false
local racerInside = false
local racerBurning = false
local racerFxHandle = nil
local racerTarget = nil
local racerTargetBlip = nil
local racerTargetActive = false
local racerStart = nil
local racerStartBlip = nil
local revolverActive = false
local revolverJoined = false
local revolverInBucket = false
local revolverPhase = 'idle'
local revolverCountdown = 0
local revolverCam = nil
local allowedWeapons = nil
local revolverWeaponThread = nil
local revolverHudTimer = nil
local revolverOrigin = nil
local revolverUiOpen = false
local printingMachineProp = nil
local placedPrintingMachine = nil
local showPlaceMarker = false
local hasPickedUp = false
local isPlayerInFamily = false
local lastFamilyCheck = 0
local lastPickupTime = 0
local moneyAvailable = false
local cayoActive = false
local businessActive = false
local inCayoBucket = false
local cayoOrigin = nil
local cayoTimerRemaining = 0
local cayoOutpostShown = false
local cayoCaptureRemaining = 0
local cayoOutpostBlips = {}
local cayoUiOpen = false
local harborActive = false
local harborSphereActive = false
local harborInside = false
local harborExitCountdown = nil
local harborEnterOpen = false
local harborDeniedAt = 0
local harborHudVisible = false
local harborFamilyData = {}
local businessInside = false
local businessExitCountdown = nil
local businessHudVisible = false
local businessFamilyData = {}
local businessEnteredOnce = false
local businessDeniedAt = 0
local businessLateDeniedAt = 0
local businessEnterPending = false
local businessRemaining = 0
local businessHudTimer = nil
local businessInfo = {}
local lastBusinessMeta = {}
local harborPickup = nil
local businessPickups = {}
local REVOLVER_POS = vector3(517.6461, -2978.8740, 6.0444)
local REVOLVER_HEADING = 175.5641
local REVOLVER_RADIUS = 50.0
local REVOLVER_MARKER_COLOR = { r = 255, g = 60, b = 60, a = 120 }
local REVOLVER_MARKER_TYPE = 29
local REVOLVER_MARKER_HEIGHT = 12.0
local RACER_POS = vector3(0.0, 0.0, 0.0)
local RACER_HEADING = 0.0
local RACER_MARKER_TYPE = 1
local RACER_MARKER_SCALE = vector3(25.0, 25.0, 4.0)
local RACER_MARKER_COLOR = { r = 220, g = 20, b = 20, a = 170 }
local RACER_PTFX_DICT = 'core'
local RACER_PTFX_NAME = 'ent_amb_foundry_molten_pour'
local RACER_TRUNK_BONES = { 'boot', 'boot_dummy', 'chassis_dummy' }
local RACER_TARGET_MARKER_SCALE = vector3(25.0, 25.0, 4.0)
local effectTestHandle = nil
local MONEY_TEXT_PICKUP = 'Press E to pick up'
local MONEY_TEXT_PLACE = 'Press E to place'
local MONEY_TEXT_STEAL = 'Press E to steal'
local CAYO_BUCKET = 6050
local CAYO_SPAWN = vector3(5481.6631, -5859.4712, 19.9107)
local CAYO_HEADING = 145.0
local CAYO_SAFE_ZONE = vector3(5481.6631, -5859.4712, 19.9107)
local CAYO_CAPTURE_SECONDS = 1800
local CAYO_OUTPOSTS = {
  vector3(5265.2383, -5426.6602, 65.5879),
  vector3(5150.3872, -4940.4575, 14.3480),
  vector3(4891.2461, -5461.0830, 30.7541),
  vector3(5118.5967, -5524.5425, 54.0882)
}
local HARBOR_POS = vector3(34.0986, -2720.8948, 2.1369)
local HARBOR_RADIUS_X = 80.0
local HARBOR_RADIUS_Y = 80.0
local HARBOR_HEIGHT = 80.0
local HARBOR_MARKER_COLOR = { r = 0, g = 100, b = 255, a = 100 }
local HARBOR_PICKUP_MARKER = 40
local AIRDROP_SOUND = 'airdrop_fall'
local AIRDROP_SOUND_URL = 'https://cfx-nui-mk-events/sounds/airdrop.mp3'
local BUSINESS_POS = vector3(772.5244, -432.5386, 20.8935)
local BUSINESS_HEADING = 275.2141
local BUSINESS_RADIUS = 90.0
local BUSINESS_MARKER_COLOR = { r = 0, g = 100, b = 255, a = 100 }

local function getGroundZ(coords)
  local startZ = coords.z + 300.0
  local endZ = coords.z - 300.0
  local ray = StartShapeTestRay(coords.x, coords.y, startZ, coords.x, coords.y, endZ, 1, -1, 0)
  local _, hit, hitCoords = GetShapeTestResult(ray)
  if hit and hitCoords then
    return hitCoords.z
  end
  local found, groundZ = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z + 50.0, 0)
  if found then
    return groundZ
  end
  return coords.z
end

local function setUi(open, data)
  isOpen = open
  SetNuiFocus(open, open)
  if open then
    SendNUIMessage({
      action = 'open',
      event = data or {
        title = 'Airdrop',
        seconds = 0,
        active = false
      }
    })
  else
    SendNUIMessage({ action = 'close' })
  end
end

local function stopAirdropSound()
  if exports.xsound then
    exports.xsound:Destroy(AIRDROP_SOUND)
  end
end

local function playAirdropSound(coords)
  if not exports.xsound then
    return
  end
  stopAirdropSound()
  exports.xsound:PlayUrlPos(AIRDROP_SOUND, AIRDROP_SOUND_URL, 1.6, coords, false)
  exports.xsound:Distance(AIRDROP_SOUND, 100000.0)
  CreateThread(function()
    Wait(4000)
    if exports.xsound then
      exports.xsound:setVolume(AIRDROP_SOUND, 0.8)
    end
    Wait(2000)
    if exports.xsound then
      exports.xsound:setVolume(AIRDROP_SOUND, 0.4)
    end
    Wait(1000)
    stopAirdropSound()
  end)
end

local function updateBusinessBlip(active)
  if businessRadiusBlip and DoesBlipExist(businessRadiusBlip) then
    RemoveBlip(businessRadiusBlip)
  end
  businessRadiusBlip = nil
  if not active then
    return
  end
  businessRadiusBlip = AddBlipForRadius(BUSINESS_POS.x, BUSINESS_POS.y, BUSINESS_POS.z, BUSINESS_RADIUS)
  SetBlipColour(businessRadiusBlip, BLIP_COLOR)
  SetBlipAlpha(businessRadiusBlip, 140)
end

local function stopBusinessHudTimer()
  if businessHudTimer then
    ClearTimeout(businessHudTimer)
    businessHudTimer = nil
  end
end

local function startBusinessHudTimer()
  stopBusinessHudTimer()
  local function tick()
    if not businessHudVisible then
      businessHudTimer = nil
      return
    end
    if businessRemaining > 0 then
      businessRemaining = businessRemaining - 1
    end
    SendNUIMessage({ action = 'businessHudTimer', seconds = businessRemaining })
    businessHudTimer = SetTimeout(1000, tick)
  end
  businessHudTimer = SetTimeout(1000, tick)
end

RegisterCommand('events', function()
  pendingOpen = true
  TriggerServerEvent('mk-events:requestState')
end, false)

RegisterCommand('harbor', function()
  TriggerServerEvent('mk-events:harbor')
end, false)

local function removeAirdropProp()
  if airdropBlip and DoesBlipExist(airdropBlip) then
    RemoveBlip(airdropBlip)
  end
  airdropBlip = nil
  if airdropCollisionProp and DoesEntityExist(airdropCollisionProp) then
    DeleteEntity(airdropCollisionProp)
  end
  airdropCollisionProp = nil
  stopAirdropSound()
  if airdropCleanupTimer then
    ClearTimeout(airdropCleanupTimer)
    airdropCleanupTimer = nil
  end
  if parachuteProp and DoesEntityExist(parachuteProp) then
    DeleteEntity(parachuteProp)
  end
  parachuteProp = nil
  if airdropProp and DoesEntityExist(airdropProp) then
    DeleteEntity(airdropProp)
  end
  airdropProp = nil
  airdropLanded = false
  currentStashId = nil
  if lib and lib.hideTextUI then
    lib.hideTextUI()
  end
end

local function spawnAirdropProp()
  removeAirdropProp()
  currentAirdrop = AIRDROP_LOCATIONS[math.random(#AIRDROP_LOCATIONS)]
  local coords = currentAirdrop.coords
  local heading = currentAirdrop.heading
  TriggerServerEvent('mk-events:airdropSound', { x = coords.x, y = coords.y, z = coords.z })
  RequestModel(AIRDROP_MODEL)
  RequestModel(PARACHUTE_MODEL)
  local collisionModel = `prop_container_05a`
  RequestModel(collisionModel)
  while not HasModelLoaded(AIRDROP_MODEL) do
    Wait(0)
  end
  while not HasModelLoaded(PARACHUTE_MODEL) do
    Wait(0)
  end
  while not HasModelLoaded(collisionModel) do
    Wait(0)
  end
  airdropProp = CreateObject(AIRDROP_MODEL, coords.x, coords.y, coords.z + 180.0, true, true, false)
  SetEntityAsMissionEntity(airdropProp, true, true)
  SetEntityHeading(airdropProp, heading)
  parachuteProp = CreateObject(PARACHUTE_MODEL, coords.x, coords.y, coords.z + 220.0, true, true, false)
  SetEntityAsMissionEntity(parachuteProp, true, true)
  AttachEntityToEntity(parachuteProp, airdropProp, 0, 0.0, 0.0, 7.4, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
  airdropBlip = AddBlipForRadius(coords.x, coords.y, coords.z, BLIP_RADIUS)
  SetBlipColour(airdropBlip, BLIP_COLOR)
  SetBlipAlpha(airdropBlip, 140)
  FreezeEntityPosition(airdropProp, false)
  local groundZ = getGroundZ(coords)
  SetEntityCollision(airdropProp, true, true)
  local dropZ = coords.z + 180.0
  while dropZ > groundZ do
    dropZ = dropZ - 0.03
    SetEntityCoordsNoOffset(airdropProp, coords.x, coords.y, dropZ, false, false, false)
    Wait(25)
  end
  SetEntityCoordsNoOffset(airdropProp, coords.x, coords.y, groundZ, false, false, false)
  SetEntityCollision(airdropProp, false, false)
  FreezeEntityPosition(airdropProp, true)
  SetEntityDynamic(airdropProp, false)
  SetEntityInvincible(airdropProp, true)
  airdropCollisionProp = CreateObject(collisionModel, coords.x, coords.y, coords.z, false, false, false)
  SetEntityHeading(airdropCollisionProp, heading)
  SetEntityCoordsNoOffset(airdropCollisionProp, coords.x, coords.y, groundZ, false, false, false)
  FreezeEntityPosition(airdropCollisionProp, true)
  SetEntityCollision(airdropCollisionProp, true, true)
  SetEntityAlpha(airdropCollisionProp, 0, false)
  SetEntityInvincible(airdropCollisionProp, true)
  if parachuteProp and DoesEntityExist(parachuteProp) then
    DeleteEntity(parachuteProp)
    parachuteProp = nil
  end
  airdropLanded = true
  SetModelAsNoLongerNeeded(AIRDROP_MODEL)
  SetModelAsNoLongerNeeded(PARACHUTE_MODEL)
  SetModelAsNoLongerNeeded(collisionModel)
end

RegisterCommand('airdrop', function()
  TriggerServerEvent('mk-events:createAirdrop')
  spawnAirdropProp()
end, false)

RegisterCommand('effects', function(_, args)
  local effectName = args[1]
  local dictName = args[2] or 'core'
  if not effectName then
    ESX.ShowNotification('Usage: /effects <effectName> [dict]', 'error', 4000)
    return
  end
  if effectTestHandle then
    StopParticleFxLooped(effectTestHandle, false)
    effectTestHandle = nil
  end
  RequestNamedPtfxAsset(dictName)
  while not HasNamedPtfxAssetLoaded(dictName) do
    Wait(0)
  end
  UseParticleFxAssetNextCall(dictName)
  local coords = GetEntityCoords(PlayerPedId())
  effectTestHandle = StartParticleFxLoopedAtCoord(
    effectName,
    coords.x + 1.0, coords.y, coords.z,
    0.0, 0.0, 0.0,
    1.0,
    false, false, false, false
  )
  ESX.ShowNotification(('Effect: %s (dict: %s)'):format(effectName, dictName), 'info', 4000)
end, false)


RegisterNetEvent('mk-events:startAirdrop', function()
  TriggerServerEvent('mk-events:createAirdrop')
  spawnAirdropProp()
  if airdropCleanupTimer then
    ClearTimeout(airdropCleanupTimer)
  end
  airdropCleanupTimer = SetTimeout(300000, function()
    removeAirdropProp()
  end)
end)

RegisterNetEvent('mk-events:airdropSound', function(coords)
  if not coords then
    return
  end
  local pos = vector3(coords.x, coords.y, coords.z)
  playAirdropSound(pos)
end)

RegisterNetEvent('mk-events:airdropCreated', function(stashId)
  currentStashId = stashId
end)

CreateThread(function()
  local textShown = false
  while true do
    Wait(0)
    if racerActive and racerStart then
      DrawMarker(
        RACER_MARKER_TYPE,
        racerStart.coords.x, racerStart.coords.y, racerStart.coords.z - 1.0,
        0.0, 0.0, 0.0,
        0.0, 0.0, racerStart.heading or 0.0,
        RACER_MARKER_SCALE.x, RACER_MARKER_SCALE.y, RACER_MARKER_SCALE.z,
        RACER_MARKER_COLOR.r, RACER_MARKER_COLOR.g, RACER_MARKER_COLOR.b, RACER_MARKER_COLOR.a,
        false, true, 2, false, nil, nil, false
      )
      local ped = PlayerPedId()
      local distToRacer = #(GetEntityCoords(ped) - racerStart.coords)
      local isInside = distToRacer <= (RACER_MARKER_SCALE.x * 0.5)
      if isInside and not racerInside then
        if IsPedInAnyVehicle(ped, false) then
          local veh = GetVehiclePedIsIn(ped, false)
          if GetPedInVehicleSeat(veh, -1) == ped then
            ESX.ShowNotification('You got the burning status. Now drive to location.', 'warning', 5000)
            if not racerBurning then
              RequestNamedPtfxAsset(RACER_PTFX_DICT)
              while not HasNamedPtfxAssetLoaded(RACER_PTFX_DICT) do
                Wait(0)
              end
              UseParticleFxAssetNextCall(RACER_PTFX_DICT)
              local boneIndex = -1
              for i = 1, #RACER_TRUNK_BONES do
                boneIndex = GetEntityBoneIndexByName(veh, RACER_TRUNK_BONES[i])
                if boneIndex ~= -1 then
                  break
                end
              end
              if boneIndex ~= -1 then
                racerFxHandle = StartParticleFxLoopedOnEntityBone(
                  RACER_PTFX_NAME,
                  veh,
                  0.0, -0.2, -0.4,
                  0.0, 0.0, 0.0,
                  boneIndex,
                  1.6,
                  false, false, false
                )
              else
                racerFxHandle = StartParticleFxLoopedOnEntity(
                  RACER_PTFX_NAME,
                  veh,
                  0.0, -1.4, -0.2,
                  0.0, 0.0, 0.0,
                  1.6,
                  false, false, false
                )
              end
              racerBurning = true
            end
            TriggerServerEvent('mk-events:startRacer')
          else
            ESX.ShowNotification('You must be driving a vehicle to enter.', 'error', 4000)
          end
        else
          ESX.ShowNotification('You must be in a vehicle to enter.', 'error', 4000)
        end
      end
      racerInside = isInside
    else
      racerInside = false
    end
    if racerTargetActive and racerTarget then
      DrawMarker(
        RACER_MARKER_TYPE,
        racerTarget.coords.x, racerTarget.coords.y, racerTarget.coords.z - 1.0,
        0.0, 0.0, 0.0,
        0.0, 0.0, racerTarget.heading or 0.0,
        RACER_TARGET_MARKER_SCALE.x, RACER_TARGET_MARKER_SCALE.y, RACER_TARGET_MARKER_SCALE.z,
        RACER_MARKER_COLOR.r, RACER_MARKER_COLOR.g, RACER_MARKER_COLOR.b, RACER_MARKER_COLOR.a,
        false, true, 2, false, nil, nil, false
      )
      if racerBurning then
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped then
          local distTarget = #(GetEntityCoords(ped) - racerTarget.coords)
          if distTarget <= (RACER_TARGET_MARKER_SCALE.x * 0.5) then
            TriggerServerEvent('mk-events:finishRacer')
          end
        end
      end
    end
    if airdropProp and DoesEntityExist(airdropProp) and airdropLanded then
      local forward = GetEntityForwardVector(airdropProp)
      local markerPos = GetEntityCoords(airdropProp) + (forward * -2.5)
      DrawMarker(
        MARKER_TYPE,
        markerPos.x, markerPos.y, markerPos.z + 0.5,
        0.0, 0.0, 0.0,
        0.0, 0.0, 0.0,
        1.1, 1.1, 1.1,
        MARKER_COLOR.r, MARKER_COLOR.g, MARKER_COLOR.b, MARKER_COLOR.a,
        false, true, 2, false, nil, nil, false
      )

      local playerPos = GetEntityCoords(PlayerPedId())
      local dist = #(playerPos - markerPos)
      if dist <= 2.0 then
        if not textShown and lib and lib.showTextUI then
          lib.showTextUI(TEXTUI_TEXT)
          textShown = true
        end
        if IsControlJustReleased(0, 38) and currentStashId then
          exports.ox_inventory:openInventory('stash', currentStashId)
        end
      elseif textShown then
        if lib and lib.hideTextUI then
          lib.hideTextUI()
        end
        textShown = false
      end
    else
      if textShown and lib and lib.hideTextUI then
        lib.hideTextUI()
        textShown = false
      end
    end
  end
end)

CreateThread(function()
  while true do
    local sleep = 1000
    if (revolverActive or revolverJoined) and revolverInBucket then
      local playerCoords = GetEntityCoords(PlayerPedId())
      local distance = #(playerCoords - REVOLVER_POS)
      sleep = distance < 500.0 and 0 or 200
      if distance < 500.0 then
        DrawMarker(
          28,
          REVOLVER_POS.x, REVOLVER_POS.y, REVOLVER_POS.z,
          0.0, 0.0, 0.0,
          0.0, 0.0, 0.0,
          REVOLVER_RADIUS, REVOLVER_RADIUS, REVOLVER_RADIUS,
          0, 100, 255, 100,
          false, true, 2, false, nil, nil, false
        )
      end
    end
    Wait(sleep)
  end
end)

CreateThread(function()
  while true do
    local sleep = 1000
    if businessActive then
      local playerCoords = GetEntityCoords(PlayerPedId())
      local distance = #(playerCoords - BUSINESS_POS)
      sleep = distance < 500.0 and 0 or 200
      if distance <= BUSINESS_RADIUS and not businessInside and not businessEnteredOnce and not businessEnterPending then
        if businessRemaining <= 300 then
          local currentTime = GetGameTimer()
          if currentTime - businessLateDeniedAt > 5000 then
            ESX.ShowNotification('Business war entry is closed (5 minutes left).', 'warning', 4000)
            businessLateDeniedAt = currentTime
          end
        else
          businessEnterPending = true
          TriggerServerEvent('mk-events:businessEnterRequest')
        end
      elseif businessInside and distance > BUSINESS_RADIUS and not businessExitCountdown then
        local countdown = 5
        local function tickExit()
          if businessInside and #(GetEntityCoords(PlayerPedId()) - BUSINESS_POS) <= BUSINESS_RADIUS then
            businessExitCountdown = nil
            return
          end
          ESX.ShowNotification(('You will exit in %d seconds.'):format(countdown), 'warning', 2000)
          countdown = countdown - 1
          if countdown >= 0 then
            businessExitCountdown = SetTimeout(1000, tickExit)
          else
            businessExitCountdown = nil
            if businessInside then
              businessInside = false
              businessHudVisible = false
              stopBusinessHudTimer()
              SendNUIMessage({ action = 'businessHud', show = false })
              TriggerServerEvent('mk-events:businessLeave')
            end
          end
        end
        tickExit()
      end
      if distance < 500.0 and businessInside then
        DrawMarker(
          28,
          BUSINESS_POS.x, BUSINESS_POS.y, BUSINESS_POS.z,
          0.0, 0.0, 0.0,
          0.0, 0.0, 0.0,
          BUSINESS_RADIUS, BUSINESS_RADIUS, BUSINESS_RADIUS,
          BUSINESS_MARKER_COLOR.r, BUSINESS_MARKER_COLOR.g, BUSINESS_MARKER_COLOR.b, BUSINESS_MARKER_COLOR.a,
          false, true, 2, false, nil, nil, false
        )
      end
    end
    Wait(sleep)
  end
end)

CreateThread(function()
  while true do
    local sleep = 1000
    if harborActive or harborSphereActive then
      local playerCoords = GetEntityCoords(PlayerPedId())
      local distance = #(playerCoords - HARBOR_POS)
      sleep = distance < 500.0 and 0 or 200
      if distance < 500.0 then
        local currentTime = GetGameTimer()
        if currentTime - lastFamilyCheck > 5000 then
          ESX.TriggerServerCallback('mk-events:isInFamily', function(isInFamily)
            isPlayerInFamily = isInFamily
          end)
          lastFamilyCheck = currentTime
        end
        if not isPlayerInFamily then
          Wait(sleep)
          goto continue_harbor
        end
        DrawMarker(
          28,
          HARBOR_POS.x, HARBOR_POS.y, HARBOR_POS.z,
          0.0, 0.0, 0.0,
          0.0, 0.0, 0.0,
          HARBOR_RADIUS_X, HARBOR_RADIUS_Y, HARBOR_HEIGHT,
          HARBOR_MARKER_COLOR.r, HARBOR_MARKER_COLOR.g, HARBOR_MARKER_COLOR.b, HARBOR_MARKER_COLOR.a,
          false, true, 2, false, nil, nil, false
        )
      end
      local isInside = distance <= HARBOR_RADIUS_X
      if isInside and not harborInside then
        harborInside = true
        if harborExitCountdown then
          ClearTimeout(harborExitCountdown)
          harborExitCountdown = nil
        end
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then
          harborEnterOpen = true
          SetNuiFocus(true, true)
          SendNUIMessage({ action = 'harborEnter', show = true })
        else
          ESX.ShowNotification('You entered Harbor.', 'info', 4000)
          TriggerServerEvent('mk-events:harborEnter')
          harborHudVisible = true
          local families = {}
          for _, entry in pairs(harborFamilyData) do
            families[#families + 1] = { name = entry.name, count = entry.count }
          end
          SendNUIMessage({ action = 'harborHud', show = true, families = families })
        end
      elseif not isInside and harborInside and not harborEnterOpen then
        harborInside = false
        local countdown = 5
        local function tickExit()
          if harborInside then
            harborExitCountdown = nil
            return
          end
          ESX.ShowNotification(('You will exit in %d seconds.'):format(countdown), 'warning', 2000)
          countdown = countdown - 1
          if countdown >= 0 then
            harborExitCountdown = SetTimeout(1000, tickExit)
          else
            harborExitCountdown = nil
            if not harborInside then
              TriggerServerEvent('mk-events:harborLeave')
              harborHudVisible = false
              SendNUIMessage({ action = 'harborHud', show = false })
            end
          end
        end
        tickExit()
      end
    end
    ::continue_harbor::
    Wait(sleep)
  end
end)

CreateThread(function()
  while true do
    Wait(0)
    if harborActive and harborPickup and harborInside and isPlayerInFamily and GetPlayerRoutingBucket(PlayerId()) == 9300 then
      local ped = PlayerPedId()
      local coords = GetEntityCoords(ped)
      local point = harborPickup.coords
      local distance = #(coords - point)
      if distance < 150.0 then
        DrawMarker(
          HARBOR_PICKUP_MARKER,
          point.x, point.y, point.z,
          0.0, 0.0, 0.0,
          0.0, 0.0, harborPickup.heading or 0.0,
          2.6, 2.6, 2.2,
          HARBOR_MARKER_COLOR.r, HARBOR_MARKER_COLOR.g, HARBOR_MARKER_COLOR.b, 220,
          false, true, 2, false, nil, nil, false
        )
      end
      if distance <= 2.0 then
        harborPickup = nil
        TriggerServerEvent('mk-events:harborPickupClaim')
        RequestNamedPtfxAsset('scr_rcbarry2')
        while not HasNamedPtfxAssetLoaded('scr_rcbarry2') do
          Wait(0)
        end
        UseParticleFxAssetNextCall('scr_rcbarry2')
        StartParticleFxNonLoopedAtCoord('scr_exp_clown', point.x, point.y, point.z, 0.0, 0.0, 0.0, 1.0, false, false, false)
      end
    end
  end
end)

CreateThread(function()
  while true do
    Wait(0)
    if businessActive and businessInside and next(businessPickups) ~= nil then
      local ped = PlayerPedId()
      local coords = GetEntityCoords(ped)
      for index, pickup in pairs(businessPickups) do
        local point = pickup.coords
        local distance = #(coords - point)
        if distance < 150.0 then
          DrawMarker(
            HARBOR_PICKUP_MARKER,
            point.x, point.y, point.z,
            0.0, 0.0, 0.0,
            0.0, 0.0, pickup.heading or 0.0,
            2.6, 2.6, 2.2,
            BUSINESS_MARKER_COLOR.r, BUSINESS_MARKER_COLOR.g, BUSINESS_MARKER_COLOR.b, 220,
            false, true, 2, false, nil, nil, false
          )
        end
        if distance <= 2.0 then
          businessPickups[index] = nil
          TriggerServerEvent('mk-events:businessPickupClaim', index)
          RequestNamedPtfxAsset('scr_rcbarry2')
          while not HasNamedPtfxAssetLoaded('scr_rcbarry2') do
            Wait(0)
          end
          UseParticleFxAssetNextCall('scr_rcbarry2')
          StartParticleFxNonLoopedAtCoord('scr_exp_clown', point.x, point.y, point.z, 0.0, 0.0, 0.0, 1.0, false, false, false)
        end
      end
    end
  end
end)

CreateThread(function()
  while true do
    if revolverUiOpen then
      DisableControlAction(0, 200, true)
      DisableControlAction(0, 199, true)
    end
    if revolverJoined and not revolverUiOpen then
      DisableControlAction(0, 200, true)
      DisableControlAction(0, 199, true)
      if IsDisabledControlJustReleased(0, 200) then
        revolverUiOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({ action = 'revolverLeave', show = true })
      end
    end
    if cayoUiOpen then
      DisableControlAction(0, 200, true)
      DisableControlAction(0, 199, true)
    end
    if harborEnterOpen then
      DisableControlAction(0, 200, true)
      DisableControlAction(0, 199, true)
    end
    if inCayoBucket and not cayoUiOpen then
      DisableControlAction(0, 200, true)
      DisableControlAction(0, 199, true)
      if IsDisabledControlJustReleased(0, 200) then
        cayoUiOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({ action = 'cayoLeave', show = true })
      end
    end
    Wait(0)
  end
end)

CreateThread(function()
  while true do
    Wait(500)
    if inCayoBucket then
      local ped = PlayerPedId()
      local playerCoords = GetEntityCoords(ped)
      local distance = #(playerCoords - CAYO_SAFE_ZONE)
      if distance <= 50.0 then
        SetEntityInvincible(ped, true)
        SetPlayerInvincible(PlayerId(), true)
      else
        SetEntityInvincible(ped, false)
        SetPlayerInvincible(PlayerId(), false)
      end
    end
  end
end)

CreateThread(function()
  while true do
    Wait(0)
    if inCayoBucket then
      local playerCoords = GetEntityCoords(PlayerPedId())
      local nearOutpost = false
      for i = 1, #CAYO_OUTPOSTS do
        local outpost = CAYO_OUTPOSTS[i]
        local distance = #(playerCoords - outpost)
        if distance <= 200.0 then
          DrawMarker(28, outpost.x, outpost.y, outpost.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 30.0, 30.0, 30.0, 0, 100, 255, 100, false, true, 2, false, nil, nil, false)
        end
        if distance <= 30.0 then
          nearOutpost = true
        end
      end
      if nearOutpost and not cayoOutpostShown then
        cayoOutpostShown = true
        SendNUIMessage({ action = 'cayoTimer', seconds = cayoCaptureRemaining, show = true })
        TriggerServerEvent('mk-events:cayoOutpostEnter')
      elseif not nearOutpost and cayoOutpostShown then
        cayoOutpostShown = false
        SendNUIMessage({ action = 'cayoTimer', show = false })
        TriggerServerEvent('mk-events:cayoOutpostLeave')
      end
    elseif cayoOutpostShown then
      cayoOutpostShown = false
      SendNUIMessage({ action = 'cayoTimer', show = false })
      TriggerServerEvent('mk-events:cayoOutpostLeave')
    end
  end
end)

CreateThread(function()
  while true do
    Wait(1000)
    if inCayoBucket and cayoCaptureRemaining > 0 then
      cayoCaptureRemaining = cayoCaptureRemaining - 1
      if cayoOutpostShown then
        SendNUIMessage({ action = 'cayoTimer', seconds = cayoCaptureRemaining, show = true })
      end
    end
  end
end)

local function setRevolverCam(enable)
  if enable then
    if revolverCam then
      DestroyCam(revolverCam, false)
    end
    revolverCam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', 472.1007, -2911.7249, 34.0693, 0.0, 0.0, 213.4792, 60.0, false, 0)
    SetCamActive(revolverCam, true)
    RenderScriptCams(true, true, 500, true, true)
  else
    if revolverCam then
      RenderScriptCams(false, true, 500, true, true)
      DestroyCam(revolverCam, false)
      revolverCam = nil
    end
  end
end

RegisterNetEvent('mk-events:revolverState', function(data)
  revolverActive = data and data.active or false
  revolverPhase = data and data.phase or 'idle'
  revolverCountdown = data and data.countdown or 0
  if revolverHudTimer then
    ClearTimeout(revolverHudTimer)
    revolverHudTimer = nil
  end
  if revolverPhase == 'countdown' and revolverCountdown > 0 then
    local ticks = revolverCountdown
    local function tickHud()
      SendNUIMessage({
        action = 'revolverHud',
        active = revolverActive,
        phase = 'countdown',
        joined = data and data.joined or 0,
        needed = data and data.needed or 2,
        countdown = ticks,
        show = revolverJoined and (revolverCam ~= nil)
      })
      ticks = ticks - 1
      if ticks >= 0 then
        revolverHudTimer = SetTimeout(1000, tickHud)
      end
    end
    tickHud()
  end
  SendNUIMessage({
    action = 'revolverHud',
    active = revolverActive,
    phase = revolverPhase,
    joined = data and data.joined or 0,
    needed = data and data.needed or 2,
    countdown = revolverCountdown,
    show = revolverJoined and (revolverCam ~= nil) and revolverPhase ~= 'active'
  })
  if revolverPhase == 'active' then
    setRevolverCam(false)
    if not revolverWeaponThread then
      revolverWeaponThread = true
      CreateThread(function()
        local playerPed = PlayerPedId()
        local weaponHash = GetHashKey('weapon_revolver')
        RemoveAllPedWeapons(playerPed, true)
        Wait(100)
        GiveWeaponToPed(playerPed, weaponHash, 900, false, true)
        SetPedAmmo(playerPed, weaponHash, 900)
        SetCurrentPedWeapon(playerPed, weaponHash, true)
        Wait(500)
        SetCurrentPedWeapon(playerPed, weaponHash, true)
        while revolverPhase == 'active' do
          Wait(0)
          EnableControlAction(0, 25, true)
          EnableControlAction(0, 24, true)
          EnableControlAction(0, 257, true)
          EnableControlAction(0, 263, true)
          EnableControlAction(0, 264, true)
          if not HasPedGotWeapon(playerPed, weaponHash, false) then
            GiveWeaponToPed(playerPed, weaponHash, 900, false, true)
            SetCurrentPedWeapon(playerPed, weaponHash, true)
          end
          local currentAmmo = GetAmmoInPedWeapon(playerPed, weaponHash)
          if currentAmmo < 900 then
            SetPedAmmo(playerPed, weaponHash, 900)
          end
        end
        revolverWeaponThread = nil
      end)
    end
  elseif revolverPhase == 'idle' then
    allowedWeapons = nil
  end
end)

RegisterNetEvent('mk-events:revolverJoinClient', function()
  revolverJoined = true
  revolverInBucket = true
  revolverOrigin = {
    coords = GetEntityCoords(PlayerPedId()),
    heading = GetEntityHeading(PlayerPedId())
  }
  local ped = PlayerPedId()
  SetEntityCoords(ped, 519.0065, -2975.2144, 6.0445, false, false, false, false)
  SetEntityHeading(ped, 198.4385)
  setRevolverCam(true)
  SendNUIMessage({ action = 'revolverHud', show = true })
end)

RegisterNetEvent('mk-events:revolverRespawn', function()
  local ped = PlayerPedId()
  SetEntityCoords(ped, 1151.1202, -1529.1870, 35.9930, false, false, false, false)
  SetEntityHeading(ped, 330.4819)
  revolverInBucket = false
  SendNUIMessage({ action = 'revolverHud', show = false })
end)

RegisterNetEvent('mk-events:revolverReturn', function()
  revolverJoined = false
  revolverPhase = 'idle'
  allowedWeapons = nil
  setRevolverCam(false)
  revolverInBucket = false
  if revolverOrigin then
    local ped = PlayerPedId()
    SetEntityCoords(ped, revolverOrigin.coords.x, revolverOrigin.coords.y, revolverOrigin.coords.z, false, false, false, false)
    SetEntityHeading(ped, revolverOrigin.heading)
  end
  revolverOrigin = nil
  SendNUIMessage({ action = 'revolverHud', show = false })
end)

AddEventHandler('esx:onPlayerDeath', function()
  if revolverJoined then
    TriggerServerEvent('mk-events:revolverPlayerDied')
    revolverJoined = false
  end
  if inCayoBucket then
    TriggerServerEvent('mk-events:cayoPlayerDied')
  end
  if harborInside then
    TriggerServerEvent('mk-events:harborLeave')
    TriggerEvent('esx_ambulancejob:revive')
    Wait(1000)
    SetEntityCoords(PlayerPedId(), 1151.1202, -1529.1870, 35.9930, false, false, false, true)
    SetEntityHeading(PlayerPedId(), 330.4819)
    harborInside = false
    harborHudVisible = false
    SendNUIMessage({ action = 'harborHud', show = false })
  end
  if businessInside then
    TriggerServerEvent('mk-events:businessLeave')
    businessInside = false
    businessHudVisible = false
    businessEnterPending = false
    stopBusinessHudTimer()
    SendNUIMessage({ action = 'businessHud', show = false })
  end
end)

RegisterNUICallback('revolverLeave', function(data, cb)
  if data and data.accept then
    TriggerServerEvent('mk-events:revolverLeave')
  end
  revolverUiOpen = false
  SetNuiFocus(false, false)
  SendNUIMessage({ action = 'revolverLeave', show = false })
  cb({})
end)

RegisterNUICallback('cayoLeave', function(data, cb)
  if data and data.accept then
    TriggerServerEvent('mk-events:cayoLeave')
  end
  cayoUiOpen = false
  SetNuiFocus(false, false)
  SendNUIMessage({ action = 'cayoLeave', show = false })
  cb({})
end)

RegisterNUICallback('harborEnter', function(data, cb)
  if data and data.accept then
    local ped = PlayerPedId()
    if not isPlayerInFamily then
      local nowMs = GetGameTimer()
      if nowMs - harborDeniedAt > 2000 then
        ESX.ShowNotification('You must be in a family to enter Harbor.', 'error', 4000)
        harborDeniedAt = nowMs
      end
      harborEnterOpen = false
      SetNuiFocus(false, false)
      SendNUIMessage({ action = 'harborEnter', show = false })
      cb({})
      return
    end
    if IsPedInAnyVehicle(ped, false) then
      local veh = GetVehiclePedIsIn(ped, false)
      local netId = NetworkGetNetworkIdFromEntity(veh)
      TriggerServerEvent('mk-events:harborLeaveVehicle', netId)
      TaskLeaveVehicle(ped, veh, 16)
    end
    ESX.ShowNotification('You entered Harbor.', 'info', 4000)
    TriggerServerEvent('mk-events:harborEnter')
    harborHudVisible = true
    local families = {}
    for _, entry in pairs(harborFamilyData) do
      families[#families + 1] = { name = entry.name, count = entry.count }
    end
    SendNUIMessage({ action = 'harborHud', show = true, families = families })
  else
    harborInside = false
    if harborExitCountdown then
      ClearTimeout(harborExitCountdown)
      harborExitCountdown = nil
    end
  end
  harborEnterOpen = false
  SetNuiFocus(false, false)
  SendNUIMessage({ action = 'harborEnter', show = false })
  cb({})
end)

RegisterNetEvent('mk-events:revolverGiveWeapon', function()
  local ped = PlayerPedId()
  local weaponHash = `WEAPON_REVOLVER`
  local maxAmmo = 250
  local success, ammo = GetMaxAmmo(ped, weaponHash)
  if success then
    maxAmmo = ammo
  end
  allowedWeapons = { weaponHash }
  GiveWeaponToPed(ped, weaponHash, maxAmmo, false, true)
  SetPedAmmo(ped, weaponHash, maxAmmo)
end)

CreateThread(function()
  while true do
    if allowedWeapons and revolverPhase == 'active' then
      local ped = PlayerPedId()
      local currentWeapon = GetSelectedPedWeapon(ped)
      local isAllowed = false
      for i = 1, #allowedWeapons do
        if currentWeapon == allowedWeapons[i] or currentWeapon == `WEAPON_UNARMED` then
          isAllowed = true
          break
        end
      end
      if not isAllowed then
        SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true)
      end
    end
    Wait(500)
  end
end)

RegisterNetEvent('mk-events:racerTarget', function(target)
  racerTarget = target
  racerTargetActive = true
  if racerTargetBlip and DoesBlipExist(racerTargetBlip) then
    RemoveBlip(racerTargetBlip)
  end
  racerTargetBlip = AddBlipForCoord(target.coords.x, target.coords.y, target.coords.z)
  SetBlipSprite(racerTargetBlip, 1)
  SetBlipColour(racerTargetBlip, 1)
  SetBlipRoute(racerTargetBlip, true)
end)

RegisterNetEvent('mk-events:racerStop', function()
  racerTargetActive = false
  racerTarget = nil
  if racerTargetBlip and DoesBlipExist(racerTargetBlip) then
    RemoveBlip(racerTargetBlip)
  end
  racerTargetBlip = nil
  if racerFxHandle then
    StopParticleFxLooped(racerFxHandle, false)
    racerFxHandle = nil
  end
  racerBurning = false
  racerActive = false
  racerStart = nil
end)

RegisterNetEvent('mk-events:racerState', function(data)
  racerActive = data and data.active or false
  racerStart = data and data.start or nil
  if lastPayload then
    lastPayload.racer = {
      title = 'The Mad Racer',
      seconds = data and data.seconds or 0,
      active = racerActive
    }
    if isOpen then
      SendNUIMessage({ action = 'state', event = lastPayload })
    end
  end
end)

RegisterNetEvent('mk-events:state', function(data)
  local payload = {
    title = 'Airdrop',
    seconds = data and data.seconds or 0,
    active = data and data.active or false,
    phase = data and data.phase or 'countdown',
    harbor = {
      title = 'Harbor attack',
      seconds = data and data.harbor and data.harbor.seconds or 0,
      active = data and data.harbor and data.harbor.active or false
    },
    cayo = {
      title = 'Seizure of outposts on Cayo Perico',
      seconds = data and data.cayo and data.cayo.seconds or 0,
      active = data and data.cayo and data.cayo.active or false
    },
    money = {
      title = 'Capture of the money printing machine',
      seconds = data and data.money and data.money.seconds or 0,
      active = data and data.money and data.money.active or false
    },
    business = {
      title = 'War for business',
      seconds = data and data.business and data.business.seconds or 0,
      active = data and data.business and data.business.active or false
    },
    racer = {
      title = 'The Mad Racer',
      seconds = data and data.racer and data.racer.seconds or 0,
      active = data and data.racer and data.racer.active or false
    },
    revolver = {
      title = 'Revolver King',
      seconds = data and data.revolver and data.revolver.seconds or 0,
      active = data and data.revolver and data.revolver.active or false
    }
  }
  if hasState and payload.active and not lastActive then
    ESX.ShowNotification('Airdrop event started!', 'info', 5000)
  end
  hasState = true
  lastActive = payload.active
  lastPayload = payload
  cayoActive = payload.cayo.active
  harborActive = payload.harbor.active
  local wasBusinessActive = businessActive
  businessActive = payload.business and payload.business.active or false
  businessRemaining = payload.business and payload.business.seconds or 0
  businessInfo = payload.business or {}
  if not businessInfo.businessId or businessInfo.businessId == '' then
    businessInfo.businessId = lastBusinessMeta.businessId
  end
  if not businessInfo.businessName or businessInfo.businessName == '' then
    businessInfo.businessName = lastBusinessMeta.businessName
  end
  if not businessInfo.businessImage or businessInfo.businessImage == '' then
    businessInfo.businessImage = lastBusinessMeta.businessImage
  end
  if not businessInfo.locationTitle or businessInfo.locationTitle == '' then
    businessInfo.locationTitle = lastBusinessMeta.locationTitle
  end
  if not businessInfo.locationImage or businessInfo.locationImage == '' then
    businessInfo.locationImage = lastBusinessMeta.locationImage
  end
  if businessInfo.businessId then
    lastBusinessMeta.businessId = businessInfo.businessId
  end
  if businessInfo.businessName then
    lastBusinessMeta.businessName = businessInfo.businessName
  end
  if businessInfo.businessImage then
    lastBusinessMeta.businessImage = businessInfo.businessImage
  end
  if businessInfo.locationTitle then
    lastBusinessMeta.locationTitle = businessInfo.locationTitle
  end
  if businessInfo.locationImage then
    lastBusinessMeta.locationImage = businessInfo.locationImage
  end
  payload.business = businessInfo
  if businessActive ~= wasBusinessActive then
    if businessActive then
      ESX.ShowNotification('Business war started!', 'info', 5000)
      businessEnteredOnce = false
      businessEnterPending = false
    else
      ESX.ShowNotification('Business war ended!', 'info', 5000)
      businessInside = false
      businessHudVisible = false
      businessEnteredOnce = false
      businessEnterPending = false
      stopBusinessHudTimer()
      if businessExitCountdown then
        ClearTimeout(businessExitCountdown)
        businessExitCountdown = nil
      end
      SendNUIMessage({ action = 'businessHud', show = false })
    end
  end
  if businessHudVisible then
    SendNUIMessage({ action = 'businessHudTimer', seconds = businessRemaining })
    local families = {}
    for _, entry in pairs(businessFamilyData) do
      families[#families + 1] = { name = entry.name, points = entry.points }
    end
    SendNUIMessage({
      action = 'businessHud',
      show = true,
      families = families,
      title = businessInfo.businessName,
      locationTitle = businessInfo.locationTitle,
      businessId = businessInfo.businessId,
      businessImage = businessInfo.businessImage,
      locationImage = businessInfo.locationImage
    })
    if not businessHudTimer then
      startBusinessHudTimer()
    end
  end
  updateBusinessBlip(businessActive)
  if pendingOpen then
    pendingOpen = false
    setUi(true, payload)
  elseif isOpen then
    SendNUIMessage({ action = 'state', event = payload })
  end
  if data and data.cayo and data.cayo.active and data.cayo.captureSeconds then
    cayoCaptureRemaining = data.cayo.captureSeconds
  end
end)

RegisterNUICallback('close', function(_, cb)
  setUi(false)
  cb({})
end)

RegisterNUICallback('setWaypoint', function(data, cb)
  if data and data.event == 'The Mad Racer' then
    if racerStart then
      SetNewWaypoint(racerStart.coords.x, racerStart.coords.y)
    end
  end
  if data and data.event == 'Airdrop' then
    -- Airdrop waypoint handled by marker interaction; no map waypoint here.
  end
  if data and data.event == 'Harbor attack' then
    SetNewWaypoint(HARBOR_POS.x, HARBOR_POS.y)
  end
  if data and data.event == 'Seizure of outposts on Cayo Perico' then
    if not cayoActive then
      cb({})
      return
    end
    local ped = PlayerPedId()
    cayoOrigin = {
      coords = GetEntityCoords(ped),
      heading = GetEntityHeading(ped)
    }
    TriggerServerEvent('mk-events:cayoJoin', {
      x = cayoOrigin.coords.x,
      y = cayoOrigin.coords.y,
      z = cayoOrigin.coords.z,
      h = cayoOrigin.heading
    })
  end
  if data and data.event == 'Capture of the money printing machine' then
    TriggerServerEvent('mk-events:planRoute')
  end
  if data and data.event == 'Revolver King' then
    TriggerServerEvent('mk-events:revolverJoin')
  end
  if data and data.event == 'War for business' then
    SetNewWaypoint(BUSINESS_POS.x, BUSINESS_POS.y)
  end
  cb({})
end)

AddEventHandler('onResourceStop', function(resource)
  if resource ~= GetCurrentResourceName() then
    return
  end
  if isOpen then
    SetNuiFocus(false, false)
  end
  removeAirdropProp()
  updateBusinessBlip(true)
end)

AddEventHandler('onResourceStart', function(resource)
  if resource ~= GetCurrentResourceName() then
    return
  end
  removeAirdropProp()
end)

RegisterNetEvent('mk-events:setWaypoint', function(x, y, z)
  SetNewWaypoint(x, y)
end)

RegisterNetEvent('mk-events:spawnPrintingMachine', function(x, y, z, heading)
  if printingMachineProp and DoesEntityExist(printingMachineProp) then
    DeleteEntity(printingMachineProp)
    printingMachineProp = nil
  end
  local model = GetHashKey('bkr_prop_printmachine_4rollerpress')
  RequestModel(model)
  while not HasModelLoaded(model) do
    Wait(0)
  end
  printingMachineProp = CreateObject(model, x or 253.3362, y or 227.3782, z or 105.2848, false, false, false)
  SetEntityHeading(printingMachineProp, heading or 218.0104)
  FreezeEntityPosition(printingMachineProp, true)
  SetEntityCollision(printingMachineProp, true, true)
  hasPickedUp = false
  moneyAvailable = true
end)

RegisterNetEvent('mk-events:cayoJoined', function()
  local ped = PlayerPedId()
  DoScreenFadeOut(500)
  Wait(500)
  SetEntityCoordsNoOffset(ped, CAYO_SPAWN.x, CAYO_SPAWN.y, CAYO_SPAWN.z, false, false, false)
  SetEntityHeading(ped, CAYO_HEADING)
  inCayoBucket = true
  for i = 1, #CAYO_OUTPOSTS do
    local outpost = CAYO_OUTPOSTS[i]
    local blip = AddBlipForCoord(outpost.x, outpost.y, outpost.z)
    SetBlipSprite(blip, 543)
    SetBlipColour(blip, 1)
    SetBlipScale(blip, 1.0)
    SetBlipAsShortRange(blip, false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString('Outpost')
    EndTextCommandSetBlipName(blip)
    cayoOutpostBlips[#cayoOutpostBlips + 1] = blip
  end
  DoScreenFadeIn(500)
  ESX.ShowNotification('You have joined event you are safe for 50 meters')
end)

RegisterNetEvent('mk-events:cayoReturn', function(origin)
  local ped = PlayerPedId()
  DoScreenFadeOut(500)
  Wait(500)
  if origin and origin.x then
    SetEntityCoordsNoOffset(ped, origin.x, origin.y, origin.z, false, false, false)
    if origin.h then
      SetEntityHeading(ped, origin.h)
    end
  elseif cayoOrigin then
    SetEntityCoordsNoOffset(ped, cayoOrigin.coords.x, cayoOrigin.coords.y, cayoOrigin.coords.z, false, false, false)
    SetEntityHeading(ped, cayoOrigin.heading)
  end
  inCayoBucket = false
  cayoOrigin = nil
  cayoUiOpen = false
  SendNUIMessage({ action = 'cayoLeave', show = false })
  for i = 1, #cayoOutpostBlips do
    if DoesBlipExist(cayoOutpostBlips[i]) then
      RemoveBlip(cayoOutpostBlips[i])
    end
  end
  cayoOutpostBlips = {}
  DoScreenFadeIn(500)
end)

RegisterNetEvent('mk-events:cayoRespawn', function(origin)
  TriggerEvent('esx_ambulancejob:revive')
  Wait(1000)
  if origin and origin.x then
    SetEntityCoordsNoOffset(PlayerPedId(), origin.x, origin.y, origin.z, false, false, false)
    if origin.h then
      SetEntityHeading(PlayerPedId(), origin.h)
    end
  elseif cayoOrigin then
    SetEntityCoordsNoOffset(PlayerPedId(), cayoOrigin.coords.x, cayoOrigin.coords.y, cayoOrigin.coords.z, false, false, false)
    SetEntityHeading(PlayerPedId(), cayoOrigin.heading)
  end
  inCayoBucket = false
  cayoOrigin = nil
  cayoUiOpen = false
  SendNUIMessage({ action = 'cayoLeave', show = false })
  for i = 1, #cayoOutpostBlips do
    if DoesBlipExist(cayoOutpostBlips[i]) then
      RemoveBlip(cayoOutpostBlips[i])
    end
  end
  cayoOutpostBlips = {}
end)

RegisterNetEvent('mk-events:cayoEnded', function()
  if inCayoBucket then
    TriggerServerEvent('mk-events:cayoLeave')
  end
  cayoUiOpen = false
  SendNUIMessage({ action = 'cayoLeave', show = false })
end)

RegisterNetEvent('mk-events:harborForceReturn', function()
  harborInside = false
  harborHudVisible = false
  SendNUIMessage({ action = 'harborHud', show = false })
end)

RegisterNetEvent('mk-events:updateCayoTimer', function(remaining)
  cayoTimerRemaining = remaining or 0
  if inCayoBucket and not cayoOutpostShown then
    SendNUIMessage({ action = 'cayoTimer', seconds = cayoTimerRemaining, show = false })
  end
end)

RegisterNetEvent('mk-events:cayoCaptureTimer', function(remaining)
  cayoCaptureRemaining = remaining or 0
end)

RegisterNetEvent('mk-events:harborCounts', function(data, seconds)
  harborFamilyData = data or {}
  if harborHudVisible then
    if seconds ~= nil and not businessHudVisible then
      SendNUIMessage({ action = 'harborHudTimer', seconds = seconds })
    end
    local families = {}
    for _, entry in pairs(harborFamilyData) do
      families[#families + 1] = { name = entry.name, count = entry.count }
    end
    SendNUIMessage({ action = 'harborHud', show = true, families = families })
  end
end)

RegisterNetEvent('mk-events:businessPoints', function(data)
  businessFamilyData = data or {}
  if businessHudVisible then
    local families = {}
    for _, entry in pairs(businessFamilyData) do
      families[#families + 1] = { name = entry.name, points = entry.points }
    end
    SendNUIMessage({
      action = 'businessHud',
      show = true,
      families = families,
      title = businessInfo.businessName,
      locationTitle = businessInfo.locationTitle
    })
  end
end)

RegisterNetEvent('mk-events:businessEnded', function()
  businessInside = false
  businessHudVisible = false
  businessEnteredOnce = false
  businessEnterPending = false
  stopBusinessHudTimer()
  businessPickups = {}
  businessInfo = {}
  if businessExitCountdown then
    ClearTimeout(businessExitCountdown)
    businessExitCountdown = nil
  end
  SendNUIMessage({ action = 'businessHud', show = false })
  updateBusinessBlip(false)
end)

RegisterNetEvent('mk-events:setBusinessZone', function(data)
  if not data then
    return
  end
  local x = tonumber(data.x)
  local y = tonumber(data.y)
  local z = tonumber(data.z)
  local radius = tonumber(data.radius)
  if x and y and z then
    BUSINESS_POS = vector3(x, y, z)
  end
  if radius and radius > 0 then
    BUSINESS_RADIUS = radius
  end
  BUSINESS_HEADING = tonumber(data.h) or BUSINESS_HEADING
  if data.title then
    businessInfo.locationTitle = data.title
    lastBusinessMeta.locationTitle = data.title
  end
  if data.image then
    businessInfo.locationImage = data.image
    lastBusinessMeta.locationImage = data.image
  end
  if businessActive then
    updateBusinessBlip(true)
  end
end)

RegisterNetEvent('mk-events:businessEnterResult', function(success, reason)
  businessEnterPending = false
  if not success then
    if reason == 'no_family' then
      local currentTime = GetGameTimer()
      if currentTime - businessDeniedAt > 5000 then
        ESX.ShowNotification('You are not in a family!', 'warning', 4000)
        businessDeniedAt = currentTime
      end
    end
    return
  end
  businessInside = true
  businessEnteredOnce = true
  businessHudVisible = true
  ESX.ShowNotification('You entered Business War.', 'info', 4000)
  updateBusinessBlip(false)
  if lastPayload and lastPayload.business and lastPayload.business.seconds then
    businessRemaining = lastPayload.business.seconds
  end
  TriggerServerEvent('mk-events:requestState')
  local families = {}
  for _, entry in pairs(businessFamilyData) do
    families[#families + 1] = { name = entry.name, points = entry.points }
  end
  SendNUIMessage({ action = 'businessHud', show = true, families = families })
  SendNUIMessage({ action = 'businessHudTimer', seconds = businessRemaining })
  startBusinessHudTimer()
end)

RegisterNetEvent('mk-events:harborPickupSpawn', function(point)
  harborPickup = point
end)

RegisterNetEvent('mk-events:harborPickupClear', function()
  harborPickup = nil
end)

RegisterNetEvent('mk-events:businessPickupSpawn', function(point, index)
  if index then
    businessPickups[index] = point
  end
end)

RegisterNetEvent('mk-events:businessPickupClear', function(index)
  if index then
    businessPickups[index] = nil
  else
    businessPickups = {}
  end
end)

RegisterNetEvent('mk-events:placePrintingMachineProp', function(x, y, z, heading)
  local model = GetHashKey('bkr_prop_printmachine_4rollerpress')
  RequestModel(model)
  while not HasModelLoaded(model) do
    Wait(0)
  end
  if placedPrintingMachine and DoesEntityExist(placedPrintingMachine) then
    DeleteEntity(placedPrintingMachine)
  end
  placedPrintingMachine = CreateObject(model, x, y, z - 1.0, false, false, false)
  SetEntityHeading(placedPrintingMachine, heading)
  FreezeEntityPosition(placedPrintingMachine, true)
  SetEntityCollision(placedPrintingMachine, true, true)
end)

RegisterNetEvent('mk-events:removePrintingMachineProp', function()
  if placedPrintingMachine and DoesEntityExist(placedPrintingMachine) then
    DeleteEntity(placedPrintingMachine)
    placedPrintingMachine = nil
  end
  if printingMachineProp and DoesEntityExist(printingMachineProp) then
    DeleteEntity(printingMachineProp)
    printingMachineProp = nil
  end
  hasPickedUp = true
  moneyAvailable = false
  if lib and lib.hideTextUI then
    lib.hideTextUI()
  end
end)

RegisterNetEvent('mk-events:showPlaceMarker', function()
  showPlaceMarker = true
end)

RegisterNetEvent('mk-events:hidePlaceMarker', function()
  showPlaceMarker = false
end)

RegisterNetEvent('mk-events:showStealUI', function(x, y, z)
end)

CreateThread(function()
  local pickupShown = false
  local placeShown = false
  local stealShown = false
  while true do
    Wait(0)
    if printingMachineProp and moneyAvailable and not hasPickedUp then
      local playerCoords = GetEntityCoords(PlayerPedId())
      local propCoords = GetEntityCoords(printingMachineProp)
      local distance = #(playerCoords - propCoords)
      if distance <= 3.0 then
        local currentTime = GetGameTimer()
        if currentTime - lastFamilyCheck > 5000 then
          ESX.TriggerServerCallback('mk-events:isInFamily', function(isInFamily)
            isPlayerInFamily = isInFamily
          end)
          lastFamilyCheck = currentTime
        end
        if isPlayerInFamily then
          local onScreen, screenX, screenY = World3dToScreen2d(propCoords.x, propCoords.y, propCoords.z + 0.5)
          if onScreen then
            local scale = math.max(0.5, math.min(1.0, (6.0 - distance) / 6.0))
            SendNUIMessage({
              action = 'updateWorldUI',
              x = screenX * 1920,
              y = screenY * 1080,
              scale = scale,
              visible = true
            })
            pickupShown = true
          end
          if IsControlJustReleased(0, 38) and (GetGameTimer() - lastPickupTime) > 1500 then
            lastPickupTime = GetGameTimer()
            hasPickedUp = true
            SendNUIMessage({ action = 'updateWorldUI', visible = false })
            pickupShown = false
            TriggerServerEvent('mk-events:pickupPrintingMachine')
          end
        end
      elseif pickupShown then
        SendNUIMessage({ action = 'updateWorldUI', visible = false })
        pickupShown = false
      end
    elseif pickupShown then
      SendNUIMessage({ action = 'updateWorldUI', visible = false })
      pickupShown = false
    end

    if showPlaceMarker then
      local markerCoords = vector3(-547.7795, -2894.5977, 2.9928)
      local distance = #(GetEntityCoords(PlayerPedId()) - markerCoords)
      DrawMarker(
        29,
        markerCoords.x, markerCoords.y, markerCoords.z,
        0.0, 0.0, 0.0,
        0.0, 0.0, 0.0,
        2.0, 2.0, 2.0,
        97, 112, 231, 200,
        false, true, 2, false, nil, nil, false
      )
      if distance <= 3.0 then
        local onScreen, screenX, screenY = World3dToScreen2d(markerCoords.x, markerCoords.y, markerCoords.z + 1.0)
        if onScreen then
          local scale = math.max(0.5, math.min(1.0, (6.0 - distance) / 6.0))
          SendNUIMessage({
            action = 'updatePlaceUI',
            x = screenX * 1920,
            y = screenY * 1080,
            scale = scale,
            visible = true
          })
          placeShown = true
        end
        if IsControlJustReleased(0, 38) then
          TriggerServerEvent('mk-events:placePrintingMachine')
          showPlaceMarker = false
          SendNUIMessage({ action = 'updatePlaceUI', visible = false })
          placeShown = false
        end
      elseif placeShown then
        SendNUIMessage({ action = 'updatePlaceUI', visible = false })
        placeShown = false
      end
    elseif placeShown then
      SendNUIMessage({ action = 'updatePlaceUI', visible = false })
      placeShown = false
    end

    if placedPrintingMachine and DoesEntityExist(placedPrintingMachine) then
      local playerCoords = GetEntityCoords(PlayerPedId())
      local propCoords = GetEntityCoords(placedPrintingMachine)
      local distance = #(playerCoords - propCoords)
      if distance <= 3.0 then
        local currentTime = GetGameTimer()
        if currentTime - lastFamilyCheck > 5000 then
          ESX.TriggerServerCallback('mk-events:isInFamily', function(isInFamily)
            isPlayerInFamily = isInFamily
          end)
          lastFamilyCheck = currentTime
        end
        if isPlayerInFamily then
          local onScreen, screenX, screenY = World3dToScreen2d(propCoords.x, propCoords.y, propCoords.z + 0.5)
          if onScreen then
            local scale = math.max(0.5, math.min(1.0, (6.0 - distance) / 6.0))
            SendNUIMessage({
              action = 'updateStealUI',
              x = screenX * 1920,
              y = screenY * 1080,
              scale = scale,
              visible = true
            })
            stealShown = true
          end
          if IsControlJustReleased(0, 38) then
            TriggerServerEvent('mk-events:stealPrintingMachine')
            SendNUIMessage({ action = 'updateStealUI', visible = false })
            stealShown = false
          end
        end
      elseif stealShown then
        SendNUIMessage({ action = 'updateStealUI', visible = false })
        stealShown = false
      end
    elseif stealShown then
      SendNUIMessage({ action = 'updateStealUI', visible = false })
      stealShown = false
    end
  end
end)
