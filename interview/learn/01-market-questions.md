# What Interviewers Ask Someone Like Me

**Profile:** 5 years, team lead at a service company, Flutter + React + some Node, targeting Senior Full-Stack in Hyderabad.
**Written:** 2026-12-31

**How to read this:** items marked **[reported]** come from candidate reports or guides found in search (sources at the end). I read search summaries, not the full threads, and most reports are anonymous. Everything else is Claude's general knowledge of these interviews: good for practice, not proof of what one company will ask.

## The usual rounds

The order and number vary by company. Ask the recruiter for the exact list.

| Round | What they are checking | Plan weeks |
|---|---|---|
| Recruiter call | Fit, CTC, 60-day notice, reason for leaving | 10-12 |
| DSA / coding | Can you solve and explain without help? | F2 onward |
| Machine coding or take-home | Can you build a small working feature cleanly? | 6, 10 |
| Frontend + backend deep dive | Do you understand what you have shipped? | 1-4, 6-8 |
| System design / LLD | Trade-offs, data model, scaling | 8-11 |
| Hiring manager | Ownership, leadership, conflict | 11-12 |

## What candidates reported

- **Swiggy, SDE-2 Full Stack:** a word-game API in Node with SQLite, and a home inventory app in React + TypeScript. Another candidate got a 3-hour React + Node CRUD take-home. **[reported]**
- **Amber, junior full-stack (July 2026):** Valid Parentheses, PostgreSQL basics, what indexing is. **[reported]**
- **Ibexlabs, Hyderabad:** React hooks and state, Node async patterns, SQL queries. **[reported]**
- **Kapiva:** first round was mostly high-level and low-level design, plus Node scenarios. **[reported]**
- **Sureify, Hyderabad:** React Router, optimising SQL queries. **[reported]**
- **Salesforce, Hyderabad:** design a notification system for millions of users. **[reported]**
- **Microsoft, Hyderabad:** a stack problem similar to Min Stack. **[reported]**

**Pattern:** small CRUD apps, SQL and indexing, async Node and design come up more than trivia.

## Questions to be ready for

**JavaScript / TypeScript**
1. What does this print? (`var` in a loop, closures, promises vs `setTimeout`)
2. Write `debounce`, `once`, `memoize` or `Promise.all` from scratch.
3. `unknown` vs `any`? When do you use generics?

**React**
1. What causes a re-render, and how do you find and fix a slow screen?
2. When do you not need `useEffect`?
3. Where should state live: local, context, a store, or React Query?
4. Build a search box with debounce, loading, error and cancelled requests.

**Node + APIs**
1. How does the event loop work, and what blocks it?
2. Design REST endpoints with validation, pagination and error handling.
3. JWT vs sessions? Where do you store the token, and how do you log someone out?
4. A payment request is sent twice. How do you avoid charging twice?

**SQL / PostgreSQL**
1. Second-highest salary; top N per group; customers with no orders.
2. What is an index, and when does it make things worse?
3. A query is slow. What do you do first? (`EXPLAIN ANALYZE`)
4. What are transactions and isolation levels?

**DSA**
1. Arrays and hash maps, two pointers, sliding window, stack.
2. Binary search, linked lists, trees; then graphs and basic DP.

**System design / LLD**
1. URL shortener, notification system, chat, file upload.
2. Parking lot, Splitwise, ticket booking.
3. Follow-up every time: what breaks at 10x traffic?

## Questions aimed at my background

These come from my resume, so they are the easiest to predict and the worst to fumble.

| Question | What they are really asking |
|---|---|
| Walk me through your most complex project. What did *you* build? | Did you do it, or were you near it? |
| Your strongest skill is Flutter. Why full-stack web? | Will you struggle or leave? |
| How deep is your Node and database work? | Is "full-stack" real? |
| You lead 5-6 people. How much do you still code? | Are you hands-on? |
| How do you use AI, and how do you check its output? | Can you work without it? |
| Tell me about a conflict, a missed deadline, a decision you regret. | Honesty and ownership |
| Why leave a service company for product? | Motivation beyond salary |

**On AI:** policies differ. Google and Canva allow AI in some rounds; Amazon is listed as not allowing it in coding rounds. **[reported]** No India-specific data found. Prepare without AI, and ask the recruiter about the rule before each round.

## My biggest risks today

1. **DSA:** never practised, and it can end the process early.
2. **SQL and Node depth:** level still unknown, and both show up in the reports above.
3. **Project stories:** `notes/stories.md` is still a blank template.
4. **Half answers:** check-ins show I skip the "why". Interviewers score the "why".

## Sources

- [Swiggy SDE-2 Full Stack (1)](https://leetcode.com/discuss/post/6847311/), [Swiggy SDE-2 Full Stack (2)](https://leetcode.com/discuss/post/7143750/)
- [Amber ASDE Full Stack](https://leetcode.com/discuss/post/8410024/amber-asde-full-stack-interview-experien-2lsf/)
- [Ibexlabs](https://www.glassdoor.ca/Interview/Ibexlabs-Interview-Questions-E3231835.htm), [Kapiva](https://www.glassdoor.co.uk/Interview/Kapiva-Interview-E1641866-RVW101993161.htm), [Sureify](https://www.glassdoor.co.uk/Interview/Sureify-Interview-E1891036-RVW99033842.htm)
- [Salesforce SDE2](https://leetcode.com/discuss/post/7646255/salesforce-sde2-march-2026-by-anonymous_-gsuo/), [Microsoft SDE 2 Hyderabad](https://leetcode.com/discuss/interview-experience/7541629)
- [KORE1 full-stack guide](https://www.kore1.com/full-stack-developer-interview-questions/), [GreatFrontEnd React guide](https://www.greatfrontend.com/blog/top-30-reactjs-interview-questions-and-answers)
- [Google AI interview pilot](https://finance.yahoo.com/sectors/technology/articles/asking-kid-math-test-without-151500986.html), [AI policy tracker](https://www.techinterview.org/post/3233474911/ai-tool-policy-tracker-tech-companies-2026/)
