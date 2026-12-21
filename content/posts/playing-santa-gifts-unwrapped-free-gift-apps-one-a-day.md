---
title: "Playing Santa: Gifts Unwrapped - Free Gift Apps, One a Day"
description: "Playing Santa this holiday season: a free gift app, unwrapped each day, to share with friends, family, and fellow developers."
date: 2026-12-18T19:40:39Z
lastmod: 2026-12-18T19:40:39Z
keywords: ["holiday", "gifts", "free apps", "side projects", "santa", "apps"]
tags: ["AI", "holiday", "apps", "gifts"]
categories: ["AI", "Development"]
layout: post
type: "post"
---

**Sixteen small gifts, one box a day, all free.** Here is what's inside, how I'm making them, and where to open & get them.

<!--more-->

![Playing Santa: Gifts Unwrapped](/img/playing-santa-intro-post.png)

## Giving is in the air

**Playing Santa: Gifts Unwrapped** is a set of 16 small, fun web apps, one opening per day. Each one is a gift you can send to someone. Four are open so far and twelve more follow, one a day. Each also gets a build-story post, where I tell you how it was made and what went wrong.

As the holiday giving mood is in the air, I thought it would be nice to share some gift apps with my readers and wish them a very happy and prosperous holiday season. It's for anyone who wants a fun & useful gift app for the holidays. There is a mix of gift apps, some celebrating the holidays and some about AI adoption fun.

**Use the free, fun gifts and send them with your friends & family. Happy Holidays!**

## Constraints to keep it simple & fun

The gift apps are simple to use and fun to share with your friends & family.

- Free. No account, no signup, no cost.
- Open-sourced and MIT licensed. Take the code, change it, ship your own.
- No API keys. Nothing calls a paid service, and there's no backend.
- No ads, no affiliate links, no tracking scripts.
- Disclaimer: Provided as-is, with no warranty. Use at your own risk.

Anything an app remembers stays in your browser (local storage) or in the link you share.

## Nuts and Bolts

I wanted to build something from scratch starting with my **ideator skill/agents**. The challenge was to built a number of simple, fun apps, on a strict deadline. One app opens each day. Some apps have the cheerful, giving holiday theme and some that teach AI to the common mass.

The initial ask was: Turn "16 small free apps plus one blog post each" into a scheduled series: ideas with tech stacks, design, features, a blog format, then evaluation, plan and execution.

The ideator skill/agents helped with the following: (AI-driven)

- Brainstorm agent produced three idea lists (general, holiday, AI-adoption) with stack, effort and gift framing, plus a blog template under 1000 words
- Evaluator agent re-scored the idea three times as constraints changed and found the real risk: hours, not technology
- Planner agent turned estimates into a structured plan with time-boxes, MVP scopes and a cut ladder
- Generator agent generated the directive, skill and agents for building the apps

I decided and acted on the following things: (human-in-the-loop)

- Picked the good ideas worthy of the final cut
- Decided on the statuses per idea (Good to go / Later) and ranking
- Defined the design, tech stack, and operational constraints for the apps
- Defined the feature specs for each app
- Re-ran the evaluation after each code run
- Changed copy, icon, images, alignment, positioning and overall feel
- Manually QA'd the application before going live

## The 16 gifts

All of the gifts are linked from the [Gifting Apps Hub](https://playing-santa-hub.vercel.app/). It's a calendar, so locked boxes show their opening date. Go get them from the hub. It's free. Share the fun with your friends.

![All the gift apps](/img/playing-santa-intro-post-2.png)

1. **Wrap Calc**: How much paper a box needs, with a cutting diagram.
2. **Advent Calendar**: Doors with your own text, one share link.
3. **Gift Draw**: Names, exclusions, one link per person.
4. **Snow Globe**: Shake it, add a message, send it.
5. **Tag It**: Printable gift tags.
6. **Prompt Wrapping Station**: Build a clearer prompt in five steps.
7. **Santa's Sorting Office**: Swipe through task cards, get three ideas to explore.
8. **Card Studio**: Neutral, multi-holiday cards you can download or print.
9. **Gratitude Jar**: Save notes, draw one at random.
10. **Thank-You Notes**: Starting drafts for the notes you owe.
11. **Elf Workshop**: Step through how a team of agents splits up a job.
12. **12 Days of AI Habits**: Twelve habits to check off.
13. **Fresh Start Planner**: Turn a resolution into milestones.
14. **Safe to Share?**: Sort what you'd paste into an AI tool.
15. **Token Stocking**: Paste text, watch a stocking fill up.
16. **AI Adoption Roadmap**: Six questions, one template.

## How I'm building them

Two base templates: plain HTML, CSS and JavaScript for most, and a Next.js static export for the five heavier ones. Both share one design-token file, one page shell and one config.

I researched and came up with multiple fun gift app ideas, and picked the best ones that match the holiday giving mood and some that showcase AI adoption. The apps were built using Claude Code. I set the scope and guided through the feature set. All the source code is in GitHub public repos and deployed via Vercel. I kept the design simple and clean, and the look comes from the taste design skills, run once on the shared tokens instead of per app. All the apps are responsive to be used on mobile devices. The apps all include tests but I did the final QA testing.

Every post extracts ideas from my build log: the prompts, the hours, and what the AI got wrong. Yes, AI gets things wrong. Then, added my voice to the overall copy. That's the human-in-the-loop part.

## Go get the gifts

Some gift apps are already open now, and a new box opens each day. Open the [Gifting Apps Hub](https://playing-santa-hub.vercel.app/), pick a box, and pass it on to someone who'd use it. Share the fun!

**Every app has a story behind it.** I will share the build story for each app very soon. They will be posted to my [Explorations of Growth in Tech](https://rupakganguly.substack.com/) substack. Subscribe to get it free in your inbox.

> 🎁 Which gift would you send first?

If you have questions or feedback, please let me know in the comments below.
