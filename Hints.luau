--!strict
-- The caller supplies a three-digit dividend, a one-digit divisor (2 to 9)
-- and parsed nonnegative integers. The decision code stays server-side.
local Hints = {}

local messages = {
    correct = "Correct on the first try.",
    regroup = "A remainder must be smaller than %d. Let’s regroup.",
    remainder = "Your quotient is right. Let’s check the subtraction.",
    general = "Track one quotient digit per place once you start.",
    trailing = "That first digit counts tens. Save a spot for the ones.",
    embedded = "A missing zero shifts another digit. Save a spot in every column.",
    tens = "Check the tens column. If no groups fit there, what digit holds its place?",
    ones = "Check the ones column. If no groups fit there, what digit holds its place?",
}

local function isNatural(x: number): boolean
    return x >= 0 and x < math.huge and x == math.floor(x)
end

-- A focused extraction of the first response in the game's division flow.
-- The original game accepts the correct pair before it selects an error hint.
local function original(q: number, r: number, d: number, a: number, b: number): string
    if a == q and b == r then return "correct" end
    if b >= d then return "regroup" end
    if a * 10 == q then return "trailing" end
    if a == q then return "remainder" end
    return "general"
end

-- This is the zero-in-the-quotient lesson in the newer game build.
-- The general division lesson does not have this extra branch.
local function lesson(q: number, r: number, d: number, a: number, b: number): string
    local key = original(q, r, d, a, b)
    if key == "general" and tostring(a) == string.gsub(tostring(q), "0", "") then
        return "embedded"
    end
    return key
end

local function proposed(q: number, r: number, d: number, a: number, b: number): string
    if b >= d then return "regroup" end
    if a == q then return if b == r then "correct" else "remainder" end

    -- A different remainder or repeated zeros make a specific hint less reliable.
    if b ~= r then return "general" end
    local digits = tostring(q)
    local shortened, zeroCount = string.gsub(digits, "0", "")
    if zeroCount ~= 1 or tonumber(shortened) ~= a then return "general" end
    return if digits:sub(-1) == "0" then "ones" else "tens"
end

function Hints.choose(policy: string, n: number, d: number, a: number, b: number): (string, string)
    assert(isNatural(n) and n >= 100 and n <= 999, "Expected a three-digit dividend")
    assert(isNatural(d) and d >= 2 and d <= 9, "Expected a divisor from 2 through 9")
    assert(isNatural(a) and isNatural(b), "Parse the answer before selecting a hint")
    assert(policy == "original" or policy == "lesson" or policy == "proposed", "Unknown policy")
    local rule = if policy == "original" then original elseif policy == "lesson" then lesson else proposed
    local key = rule(math.floor(n / d), n % d, d, a, b)
    return key, string.format((messages :: {[string]: string})[key], d)
end

return Hints
