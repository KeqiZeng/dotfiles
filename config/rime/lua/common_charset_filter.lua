-- 使用独立的《通用规范汉字表》（2013）严格白名单过滤候选。
-- 候选只要包含字表外的汉字，就不再显示；非汉字内容不受影响。

local M = {}

local function is_han(codepoint)
    return codepoint == 0x3007
        or (codepoint >= 0x3400 and codepoint <= 0x4DBF)
        or (codepoint >= 0x4E00 and codepoint <= 0x9FFF)
        or (codepoint >= 0xF900 and codepoint <= 0xFAFF)
        or (codepoint >= 0x20000 and codepoint <= 0x2FA1F)
        or (codepoint >= 0x30000 and codepoint <= 0x3347F)
end

local function load_whitelist()
    local whitelist = {}
    local path = rime_api.get_user_data_dir() .. "/cn_dicts/8105.txt"
    local file = io.open(path, "r")
    if not file then
        return nil
    end

    for line in file:lines() do
        local character = line:match("^%s*(.-)%s*$")
        if character ~= "" and not character:match("^#") then
            whitelist[character] = true
        end
    end
    file:close()
    return whitelist
end

function M.init(env)
    env.common_han = load_whitelist()
end

function M.func(input, env)
    -- 字表加载失败时透传候选，避免意外清空整个候选菜单。
    if not env.common_han then
        for candidate in input:iter() do
            yield(candidate)
        end
        return
    end

    for candidate in input:iter() do
        local allowed = true
        for _, codepoint in utf8.codes(candidate.text) do
            if is_han(codepoint) and not env.common_han[utf8.char(codepoint)] then
                allowed = false
                break
            end
        end
        if allowed then
            yield(candidate)
        end
    end
end

return M
