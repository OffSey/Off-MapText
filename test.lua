local resName = GetCurrentResourceName()

CreateThread(function()
    for i = 1, #Config.TestTexts do
        exports[resName]:addText(Config.TestTexts[i])
    end
end)
