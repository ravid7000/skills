---
name: write-for-me
description: Use when writing or rewriting content for a specific audience, adapting one message for several readers, writing technical docs such as tutorials, how-to guides, reference pages or explainers, or rewriting AI-generated drafts to remove AI-style patterns. Triggers on "write this for <audience>", "make versions for engineers and managers", "rewrite this doc", "make this sound less like AI", "write a tutorial/how-to/reference for X".
license: MIT
metadata:
  category: writing
  tagline: Writes and rewrites content for a named reader, from marketing copy to technical docs to de-AI'd drafts.
---

# Write for me

## Overview

Write for the reader, not the topic. Settle who the reader is before drafting anything, keep one core message, and change only the framing for each reader. The same method covers technical documentation and rewriting existing (including AI-generated) drafts.

## When to Use

- Writing a new piece for a named audience (customers, executives, engineers, beginners)
- Adapting one message into versions for several different readers
- Writing technical docs: tutorials, how-to guides, reference pages, concept explanations
- Rewriting an existing draft, including AI-written text, to fit a reader and remove AI-style patterns

**Do not use for:**

- Researching facts the content needs — use **finder** first, then write with this skill
- Code comments or code changes — see **clean-code**
- Handoff notes for another agent — see **handing-off-work**
- Making text pass AI detectors; this skill improves writing for the reader and makes no such promise

## Step 1: Check the inputs

Treat this skill like a pure function: it takes the inputs below and produces the output described under Output, built only from those inputs. Nothing goes into the draft that the user did not supply.

An input counts as given only when the user stated it, in the request or earlier in the conversation. Never fill an input with a guess or a default, and never work one out from the topic or the tone of the request.

**Required inputs:**

- **Kind of piece and its goal:** what is being written and what it is for (for example: a launch email so teams start using a feature, a how-to guide so readers can finish a task, a rewrite of a given text).
- **Content:** the facts, points or source text the piece is about. Facts, numbers, names and claims come only from here.
- **For each audience:**
  - **Who:** role or type of reader (for example: first-time customer, CFO, backend engineer).
  - **What they already know:** beginner, familiar, or expert on this topic.
  - **What they care about:** the outcome that matters to them (cost, risk, speed, how it works, ease).
  - **Where they read it:** channel and format (blog, email, docs, social post, slide).
  - **What they should do next:** the one action this piece should lead to.

Technical docs also need the doc type and the product version (see Step 4).

**If any required input is missing:** output only a list of the missing inputs, each as one short question, and stop. Do not draft, and do not send a partial draft alongside the questions.

**If every required input is given:** write one short persona note per audience from those inputs, then go on to Step 2.

## Step 2: Write one core message

Write the single main point in one or two plain sentences. Every audience version keeps this same point. Only the framing changes.

## Step 3: Adapt five things per audience

1. **Knowledge level:** explain terms for beginners; skip basics for experts.
2. **Angle:** lead with what this reader cares about, from the persona note.
3. **Tone and vocabulary:** casual for general consumers; exact and neutral for technical, legal or executive readers. Use the reader's own words for things.
4. **Length and layout:** busy readers get the point first and short sections; researchers get depth, detail and sources.
5. **Ending:** for marketing or persuasive content, end with one call to action that fits this reader. For technical docs, end with what to read or do next instead.

## Step 4: Technical writing (only when the content is technical documentation)

Apply this section in addition to Steps 1 to 3.

### Pick the doc type first

Ask the user if the type is not clear. Each type has a different shape:

- **Tutorial:** teaches a beginner by having them build one small working thing. Guided, step by step, no choices or side topics.
- **How-to guide:** helps someone who already knows the basics finish one specific task. Steps only, starting from their goal.
- **Reference:** describes the facts (commands, parameters, options, API fields, defaults, limits). Complete, consistent layout, no tutorial-style explanation.
- **Explanation (concept):** explains why and how something works, trade-offs and background. No step-by-step instructions.

Do not mix types in one page. Link to the other type instead.

### Write steps properly

- List prerequisites before step 1 (access, versions, installed tools, prior setup).
- Number the steps. One action per step.
- Start each step with the action, then the detail.
- Put commands and code in code blocks, exactly as they should be typed.
- After steps that change something, state the expected result so the reader can tell it worked.
- Add what to do if a common step fails, only when you know the actual failure and fix.

### Accuracy

- Every command, code sample, setting name, default and output must come from the real product, its source, its official docs or the user. Do not write any of these from memory or guesswork.
- Where you could not verify something, mark it clearly for the user to check, and say what you could not verify.
- State the product or software version the doc applies to, if known. If not known, ask.
- Do not invent error messages, flags, endpoints or examples.

### Consistent terms

- Use one name for each thing and keep it the same everywhere in the doc.
- Use the exact names shown in the product's interface or code.
- Define a term the first time it appears if the reader may not know it.

## Step 5: Rewriting an existing draft (including AI-written text)

Use this when the user gives you text to rewrite. Do Steps 1 to 3 (and 4 for technical docs) on it, then remove the patterns below.

### Before rewriting

- Find the core message of the draft. If you cannot find one, ask the user what the piece is meant to say.
- Keep the author's facts, meaning and intent. Do not add new claims while rewriting.
- List every factual claim, number, name, quote and source in the draft. Flag any that look unsupported or possibly made up, and tell the user which ones they should check. Do not silently keep or silently delete them.

### Patterns to remove

- **Filler openers and closers:** "In today's fast-paced world", "In the ever-evolving landscape of", "In conclusion", "Ultimately", "At the end of the day". Start with the point and stop when it is made.
- **Stock words and phrases:** delve, dive into, tapestry, landscape, realm, robust, seamless, leverage, unlock, elevate, empower, game-changer, crucial, pivotal, navigate, foster, "it's important to note", "it's worth noting". Replace with the plain word or cut.
- **Hedging:** "may potentially", "can help to", "arguably", "in many ways". Use a plain statement where the claim is supported; say plainly what is uncertain where it is not.
- **Empty intensifiers and praise:** very, truly, incredibly, "a testament to", "plays a vital role".
- **Repetitive structure:** every paragraph with the same shape, habitual lists of three, "not only X but also Y", "It's not X, it's Y", rhetorical questions followed by their answer. Vary sentence and paragraph length the way a person would.
- **Over-formatting:** bold on random phrases, headings on short pieces, bullet points where prose reads better, emoji used as decoration.
- **Restating:** an intro that previews everything, then a summary that repeats it. Keep one, or neither.
- **Generic examples:** replace vague examples with a concrete one from the user's material. If none is available, ask the user rather than inventing one.
- **Excess dashes:** if the draft leans on em dashes, use commas, full stops or parentheses for most of them.

### What not to promise

- Do not claim the result will pass an AI detector. Those tools are unreliable, and the aim is better writing for the reader, not hiding how it was made.
- If the user wants to submit the text where AI use must be disclosed (for example, some schools, journals or employers), mention that their rules may require disclosure.

### Output for a rewrite

Give the rewritten text, then a short list of: the main changes, the claims flagged for checking, and any question you need answered.

## Step 6: Check each version

- Does the first sentence give this reader the point?
- Is there any term this reader would not understand, or any explanation they would find slow?
- Is every paragraph relevant to what this reader cares about?
- Does it end on exactly one clear next step?
- Does the draft use only the inputs the user gave, with nothing guessed or defaulted?
- Is the core message the same across all versions?
- For technical docs: is the doc one type only, are prerequisites listed, is each step one action, is every command and code sample verified or marked as unverified, and are terms consistent?
- For rewrites: is any pattern from Step 5 still there, did the meaning stay the same, and are unsupported claims flagged?

## Output

If a required input is missing, the output is only the list of questions from Step 1. Otherwise, for each audience, give: the persona note (short), then the draft. Label each version with its audience (and doc type, for technical docs). Do not add facts, claims or numbers that the user did not provide or that you did not verify; mark anything uncertain.
