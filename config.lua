Config = {}

Config.FillAlpha = 150
Config.BorderScale = 0.0001
Config.BorderAlpha = 255
Config.Pad = 25.0
Config.TextPadFactor = 1.0 -- marge de securite autour des textes, en multiple de la plus grande taille de police (evite que les glyphes soient rognes)
Config.FlipY = true
Config.PlayerCheckInterval = 2000
Config.AtlasSize = 4096

-- Polices disponibles (polices systeme, pas besoin de fichier TTF)
Config.Fonts = {
    'Arial',
    'Verdana',
    'Georgia',
    'Courier New',
    'Trebuchet MS',
    'Comic Sans MS',
}
Config.DefaultFont = 'Arial'
Config.DefaultSize = 32
Config.DefaultColor = { 255, 255, 255 }
Config.DefaultAlpha = 255
Config.DefaultAlign = 'center' -- 'left' | 'center' | 'right'
Config.DefaultOutline = true
Config.DefaultOutlineColor = { 0, 0, 0 }
Config.DefaultOutlineAlpha = 255
Config.DefaultOutlineWidth = 4

Config.TestTexts = {
    {
        text = 'Elysian Island',
        font = 'Arial',
        size = 34,
        bold = true,
        color = { 70, 130, 220 },
        alpha = 255,
        align = 'center',
        rotation = 0,
        outline = true,
        outlineColor = { 0, 0, 0 },
        outlineAlpha = 200,
        outlineWidth = 4,
        x = -150.0,
        y = -1620.0,
    },
    {
        text = 'Vespucci Beach',
        font = 'Trebuchet MS',
        size = 30,
        bold = false,
        color = { 240, 200, 90 },
        alpha = 255,
        align = 'center',
        rotation = 0,
        outline = true,
        outlineColor = { 0, 0, 0 },
        outlineAlpha = 200,
        outlineWidth = 3,
        x = -1180.0,
        y = -1580.0,
    },
    {
        text = 'Vinewood Hills',
        font = 'Georgia',
        size = 38,
        bold = true,
        color = { 180, 210, 130 },
        alpha = 255,
        align = 'center',
        rotation = 0,
        outline = true,
        outlineColor = { 20, 20, 20 },
        outlineAlpha = 220,
        outlineWidth = 5,
        x = -250.0,
        y = 650.0,
    },
    {
        text = 'Sandy Shores',
        font = 'Courier New',
        size = 28,
        bold = false,
        color = { 230, 200, 120 },
        alpha = 255,
        align = 'center',
        rotation = 0,
        outline = true,
        outlineColor = { 0, 0, 0 },
        outlineAlpha = 200,
        outlineWidth = 3,
        x = 1850.0,
        y = 3650.0,
    },
    {
        text = 'Paleto Bay',
        font = 'Verdana',
        size = 30,
        bold = false,
        color = { 120, 190, 220 },
        alpha = 255,
        align = 'center',
        rotation = 0,
        outline = true,
        outlineColor = { 0, 0, 0 },
        outlineAlpha = 200,
        outlineWidth = 3,
        x = -150.0,
        y = 6300.0,
    },
    {
        text = 'Fort Zancudo',
        font = 'Comic Sans MS',
        size = 26,
        bold = false,
        color = { 200, 60, 60 },
        alpha = 255,
        align = 'center',
        rotation = 0,
        outline = true,
        outlineColor = { 0, 0, 0 },
        outlineAlpha = 220,
        outlineWidth = 3,
        x = -2050.0,
        y = 3050.0,
    },
}
