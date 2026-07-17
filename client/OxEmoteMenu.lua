local function openEmoteCategory(menuId, title, wantedType, emoteList, searchTerm, page)
    page = page or 1

    local pageSize = 20
    local options = {}
    local matchingEmotes = {}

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
            matchingEmotes[#matchingEmotes + 1] = {
                name = emoteName,
                data = emoteData
            }
        end
    end

    table.sort(matchingEmotes, function(a, b)
        local titleA = tostring(a.data.label or a.name):lower()
        local titleB = tostring(b.data.label or b.name):lower()

        return titleA < titleB
    end)

    local totalItems = #matchingEmotes
    local totalPages = math.max(1, math.ceil(totalItems / pageSize))

    if page < 1 then
        page = 1
    elseif page > totalPages then
        page = totalPages
    end

    local startIndex = ((page - 1) * pageSize) + 1
    local endIndex = math.min(startIndex + pageSize - 1, totalItems)

    options[#options + 1] = {
        title = 'Zoeken',
        description = searchTerm and searchTerm ~= ''
            and ('Huidige zoekterm: %s'):format(searchTerm)
            or 'Zoek op naam of command',
        icon = 'magnifying-glass',

        onSelect = function()
            local input = lib.inputDialog(
                ('Zoeken in %s'):format(title),
                {
                    {
                        type = 'input',
                        label = 'Zoekterm',
                        description = 'Zoek op naam of command',
                        required = true
                    }
                }
            )

            if not input then
                return
            end

            local newSearchTerm = input[1]

            openEmoteCategory(
                menuId,
                title,
                wantedType,
                emoteList,
                newSearchTerm,
                1
            )
        end
    }

    for index = startIndex, endIndex do
        local emote = matchingEmotes[index]

        if emote then
            local selectedName = emote.name
            local selectedType = wantedType
            local selectedData = emote.data

            options[#options + 1] = {
                title = selectedData.label or selectedName,
                description = ('/e %s'):format(selectedName),

                onSelect = function()
                    TriggerEvent(
                        'rpemotes:client:selectEmote',
                        selectedName,
                        selectedType
                    )
                end
            }
        end
    end

    if page > 1 then
        options[#options + 1] = {
            title = 'Vorige pagina',
            description = ('Pagina %d van %d'):format(page, totalPages),
            icon = 'arrow-left',

            onSelect = function()
                openEmoteCategory(
                    menuId,
                    title,
                    wantedType,
                    emoteList,
                    searchTerm,
                    page - 1
                )
            end
        }
    end

    if page < totalPages then
        options[#options + 1] = {
            title = 'Volgende pagina',
            description = ('Pagina %d van %d'):format(page, totalPages),
            icon = 'arrow-right',

            onSelect = function()
                openEmoteCategory(
                    menuId,
                    title,
                    wantedType,
                    emoteList,
                    searchTerm,
                    page + 1
                )
            end
        }
    end

    lib.registerContext({
        id = menuId,
        title = ('%s — %d/%d'):format(title, page, totalPages),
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
            { -- NOG CHECK TOEVOEGEN
                title = 'Dierenemotes',
                description = 'Bekijk alle dierenemotes',
                icon = 'paw',
                onSelect = function()
                    openEmoteCategory(
                        'rpemotes_animal_emotes',
                        'Dierenemotes',
                        EmoteType.ANIMAL_EMOTES,
                        EmoteData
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