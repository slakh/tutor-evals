-- Generate from a known answer and a deliberate edit. The production rule
-- starts from the dividend. This oracle does not call the rule under test.
local Cases = {}

function Cases.each(visit)
    for d = 4, 9 do
        for r = 0, d - 1 do
            local function exercise(q, shortened, place)
                local n = q * d + r
                local different = (r + 1) % d
                visit("omitted_" .. place, n, d, shortened, r, place)
                visit("correct", n, d, q, r, "correct")
                visit("wrong_remainder", n, d, q, different, "remainder")
                visit("unrelated_quotient", n, d, q + 2, r, "general")
                visit("mixed_errors", n, d, shortened, different, "general")
                visit("impossible_remainder", n, d, shortened, d, "regroup")
            end
            for ones = 1, 9 do exercise(100 + ones, 10 + ones, "tens") end
            for tens = 4, 9 do exercise(10 * tens, tens, "ones") end
        end
    end
end

-- Handwritten examples for the interactive review. None are session records.
Cases.examples = {
    {"Middle zero", 827, 8, 13, 3, "tens", "The first rule only looked for a dropped final zero. The lesson now recognizes a missing middle zero. The proposed hint names the column without giving the answer."},
    {"Final zero", 562, 7, 8, 2, "ones", "Eight groups of ten fit. The two ones left over make no full group of seven. All three rules flag the missing ones place."},
    {"Two errors", 827, 8, 13, 4, "general", "The digits still look like a skipped zero, but the remainder changed too. The lesson tackles place value first. The proposal holds back. Either could be better for learning."},
    {"Remainder", 827, 8, 103, 4, "remainder", "The quotient is already correct. Asking about the zero would distract from the subtraction."},
    {"Regroup", 827, 8, 13, 8, "regroup", "A remainder of eight contains a full group of eight. All three rules address that first."},
    {"Correct", 827, 8, 103, 3, "correct", "The quotient and remainder are both correct. No rule interrupts with a hint."},
}

return Cases
