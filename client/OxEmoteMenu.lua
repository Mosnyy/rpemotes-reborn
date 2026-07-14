local function openEmoteCategory(menuId, title, wantedType)
    local options = {}

    for emoteName, emoteData in pairs(EmoteData) do
        if emoteData.emoteType == wantedType then
            options[#options + 1] = {
                title = emoteData.label or emoteName,
                description = ('/e %s'):format(emoteName),
                onSelect = function()
                    TriggerEvent('rpemotes:client:selectEmote', emoteName, emoteData.emoteType)
                end
            }
        end

        -- TIJDELIJK
        if #options >= 20 then
            break
        end
    end

    table.sort(options, function(a, b)
        return a.title:lower() < b.title:lower()
    end)

    lib.registerContext({
        id = menuId,
        title = title,
        menu = 'rpemotes_main',
        options = options
    })

    lib.showContext(menuId)
end

local function openOxEmoteMenu()
    lib.registerContext({
        id = 'rpemotes_main',
        title = 'Emote Menu',
        options = {
            {
                title = 'Emotes',
                description = 'Bekijk normale emotes',
                icon = 'person',
                onSelect = function()
                    openEmoteCategory(
                        'rpemotes_normal_emotes',
                        'Emotes',
                        EmoteType.EMOTES
                    )
                end
            },
            {
                title = 'Dansjes',
                description = 'Bekijk dansjes',
                icon = 'music',
                onSelect = function()
                    openEmoteCategory(
                        'rpemotes_dances',
                        'Dansjes',
                        EmoteType.DANCES
                    )
                end
            },
            {
                title = 'Stop emote',
                icon = 'stop',
                onSelect = function()
                    EmoteCancel()
                end
            }
        }
    })

    lib.showContext('rpemotes_main')
end

AddEventHandler('rpemotes:client:openOxMenu', openOxEmoteMenu)