
ESX = exports["es_extended"]:getSharedObject()



lib.addRadialItem({
    {
        id = 'interactions',
        label = 'Spiller Handlinger', 
        icon = 'fas fa-user-cog',
        menu = 'interaktioner_menu'
    },
    {
        id = 'idcard',
        label = 'Vis ID',
        icon = 'id-card',
        onSelect = function()
            commonFunctions('show_id')
        end
    },
})



lib.registerRadial({
    id = 'functions_menu',
    items = {
        { 
            label = "Tilgå Multi Job",
            icon = 'fa-solid fa-people-roof',
            num = '2',
            onSelect = function()
                ExecuteCommand('jobs')
            end
        },
        {
            label = "Animationer",
            icon = 'fa-solid fa-person-walking',
            num = '3',
            onSelect = function()
                ExecuteCommand('emotemenu')
            end
        },
        {
            label = "Vis Oplysninger",
            icon = 'fa-solid fa-circle-info',
            num = '1',
            onSelect = function()
                TriggerEvent('getInfo')
            end
        }
    }
})


lib.registerRadial({
    id = 'interaktioner_menu',
    items = {
        {
            label = "Giv Strips på",
            value = 'ziptie_on',
            icon = 'handcuffs',
            onSelect = function()
                crimeFunctions('ziptie_on')
            end
        },
        {
            label = "Tag Strips af",
            value = 'ziptie_off',
            icon = 'handcuffs',
            onSelect = function()
                crimeFunctions('ziptie_off')
            end
        },
        {
            label = "Sæt i bil",
            value = 'put_vehicle',
            icon = 'car',
            onSelect = function()
                crimeFunctions('put_vehicle')
            end
        },
        {
            label = "Fjern fra bil",
            value = 'takeout_vehicle',
            icon = 'car',
            onSelect = function()
                crimeFunctions('takeout_vehicle')
            end
        },
        {
            label = "Visiter",
            value = 'check_pockets',
            icon = 'fa-solid fa-people-robbery',
            onSelect = function()
                crimeFunctions('check_pockets')
            end
        }, 
        {
            label = "Eskorter",
            value = 'drag_person', 
            icon = 'fa-solid fa-hands-bound',
            onSelect = function()
                crimeFunctions('drag_person')
            end
        }
    }
})

RegisterNetEvent('getInfo')
AddEventHandler('getInfo', function()
    lib.callback('nt_personalmenu:getServerData', false, function(cash, bank, dirty, job, grade, gradename, firstname, lastname, sex, dob, height)
        local contextOptions = {
            {
                title = '',
            },
            {
                title = 'Personlige Oplysninger:',
                description = '' ..firstname.. ' ' ..lastname..  '\n Telefonnummer: Ikke registreret',
                icon = 'user',
            },
            {
                title = '',
            },
            {
                title = 'Økonomi:',
                description = 'Bank Konto: '  .. bank..  ' DKK\n Kontant: ' .. cash.. ' DKK \n Sorte Kontanter: ' .. dirty.. ' DKK',
                icon = 'briefcase',
            },
            {
                title = '',
            },
            {
                title = 'Beskæftligelse:',
                description = "Arbejde hos ".. job.. "\n (" ..grade.. ")",
                icon = 'briefcase',
            },
        }

        lib.registerContext({
            id = 'info_menu',
            title = 'Oversigt over '..firstname.. ' ' ..lastname..  '',
            options = contextOptions,
        })
        lib.showContext('info_menu')

    end)
end)


--################################################
--##               Interaktioner                ##
--################################################

function crimeFunctions(value)
    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
    spiller = GetPlayerPed(ESX.Game.GetClosestPlayer())
    if closestPlayer ~= -1 and closestDistance <= 3.0 then
        if value == 'ziptie_on' then
            if not IsPedInAnyVehicle(GetPlayerPed(GetPlayerServerId(closestPlayer)), false) then
                TriggerServerEvent('srp_thiefmenu:handcuff', GetPlayerServerId(closestPlayer))
            else
                lib.notify({
                    title = '',
                    description = 'Du kan ikke give strips på en, som sidder i en bil.',
                    type = 'error'
                })
            end
        elseif value == 'ziptie_off' then
            if not IsPedInAnyVehicle(GetPlayerPed(GetPlayerServerId(closestPlayer)), false) then
                TriggerServerEvent('srp_thiefmenu:handcuff2', GetPlayerServerId(closestPlayer))
            else
                lib.notify({
                    title = '',
                    description = 'Du kan ikke give strips af en, som sidder i en bil.',
                    type = 'error'
                })
            end
        elseif value == 'put_vehicle' then
            TriggerServerEvent('srp_thiefmenu:putInVehicle', GetPlayerServerId(closestPlayer))
        elseif value == 'takeout_vehicle' then
            TriggerServerEvent('srp_thiefmenu:OutVehicle', GetPlayerServerId(closestPlayer))
        elseif value == 'drag_person' then
            TriggerServerEvent('srp_thiefmenu:drag', GetPlayerServerId(closestPlayer))


        elseif value == 'check_pockets' then
            local target_id = GetPlayerServerId(closestPlayer)
            local dead = lib.callback.await("pp:checkdead", false, GetPlayerServerId(closestPlayer))
            if dead then
                lib.notify({
                    title = '',
                    description = 'Du kan ikke visitere personen da han er død.',
                    type = 'error'
                })
                return
            end
            exports.ox_inventory:openInventory('player', target_id)
        end
    else
        exports['mythic_notify']:DoHudText('error', 'Ingen personer i nærheden', 5000)
    end
end

function commonFunctions(value)
    -- if value == 'show_phonenumber' then
    --     if myPhoneNumber == '' then
    --         ESX.TriggerServerCallback('srp:requestNumber', function(thisNumber)
    --             myPhoneNumber = thisNumber
    --             TriggerServerEvent('3dme:shareDisplay', "* Telefonnummer: " .. myPhoneNumber .. ' *')
    --         end)
    --     else
    --         TriggerServerEvent('3dme:shareDisplay', "* Telefonnummer: " .. myPhoneNumber .. ' *')
    --     end
    if value == 'show_id' then
        local player, distance = ESX.Game.GetClosestPlayer()
        TriggerServerEvent('jsfour-idcard:open', GetPlayerServerId(PlayerId()), GetPlayerServerId(PlayerId()))
        TriggerServerEvent('jsfour-idcard:open', GetPlayerServerId(PlayerId()), GetPlayerServerId(PlayerId()), 'driver')
        
        if distance ~= -1 and distance <= 3.0 then
            TriggerServerEvent('jsfour-idcard:open', GetPlayerServerId(PlayerId()), GetPlayerServerId(player))
            TriggerServerEvent('jsfour-idcard:open', GetPlayerServerId(PlayerId()), GetPlayerServerId(player), 'driver')
        end
    elseif value == 'show_info' then
        print(json.encode(PlayerData))
        -- ESX.TriggerServerCallback('getPlayerInfo', function(playerInfo)
        --     local money = playerInfo.money
        --     local job = playerInfo.job
        --     local name = playerInfo.name
        --     local phoneNumber = playerInfo.phoneNumber

        --     local menuItems = {
        --         { label = "Money: $" .. money, value = "money" },
        --         { label = "Job: " .. job, value = "job" },
        --         { label = "Name: " .. name, value = "name" },
        --         { label = "Phone Number: " .. phoneNumber, value = "phone" },
        --     }

        --     local radialMenu = {
        --         id = 'player_menu',
        --         items = menuItems
        --     }

        --     lib.registerRadial(radialMenu)

        --     lib.addRadialItem({
        --         id = 'player_info',
        --         label = 'Player Info',
        --         icon = 'user',
        --         menu = 'player_menu'
        --     })
   
        -- end)
    elseif value == 'blindfold_toggle' then
        local player, distance = ESX.Game.GetClosestPlayer()
        if distance ~= -1 and distance <= 3.0 then
            if IsPedInAnyVehicle(GetPlayerPed(player)) then
                exports['mythic_notify']:SendAlert('error', 'Du kan ikke give personer i et køretøj blindfold på.', 5000)
            else
                ESX.TriggerServerCallback('jsfour-blindfold:itemCheck', function(hasItem)
                    TriggerServerEvent('jsfour-blindfold', GetPlayerServerId(player), hasItem)
                end)
            end
        else
            exports['mythic_notify']:SendAlert('error', 'Ingen personer i nærheden', 5000)
        end
    elseif value == 'surrender_now' then
        TriggerEvent('netjo_updated_animation:OnEmotePlay', 'Emotes', 'surrender')
    elseif value == 'hat_toggle' then
        TriggerEvent('netjo_updated_animation:hat-toggle')
    elseif value == 'glasses_toggle' then
        TriggerEvent('netjo_updated_animation:glasses-toggle')
    elseif value == 'mask_toggle' then
        TriggerEvent('netjo_updated_animation:mask-toggle')
    elseif value == 'bag_toggle' then
        TriggerEvent('netjo_updated_animation:bag-toggle')
    elseif value == 'shirt_toggle' then
        TriggerEvent('netjo_updated_animation:shirt-toggle')
    elseif value == 'pants_toggle' then
        TriggerEvent('netjo_updated_animation:pants-toggle')
    elseif value == 'shoes_toggle' then
        TriggerEvent('netjo_updated_animation:shoes-toggle')
    elseif value == 'watch_toggle' then
        TriggerEvent('netjo_updated_animation:watch-toggle')
    elseif value == 'chain_toggle' then
        TriggerEvent('netjo_updated_animation:chain-toggle')
    elseif value == 'vest_toggle' then
        TriggerEvent('netjo_updated_animation:vest-toggle')
    elseif value == 'decals_toggle' then
        TriggerEvent('netjo_updated_animation:decals-toggle')
    end
end








