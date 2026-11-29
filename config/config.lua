return {
    Debug = false,

    Item = {
        enabled = true, -- false: the radio works without an item (key only)
        name = 'radio',
    },

    Keys = {
        open = 'F3', -- '' to disable the key (item use still works)
        panic = '', -- optional key for the panic button
    },
    -- Talking uses pma-voice's own radio key (+radiotalk, default LMENU)

    channelRange = { 1, 999 },
    maxFavorites = 12,
    maxListenIn = 4,
    defaultVolume = 50,
    -- Default sizes in % (60–140). Players can change them in Settings.
    defaultSize = 110, -- radio
    defaultListSize = 70, -- on-screen member list

    -- Secure channels need the job to be on duty (ESX has no duty, always on)
    requireDuty = true,

    -- Channels shown in the Channels tab. Without `jobs` a channel is open to everyone.
    categories = {
        {
            label = 'Police',
            color = '#3b82f6',
            channels = {
                { id = 1, label = 'Patrol 1', jobs = { 'police', 'sheriff' } },
                { id = 2, label = 'Patrol 2', jobs = { 'police', 'sheriff' } },
                { id = 3, label = 'Tactical', jobs = { 'police', 'sheriff' } },
                { id = 4, label = 'Detectives', jobs = { 'police', 'sheriff' } },
                { id = 5, label = 'Command', jobs = { 'police', 'sheriff' } },
                { id = 6, label = 'Traffic', jobs = { 'police', 'sheriff' } },
                { id = 7, label = 'Scene', jobs = { 'police', 'sheriff' } },
            },
        },
        {
            label = 'EMS',
            color = '#ef4444',
            channels = {
                { id = 10, label = 'Emergency 1', jobs = { 'ambulance' } },
                { id = 11, label = 'Emergency 2', jobs = { 'ambulance' } },
                { id = 12, label = 'Hospital', jobs = { 'ambulance' } },
                { id = 13, label = 'Air Unit', jobs = { 'ambulance' } },
            },
        },
        {
            label = 'Joint',
            color = '#f59e0b',
            channels = {
                { id = 20, label = 'Joint Ops', jobs = { 'police', 'sheriff', 'ambulance' } },
            },
        },
        {
            label = 'Civilian',
            color = '#22c55e',
            channels = {
                { id = 50, label = 'General 1' },
                { id = 51, label = 'General 2' },
                { id = 52, label = 'General 3' },
            },
        },
    },

    -- The panic button is shown on these channels
    emergencyChannels = { 1, 2, 3, 10, 11, 20 },

    Panic = {
        cooldown = 30, -- seconds
        blipDuration = 60, -- seconds
        sound = true,
        blip = { sprite = 161, color = 1, scale = 1.2 },
    },

    -- On-screen list of the people on your channel (players can hide it in settings)
    MemberList = {
        enabled = true,
        position = 'top-left', -- 'top-left', 'top-right', 'bottom-left', 'bottom-right'
        showListenIn = true, -- also show who is talking on the channels you listen in on
        max = 12,
    },

    Battery = {
        enabled = false,
        drain = 0.5, -- % per minute while on
        talkDrain = 1.5, -- % per minute while talking
        charge = 2.0, -- % per minute in a vehicle
    },

    Signal = {
        enabled = false,
        interior = 20, -- % lost inside interiors
        underwater = 80,
        vehicle = 10, -- % gained in a vehicle
        height = 15, -- % gained above 50 m
    },

    Intervals = {
        itemCheck = 5000, -- ms between checks that the player still has the radio
    },
}
