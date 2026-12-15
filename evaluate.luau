-- Regression tests and data export share one runner so the demo cannot
-- quietly diverge from the rules. Each row is a response, not a person.
local Hints = require("./Hints")
local Cases = require("./Cases")
local Division = require("./Division")
local policies = {"original", "lesson", "proposed"}
local groups = {"omitted_tens", "omitted_ones", "correct", "wrong_remainder",
    "unrelated_quotient", "mixed_errors", "impossible_remainder"}
local results, total, filmChecks = {}, 0, 0
local function flagsZero(key)
    return key == "ones" or key == "tens" or key == "trailing" or key == "embedded"
end

local function verifyLesson(n, d, place)
    local views = Division({n=n, d=d}, "zero")
    assert(#views == 3 and views[1].name == "Equal shares")
    for i = 1, 2 do
        local prompt = "Write 0 in the " .. place .. " column"
        assert(views[i].scenes[2].caption:find(prompt, 1, true), prompt)
    end
    for _, view in views do
        for _, scene in view.scenes do
            assert(scene.seconds > 0 and #scene.art > 0)
            for _, item in scene.art do
                assert(item.x >= 0 and item.y >= 0 and item.w > 0 and item.h > 0)
                assert(item.x + item.w <= 964.1 and item.y + item.h <= 316.1)
                assert(item.at + 0.5 < scene.seconds)
            end
        end
    end
    filmChecks += 1
end

Cases.each(function(group, n, d, a, b, expected)
    total += 1
    local row = results[group] or {count=0, original=0, lesson=0, proposed=0}
    results[group] = row
    row.count += 1
    for _, policy in policies do
        local key = Hints.choose(policy, n, d, a, b)
        if policy == "proposed" then
            assert(key == expected, `{group}: {n}/{d}, {a}R{b} gave {key}, expected {expected}`)
        end
        if flagsZero(key) then row[policy] += 1 end
    end
    if expected == "ones" or expected == "tens" then verifyLesson(n, d, expected) end
end)

assert(total == 3510 and filmChecks == 585)
assert(results.omitted_tens.count == 351 and results.omitted_ones.count == 234)
assert(results.omitted_tens.original == 0 and results.omitted_ones.original == 234)
assert(results.omitted_tens.lesson == 351 and results.omitted_ones.lesson == 234)
assert(results.mixed_errors.original == 234 and results.mixed_errors.lesson == 585)
assert(results.mixed_errors.proposed == 0)
for _, group in groups do
    local row = results[group]
    if group ~= "omitted_tens" and group ~= "omitted_ones" and group ~= "mixed_errors" then
        for _, policy in policies do assert(row[policy] == 0) end
    end
    print("GROUP", group, row.count, row.original, row.lesson, row.proposed)
end
for _, example in Cases.examples do
    local name, n, d, a, b, expected, explanation = table.unpack(example)
    local first, before = Hints.choose("original", n, d, a, b)
    local current, lesson = Hints.choose("lesson", n, d, a, b)
    local nextKey, proposed = Hints.choose("proposed", n, d, a, b)
    assert(nextKey == expected)
    print("DEMO", name, n, d, a, b, first, before, current, lesson, nextKey, proposed, explanation)
end
print("PASS", total, "responses and", filmChecks, "lesson checks. GROUP: name, count, original, lesson, proposed.")

-- With -a scenes, also export the same timed geometry the game uses.
local function encode(v)
    if type(v) == "string" then
        return '"' .. v:gsub("\\","\\\\"):gsub('"','\\"'):gsub("\n","\\n") .. '"'
    end
    if type(v) ~= "table" then return tostring(v) end
    local a = {}
    if #v > 0 then
        for _, value in v do table.insert(a, encode(value)) end
        return "[" .. table.concat(a,",") .. "]"
    end
    for key, value in v do table.insert(a, encode(key) .. ":" .. encode(value)) end
    table.sort(a)
    return "{" .. table.concat(a,",") .. "}"
end
if (...) == "scenes" then
    local seen = {}
    for _, example in Cases.examples do
        local n, d = example[2], example[3]
        local key = n .. "/" .. d
        if not seen[key] then
            seen[key] = true
            print("SCENES", key, encode(Division({n=n, d=d}, "zero")))
        end
    end
end
