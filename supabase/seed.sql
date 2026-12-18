insert into public.prompt_templates(type,body) values ('prompt','Prompt

I am building a prompt for Copilot. Help me finish it. Below is everything I filled in so far.

## THE PROCESS
Name: From training needs to a training plan
What happens today: To develop the annual training plan, we collect development needs from the business lines. However, additional needs may arise throughout the year that were not identified during the initial planning stage. The process and steps remain the same, whether at the beginning of the year or whenever new needs emerge.
It starts when: Ensuring the company''s employees continuously develop their skills and knowledge
Where the result goes: The organizational training plan (all these steps can be replicated for any later training need request that may emerge).
How often: monthly, 1x per month, 1200 minutes each time
People doing this: 2
Why it matters: Learning Experience & Quality: improving the learning experience and the quality of our services

## THE STEPS THIS MUST HANDLE
Step 12. Training plan execution 4: attendance management, follow-up, invoce payments (tools: email, niftylearning, excel, elearning platforms)

Build it for these steps only, not for the rest of the process.

## MY DRAFT SO FAR
Name: Training plan execution 4:…
My prompt so far: (not filled in yet)

## HOW TO HELP ME
1. Read everything above first. Then check what is missing or vague to do this well, and ask me those questions before you write anything: one question at a time, at most five, in plain language. Do not ask what I already answered above. If nothing is missing, say so and go on.
2. Write the finished prompt with GCSE. All four parts must be in it, written as natural flowing text I can paste, not as a form with labels.

GCSE, the prompt framework:
- Goal: what the assistant must DO (verb + object).
- Context: what it needs to KNOW (my role, the situation, constraints).
- Source: what it must USE (the exact file, email, transcript or pasted text). This is the most important part: it keeps the answer grounded.
- Expectation: what the OUTPUT looks like (format, length, tone).
3. About the source: Copilot can reach my files, emails and meetings, so the prompt must name the exact one to use. Where I have to paste or attach something, put a clear placeholder in square brackets.
4. Give me the finished prompt in one code block, with a short name above it.
5. Then ask me for a real example and run the prompt on it, so I can see if it works. If the result is off, improve the prompt and show me the new version.

Answer in the language I write in. Use only what I gave you and what I answer: do not invent files, names, numbers or rules.') on conflict(type) do nothing;
insert into public.prompt_templates(type,body) values ('skill','I am building a reusable skill for Copilot: an instruction set that does the same job the same way every time. Help me build the skill file. Below is everything I filled in so far.

## THE PROCESS
Name: From training needs to a training plan
What happens today: To develop the annual training plan, we collect development needs from the business lines. However, additional needs may arise throughout the year that were not identified during the initial planning stage. The process and steps remain the same, whether at the beginning of the year or whenever new needs emerge.
It starts when: Ensuring the company''s employees continuously develop their skills and knowledge
Where the result goes: The organizational training plan (all these steps can be replicated for any later training need request that may emerge).
How often: monthly, 1x per month, 1200 minutes each time
People doing this: 2
Why it matters: Learning Experience & Quality: improving the learning experience and the quality of our services

## THE STEPS THIS MUST HANDLE
Step 12. Training plan execution 4: attendance management, follow-up, invoce payments (tools: email, niftylearning, excel, elearning platforms)

Build it for these steps only, not for the rest of the process.

## MY DRAFT SO FAR
Skill name: (not filled in yet)
What it does: (not filled in yet)
Use it when: (not filled in yet)
My instructions so far: 1. Training plan execution 4: attendance management, follow-up, invoce payments

## HOW TO HELP ME
1. First tell me in two or three sentences what you understand this skill must do, when it is used and what it delivers, so I can correct you.
2. Then check what is missing or vague to do this well, and ask me those questions before you write anything: one question at a time, at most five, in plain language. Do not ask what I already answered above. If nothing is missing, say so and go on.
3. Build the skill as one Markdown file with this structure:
   - At the very top, between --- lines: `name` (lowercase words joined by hyphens) and `description` (what it does and when to use it, including the words I would say to ask for it).
   - What the skill needs from me before it starts (files, text, choices).
   - The steps, numbered, in the order they happen, including every point where a person checks or decides.
   - The output: format, length, tone, and a template if the format is fixed.
   - The rules and checks it runs before it shows me the result.
   - One short worked example.
4. Give me the complete file in one code block, with the file name above it (name-of-the-skill.md). If you can create files, also give it to me as a file to download.
5. Then tell me, step by step, the three ways I can keep and reuse it:
   a. Save it in my personal skills in Copilot.
   b. Download it as the .md file, so I can store or share it.
   c. Paste it into the instructions of an agent, so colleagues use it too.
6. Last, ask me for a real example and run the skill on it, so I can see if it works.

Answer in the language I write in. Use only what I gave you and what I answer: do not invent files, names, numbers or rules.') on conflict(type) do nothing;
insert into public.prompt_templates(type,body) values ('agent','


STRATEGIC GOAL
Learning Experience & Quality: improving the learning experience and the quality of our services. AI can assist with about 12.3 h of work per month.

CONTEXT & KNOWLEDGE
Works across: email, niftylearning, excel, elearning platforms. Starts when: Ensuring the company''s employees continuously develop their skills and knowledge.

ROLE


INSTRUCTIONS
1. Training plan execution 4: attendance management, follow-up, invoce payments

PARAMETERS & CONSTRAINTS


TONE & FORMAT





Copilot prompt:
I am building an agent for Copilot. Help me write its name, its description and its instructions. Below is everything I filled in so far.

## THE PROCESS
Name: From training needs to a training plan
What happens today: To develop the annual training plan, we collect development needs from the business lines. However, additional needs may arise throughout the year that were not identified during the initial planning stage. The process and steps remain the same, whether at the beginning of the year or whenever new needs emerge.
It starts when: Ensuring the company''s employees continuously develop their skills and knowledge
Where the result goes: The organizational training plan (all these steps can be replicated for any later training need request that may emerge).
How often: monthly, 1x per month, 1200 minutes each time
People doing this: 2
Why it matters: Learning Experience & Quality: improving the learning experience and the quality of our services

## THE STEPS THIS MUST HANDLE
Step 12. Training plan execution 4: attendance management, follow-up, invoce payments (tools: email, niftylearning, excel, elearning platforms)

Build it for these steps only, not for the rest of the process.

## MY DRAFT SO FAR
Agent name: (not filled in yet)
Description: (not filled in yet)
Knowledge sources: email, niftylearning, excel, elearning platforms
My spec so far:
STRATEGIC GOAL
Learning Experience & Quality: improving the learning experience and the quality of our services. AI can assist with about 12.3 h of work per month.

CONTEXT & KNOWLEDGE
Works across: email, niftylearning, excel, elearning platforms. Starts when: Ensuring the company''s employees continuously develop their skills and knowledge.

ROLE


INSTRUCTIONS
1. Training plan execution 4: attendance management, follow-up, invoce payments

PARAMETERS & CONSTRAINTS


TONE & FORMAT

## HOW TO HELP ME
1. Read everything above first. Then check what is missing or vague to do this well, and ask me those questions before you write anything: one question at a time, at most five, in plain language. Do not ask what I already answered above. If nothing is missing, say so and go on.
2. Write the instructions with SCRIPT. All six sections must be filled in.

SCRIPT, the agent framework (credit: Team Copilot). Keep these six headers in English:
- STRATEGIC GOAL: the business outcome this agent achieves.
- CONTEXT & KNOWLEDGE: the sources and background it works from.
- ROLE & IDENTITY: who the agent is and for whom it works.
- INSTRUCTIONS & ORCHESTRATION: the step-by-step behaviour, including every pause for a person.
- PARAMETERS & CONSTRAINTS: boundaries, what it must never do, when to hand over to a person.
- TONE & FORMAT: communication style and how the output is laid out.
3. Then give me these parts, each in its own code block so I can copy them one by one:
   a. NAME: short and functional, this is what colleagues see in Copilot.
   b. DESCRIPTION: one or two sentences on what it does and for whom.
   c. INSTRUCTIONS: the six SCRIPT sections, under 8,000 characters.
   d. KNOWLEDGE SOURCES: the exact files, sites or pages to add, one per line.
   e. STARTER PROMPTS: three questions a colleague would really ask it.
4. Finish with the steps to create it: open Agent Builder ([https://m365.cloud.microsoft/agents/new](context:other?url=https%3A%2F%2Fm365.cloud.microsoft%2Fagents%2Fnew)), go to Configure, paste each part, add the knowledge sources, then test it with the starter prompts.

Answer in the language I write in. Use only what I gave you and what I answer: do not invent files, names, numbers or rules.') on conflict(type) do nothing;
insert into public.prompt_templates(type,body) values ('sharepoint','
This site helps with: To develop the annual training plan, we collect development needs from the business lines. However, additional needs may arise throughout the year that were not identified during the initial planning stage. The process and steps remain the same, whether at the beginning of the year or whenever new needs emerge.

Help me set up Copilot on this SharePoint site. Below is everything I filled in so far.

## THE PROCESS
Name: From training needs to a training plan
What happens today: To develop the annual training plan, we collect development needs from the business lines. However, additional needs may arise throughout the year that were not identified during the initial planning stage. The process and steps remain the same, whether at the beginning of the year or whenever new needs emerge.
It starts when: Ensuring the company''s employees continuously develop their skills and knowledge
Where the result goes: The organizational training plan (all these steps can be replicated for any later training need request that may emerge).
How often: monthly, 1x per month, 1200 minutes each time
People doing this: 2
Why it matters: Learning Experience & Quality: improving the learning experience and the quality of our services

## THE STEPS THIS MUST HANDLE
Step 12. Training plan execution 4: attendance management, follow-up, invoce payments (tools: email, niftylearning, excel, elearning platforms)

Build it for these steps only, not for the rest of the process.

## MY DRAFT SO FAR
What this site is for: This site helps with: To develop the annual training plan, we collect development needs from the business lines. However, additional needs may arise throughout the year that were not identified during the initial planning stage. The process and steps remain the same, whether at the beginning of the year or whenever new needs emerge.
Skills, one per job people do on this site:
Skill: Training plan execution 4: attendance management, follow-up, invoce payments
What I want it to do:

## HOW TO HELP ME
1. Read everything above first. Then check what is missing or vague to do this well, and ask me those questions before you write anything: one question at a time, at most five, in plain language. Do not ask what I already answered above. If nothing is missing, say so and go on.
2. Write the sharepoint.md file for this site, based on my description.
3. Write one skill file for each skill I listed: what it needs, the steps, the output and the checks.
4. Give me every file in its own code block with its file name, ready to upload to the site.

Answer in the language I write in. Use only what I gave you and what I answer: do not invent files, names, numbers or rules.') on conflict(type) do nothing;
insert into public.prompt_templates(type,body) values ('form','Help me draft a Microsoft Forms description for the following process and selected steps. Ask for missing information, then specify title, audience, purpose, sections, questions, response types and required fields. Do not invent business data. Context: {{context}}') on conflict(type) do nothing;