--!strict
-- One history per practice run. A ticket starts at its first graded answer.
-- Watching a lesson and finishing with help update that ticket in place.
local FollowUps = {LIMIT = 80}

export type Ticket = {
    skill: string,
    correct: boolean,
    watched: boolean,
    done: boolean,
    gap: number?,
}
type Count = {right: number, tries: number}

-- Call once per new problem, never for a guided step or a corrected answer.
function FollowUps.first(history: {Ticket}, skill: string, correct: boolean): Ticket
    assert(#skill > 0, "Expected a skill")
    local gap: number? = nil
    -- Match only the most recent attempt at this skill. A previous lesson
    -- cannot keep earning credit for every subsequent correct answer.
    for i = #history, 1, -1 do
        local previous = history[i]
        if previous.skill == skill then
            if previous.watched and not previous.correct then
                gap = #history - i
            end
            break
        end
    end

    -- Match before eviction, as in the game. The gap stays attached to the
    -- follow-up even when the original missed problem leaves the window.
    local ticket: Ticket = {
        skill = skill, correct = correct, watched = false, done = correct, gap = gap,
    }
    table.insert(history, ticket)
    if #history > FollowUps.LIMIT then table.remove(history, 1) end
    return ticket
end

function FollowUps.watch(ticket: Ticket)
    if not ticket.done and not ticket.correct then ticket.watched = true end
end

function FollowUps.finishWithHelp(ticket: Ticket)
    ticket.done = true
end

local function count(): Count
    return {right = 0, tries = 0}
end

function FollowUps.score(history: {Ticket})
    local immediate, spaced = count(), count()
    for _, ticket in history do
        if ticket.gap ~= nil then
            local bucket = if ticket.gap == 0 then immediate else spaced
            bucket.tries += 1
            if ticket.correct then bucket.right += 1 end
        end
    end
    return {
        immediate = immediate,
        spaced = spaced,
        combined = {right = immediate.right + spaced.right, tries = immediate.tries + spaced.tries},
    }
end

return FollowUps
