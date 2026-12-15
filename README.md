# Tutor Evals

I built a Roblox math game for my daughter. When she finishes a problem with help, I want her to get the same reward. As a parent, I still want to know **whether she can solve the next one on her own**.

This is the part of the game that chooses a first hint and draws a lesson using the numbers the player just saw.

**[Try the interactive demo](https://slakh.github.io/tutor-evals/)** · [See the test runs](https://github.com/slakh/tutor-evals/actions/workflows/evaluate.yml)

Choose **Middle zero**, then **Two errors**. The player enters 13 both times. Watch which hint changes when the player gives a remainder of 4 instead of 3. Switch between equal shares, long division and partial quotients to see the same problem three ways.

For offline use, download [index.html](./index.html) and open it in a browser. All six examples work without Roblox, an account or an API key.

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

That experience shaped the division lesson. After a miss, the game puts another question in between and brings the skill back with different numbers. It records watching an explanation, finishing with help and solving a fresh problem separately.

**The evidence stops there.** The home observations predate the new division lesson. Whether the hint improves independent learning is still open. Student records, schoolwork and the rest of the game stay private.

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
python3 build.py --check
```

- [Division.luau](Division.luau) generates the timed geometric drawings and captions for all three methods.
- [evaluate.luau](evaluate.luau) checks the hints, scene bounds and captions. [edges.luau](edges.luau) also checks invalid inputs, ambiguous zeros and all 7,200 supported dividend/divisor pairs.
- [build.py](build.py) runs the suites and checks that the demo data and illustration match the code. Run `python3 build.py` to regenerate them.

I set the learning goals and game constraints. I used AI coding tools to implement and test the mechanics, extract this comparison and build the interactive review.
