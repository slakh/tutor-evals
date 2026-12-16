# Tutor Evals

I built a Roblox math game for my daughter. When she finishes a problem with help, I want her to get the same reward. As a parent, I still want to know **whether she can solve the next one on her own**.

This project looks at two decisions in that game. Which hint should a player see after a mistake? And which next answer should count as evidence that the lesson helped?

**[Try the hint demo](https://slakh.github.io/tutor-evals/)** · **[Swap follow-up answers](https://slakh.github.io/tutor-evals/#follow-ups)** · [See the test runs](https://github.com/slakh/tutor-evals/actions/workflows/evaluate.yml)

Choose **Middle zero**, then **Two errors**. The player enters 13 both times. Watch which hint changes when the player gives a remainder of 4 instead of 3. Switch between equal shares, long division and partial quotients to see the same problem three ways.

For offline use, download [index.html](./index.html) and open it in a browser. Both demos work without Roblox, an account or an API key.

## One digit changes the teaching decision

A player types **13 R 3** for **827 ÷ 8**. The correct answer is **103 R 3**. The first build could catch a dropped zero at the end of a quotient. It missed this one in the middle.

![The game shares two tens across eight train cars. Each gets zero whole tens.](lesson.svg)

Each car gets one hundred. Two tens are too few to give each car a whole ten. That explains the zero. Trade those tens for twenty ones, add the seven ones, and each car gets three more, with three left over.

Now the player types **13 R 4**. A missing zero alone can't explain the answer. Should the tutor still teach place value first?

| First hint | 13 R 3 | 13 R 4 |
| --- | --- | --- |
| First build | General reminder about columns | Same reminder |
| Visual lesson build | Flag the missing zero and show equal shares | Still prioritize the zero |
| Proposed alternative | Ask what belongs in the tens column | Start with a general column check |

## What changed at home

The earlier arithmetic game logged more than 6,000 graded attempts at home. The most useful signal came from looking at the first unassisted answer to a fact on separate days. I saw previously missed facts pass a three-day recall check, slip after a later mistake, and qualify again.

That experience shaped the division lesson. The practice queue normally puts a different question before a retry. A player who picks a specific skill can go straight to another problem on that skill. The game records watching an explanation, finishing with help and solving a fresh problem separately.

**The evidence stops there.** The home observations predate the new division lesson. Whether the hint improves independent learning is still open. Student records, schoolwork and the rest of the game stay private.

## What does one score hide?

I noticed that the post-lesson score pooled two different experiences. In both, the player misses **827 ÷ 8**, watches the lesson and corrects the answer with help. The first answer to **737 ÷ 7** is the check. What happens if we swap which run gets it right?

| Synthetic results | Immediate, next problem | Spaced, after 6 × 7 | Combined |
| --- | --- | --- | --- |
| A | 105 R 2, correct | 15 R 2, missed | 1 / 2 |
| B | 15 R 2, missed | 105 R 2, correct | 1 / 2 |

[Swap the answers](https://slakh.github.io/tutor-evals/#follow-ups) or skip a check. The combined score hides which path succeeded. The split keeps that distinction visible. Players can choose their path, so a difference between the two rates alone cannot tell us which approach teaches better.

### Counting a check

- Keep the most recent **80 first answers** across all skills. Each new problem is one ticket. Guided steps and corrections stay on that ticket and never change its first answer.
- After a missed problem with a watched lesson, count only the next first answer on the same skill. A skipped check contributes no attempt. An incorrect first answer counts as a miss even if the player finishes with help.
- Record how many other problems came between the two first answers. Zero means **immediate**. One or more means **spaced**. This measures question order. A next-day recall test would measure something different.
- Match the previous attempt before evicting the oldest ticket. The check keeps its classification until it too rolls out. A lesson already outside the window cannot qualify a new check.

I reproduced both paths in the standalone game and in a local copy of the Roblox scoring code. Across 4,096 synthetic first answers in 32 runs, the two categories together matched the original combined count and number correct after every answer. That comparison used the private game source. The public [scoring module](FollowUps.luau) and [regression tests](followup_tests.luau) run independently using invented examples.

## Testing the rules

[The generator](Cases.luau) starts from known answers. [The hint logic](Hints.luau) works backwards from the problem and the player's response. The table counts how often each rule flags a missing zero.

| Synthetic response | Cases | First build | Lesson build | Alternative |
| --- | ---: | ---: | ---: | ---: |
| Only the tens zero is missing | 351 | 0 | 351 | 351 |
| Only the ones zero is missing | 234 | 234 | 234 | 234 |
| Missing zero plus a different legal remainder | 585 | 234 | 585 | 0 |
| Four other response types¹ | 2,340 | 0 | 0 | 0 |

¹ Correct answer, wrong remainder only, unrelated quotient error, or a missing zero with a remainder at least as large as the divisor.

The interesting row is the third. The alternative holds back on ambiguous answers. The lesson prioritizes place value. Both behave as designed. To choose between them, I'd hold rewards and subsequent practice fixed, compare first-try success on a new problem, count who reaches it, and check again on paper the next day.

<details>
<summary>Coverage and limitations</summary>

The zero-practice set uses quotients 40, 50, 60, 70, 80, 90 and 101 through 109, divisors 4 through 9, and every legal remainder. Six responses per problem yield 3,510 cases. Their frequencies reflect the generator. They say nothing about how common each mistake is.

I checked the two extracted rules against their corresponding game builds on all 3,510 responses each. The public suite reproduces the comparison without the private game. It also checks that the equal-shares and written methods put the zero in the right column on all 585 problems.

</details>

## Reproduce it

Use the [Luau CLI](https://luau.org/getting-started/) and Python 3.9 or later. The build uses the Python standard library.

```sh
luau evaluate.luau
luau edges.luau
luau followup_tests.luau
python3 build.py --check
```

- [Division.luau](Division.luau) generates the timed geometric drawings and captions for all three methods.
- [evaluate.luau](evaluate.luau) checks the hints, scene bounds and captions. [edges.luau](edges.luau) also checks invalid inputs, ambiguous zeros and all 7,200 supported dividend/divisor pairs.
- [followup_tests.luau](followup_tests.luau) checks both retry paths, missed or skipped checks, coaching, repeated views, interleaved skills and the 80-ticket boundary.
- [build.py](build.py) runs the suites and checks that both demos and the illustration use current results. Run `python3 build.py` to regenerate them.

I set the learning goals and game constraints. I used AI coding tools to implement and test the mechanics, extract this comparison and build the interactive review.
