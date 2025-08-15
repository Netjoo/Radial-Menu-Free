



exports.ox_target:addGlobalPlayer({
    {
        name = 'ziptie',
        icon = 'fas fa-handcuffs',
        label = 'Sæt strips på',
        distance = 1.5,
        items = 'ziptie',
        onSelect = function()
            crimeFunctions('ziptie_on')
        end
    },
    {
        name = 'unziptie',
        icon = 'fas fa-handcuffs',
        label = 'Tag strips af',
        distance = 1.5,
        items = 'ziptie',
        onSelect = function()
            crimeFunctions('ziptie_off')
        end
    },
})