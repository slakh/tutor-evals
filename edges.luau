local Hints = require("./Hints")
local function check(n, d, a, b, want)
    local key, message = Hints.choose("proposed", n, d, a, b)
    assert(key == want and #message > 0)
end
check(801, 8, 10, 1, "general") -- two possible zero positions
check(999, 9, 11, 0, "general") -- a missing nonzero digit
check(100, 9, 11, 1, "correct")
check(606, 2, 33, 0, "tens") -- outside the main sweep
check(901, 3, 30, 1, "general")
check(362, 2, 18, 0, "general")
check(420, 3, 14, 0, "ones") -- 140, not a two-digit quotient
check(827, 8, 13, 9, "regroup")
check(827, 8, 103, 0, "remainder")
for _, args in {
    {"unknown", 827, 8, 13, 3}, {"proposed", 99, 8, 13, 3},
    {"proposed", 827, 0, 13, 3}, {"proposed", 827, 8, -1, 3},
    {"proposed", 827, 8, 13, 1.5}, {"proposed", math.huge, 8, 13, 3},
    {"proposed", 827, 8, 0/0, 3},
} do
    assert(not pcall(Hints.choose, table.unpack(args)))
end
print("PASS", "9 edge cases and 7 invalid inputs")

-- The main fixture set is deliberately about zeros. Sweep all accepted
-- operands as a separate check on the boundary between grading and coaching.
local pairs = 0
for n = 100, 999 do
    for d = 2, 9 do
        local q, r = math.floor(n / d), n % d
        for _, rule in {"original", "lesson", "proposed"} do
            assert(Hints.choose(rule, n, d, q, r) == "correct")
            assert(Hints.choose(rule, n, d, q, (r+1) % d) == "remainder")
            assert(Hints.choose(rule, n, d, q, d) == "regroup")
        end
        pairs += 1
    end
end
assert(pairs == 7200)
print("PASS", pairs, "operand pairs, three decisions per rule")
