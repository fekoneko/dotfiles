Name = "translate"
NamePretty = "Translate"
Description = "Translate the phrase"

local function shellEscape(text)
    return "'" .. text:gsub("'", "'\\''") .. "'"
end

local function placeholderEntries(query)
    return { {
        Text = "Enter language pair and text to translate...",
        Subtext = "For example: en:ja Hello world",
        Keywords = { query },
    } }
end

function GetEntries(query)
    local sourceLanguage, targetLanguage, text = query:match("^(%a*)%:(%a*)%s+(.+)")
    if sourceLanguage == nil then return placeholderEntries(query) end

    local command = "trans -brief -no-warn " ..
        shellEscape(sourceLanguage) .. ":" ..
        shellEscape(targetLanguage) .. " " ..
        shellEscape(text)

    local output  = io.popen(command)
    if output == nil then return placeholderEntries(query) end

    local translation = output:read("*a"):sub(1, -2)
    output:close()

    return { {
        Text = translation,
        Subtext = (sourceLanguage == "" and "auto" or sourceLanguage) .. " → " ..
            (targetLanguage == "" and "auto" or targetLanguage),
        Keywords = { query },
        Actions = { activate = "wl-copy " .. shellEscape(translation) },
    } }
end
