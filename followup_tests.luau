-- Reproducible with no saved profiles, game client or clock.
local F = require("./FollowUps")

local function expect(count, right, tries)
    assert(count.right == right and count.tries == tries,
        `expected {right}/{tries}, got {count.right}/{count.tries}`)
end

local function lesson(history, skill)
    local miss = F.first(history, skill, false)
    F.watch(miss)
    F.finishWithHelp(miss)
    assert(miss.done and not miss.correct)
end

local function run(gap, result)
    local history = {}
    lesson(history, "zero")
    assert(#history == 1)
    for _ = 1, gap do F.first(history, "multiply", true) end
    if result ~= "skipped" then
        local check = F.first(history, "zero", result == "right")
        if not check.correct then F.finishWithHelp(check) end
    end
    return history
end

-- Same correct answer, different placement. Both used to look like 1/1.
local immediate = F.score(run(0, "right"))
expect(immediate.combined, 1, 1)
expect(immediate.immediate, 1, 1)
expect(immediate.spaced, 0, 0)

local spaced = F.score(run(1, "right"))
expect(spaced.combined, 1, 1)
expect(spaced.immediate, 0, 0)
expect(spaced.spaced, 1, 1)
print("PASS", "Immediate and spaced follow-ups keep separate scores")

-- An incorrect first answer stays incorrect even after a successful correction.
-- No attempt contributes neither a hit nor a miss. Export these same runs to the demo.
for _, gap in {0, 1} do
    local kind = if gap == 0 then "immediate" else "spaced"
    for _, result in {"right", "wrong", "skipped"} do
        local score = F.score(run(gap, result))
        local right = if result == "right" then 1 else 0
        local tries = if result == "skipped" then 0 else 1
        expect(score[kind], right, tries)
        expect(score.combined, right, tries)
        if (...) == "demo" then
            print("CHECK", kind, result, score[kind].right, score[kind].tries)
        end
    end
end

local history = {}
local first = F.first(history, "zero", false)
F.finishWithHelp(first)
F.watch(first) -- too late
F.watch(F.first(history, "zero", true)) -- no missed answer
F.first(history, "zero", true)
expect(F.score(history).combined, 0, 0)

-- A new miss can start a new lesson. Replaying a lesson does not add an attempt.
lesson(history, "zero")
local retry = F.first(history, "zero", false)
F.watch(retry)
F.watch(retry)
F.finishWithHelp(retry)
lesson(history, "multiply")
F.first(history, "zero", true)
F.first(history, "zero", true) -- no second credit for the same lesson
F.first(history, "multiply", false)
local mixed = F.score(history)
expect(mixed.immediate, 0, 1)
expect(mixed.spaced, 1, 2)
expect(mixed.combined, 1, 3)
print("PASS", "First tries, coaching, missing checks, replay and interleaved skills")

-- At ticket 81 the lesson can leave the window while its check remains.
assert(F.LIMIT == 80)
local window = run(0, "right")
for _ = 1, 78 do F.first(window, "other", true) end
assert(#window == 80 and window[1].watched)
F.first(window, "other", true)
assert(#window == 80 and window[1].gap == 0)
expect(F.score(window).immediate, 1, 1)
F.first(window, "other", true)
assert(#window == 80)
expect(F.score(window).combined, 0, 0)

-- Look back through the previous 80 first answers before recording a new one.
expect(F.score(run(79, "right")).spaced, 1, 1)
expect(F.score(run(80, "right")).combined, 0, 0)
print("PASS", "80-ticket history, first eviction and last eligible follow-up")
