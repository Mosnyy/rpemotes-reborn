local function openEmoteCategory(menuId, title, wantedType, emoteList, searchTerm)
    local options = {}

    options[#options + 1] = {
        title = 'Zoeken',
        description = searchTerm
            and ('Huidige zoekterm: %s'):format(searchTerm)
            or 'Zoek op naam of command',
        icon = 'magnifying-glass',

        onSelect = function()
            local input = lib.inputDialog(('Zoeken in %s'):format(title), {
                {
                    type = 'input',
                    label = 'Zoekterm',
                    required = true
                }
            })

            if not input then
                return
            end

            local newSearchTerm = input[1]

            openEmoteCategory(
                menuId,
                title,
                wantedType,
                emoteList,
                newSearchTerm
            )
        end
    }

    for emoteName, emoteData in pairs(emoteList) do
        local shouldAdd = emoteList ~= EmoteData
            or emoteData.emoteType == wantedType

        local matchesSearch = true

        if searchTerm and searchTerm ~= '' then
            local loweredSearch = searchTerm:lower()
            local loweredName = tostring(emoteName):lower()
            local loweredLabel = tostring(emoteData.label or ''):lower()

            matchesSearch =
                loweredName:find(loweredSearch, 1, true) ~= nil
                or loweredLabel:find(loweredSearch, 1, true) ~= nil
        end

        if shouldAdd and matchesSearch then
            local selectedName = emoteName
            local selectedType = wantedType

            options[#options + 1] = {
                title = emoteData.label or emoteName,
                description = ('/e %s'):format(emoteName),

                onSelect = function()
                    TriggerEvent(
                        'rpemotes:client:selectEmote',
                        selectedName,
                        selectedType
                    )
                end
            }
        end

        -- TIJDELIJK
        if #options >= 21 then
            break
        end
    end

    table.sort(options, function(a, b)
        if a.title == 'Zoeken' then
            return true
        end

        if b.title == 'Zoeken' then
            return false
        end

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
                        EmoteType.EMOTES,
                        EmoteData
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
                        EmoteType.DANCES,
                        EmoteData
                    )
                end
            },
            {
                title = 'Gedeelde emotes',
                description = 'Emotes met een andere speler',
                icon = 'handshake',
                onSelect = function()
                    openEmoteCategory(
                        'rpemotes_shared_emotes',
                        'Gedeelde emotes',
                        EmoteType.SHARED,
                        SharedEmoteData
                    )
                end
            },
            {
                title = 'Prop-emotes',
                description = 'Emotes met voorwerpen',
                icon = 'box',
                onSelect = function()
                    openEmoteCategory(
                        'rpemotes_prop_emotes',
                        'Prop-emotes',
                        EmoteType.PROP_EMOTES,
                        EmoteData
                    )
                end
            },

            {
                title = 'Gezichtsuitdrukkingen',
                description = 'Verander je gezichtsuitdrukking',
                icon = 'face-smile',
                onSelect = function()
                    openEmoteCategory(
                        'rpemotes_expressions',
                        'Gezichtsuitdrukkingen',
                        EmoteType.EXPRESSIONS,
                        ExpressionData
                    )
                end
            },

            {
                title = 'Loopstijlen',
                description = 'Verander je loopstijl',
                icon = 'person-walking',
                onSelect = function()
                    openEmoteCategory(
                        'rpemotes_walkstyles',
                        'Loopstijlen',
                        EmoteType.WALKS,
                        WalkData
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