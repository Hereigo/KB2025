
### 1. Howto:

- Ask in plain English
- A tiny bit of context
- Attash what good looks like. Few examples if possible.
- Setup edge-cases to define direction.
- **Tokens aren't words** but parts of words. Tokens are the unit of input, output, and cost.
- The **context window is a fixed** token budget that holds the whole request at once. - A long session running requires to trim or summarize history before each call.
- Sampling makes the **code generation non-deterministic**. The same prompt can give different answers - it produces a probability distribution over possible next tokens and then samples from it.
- Non-determinism is the primary consequence of sampling: identical inputs do not guarantee identical outputs.

### 2. Four Technics: System prompts, XML, few-shot, and output constraints

> #### If AI output is wrong - identify which of the four techniques is absent and add it.

- **Wrong format:** This is caused due to a missing output constraint. The prompt never specified what shape the result should take.
- **Wrong content or scope drift:** This is caused due to an underspecified system prompt; the behavioral contract was too vague to hold across conversations.
- **Correct task but hallucinated structure:** This happens when few-shot examples are needed. Claude cannot infer the exact structure from a description alone.
- **Good output on simple inputs but breaks on edge cases:** The prompt handles the happy path but has no constraint covering the variant the parser breaks on.

> #### XML tags mark where each example ends and begins, so Claude does not read the examples as part of the instruction.

```xml
System: "You are a support classifier. Classify each ticket into exactly one of: BILLING, TECHNICAL, ESCALATION. Return only the label. No other text."

<sample_input>My account shows two charges for April.</sample_input>
<ideal_output>BILLING</ideal_output>

<sample_input>The API keeps returning a 429 error.</sample_input>
<ideal_output>TECHNICAL</ideal_output>

User: <ticket>I was charged twice for the same month.</ticket>
```
### Good example:


**Input:**
```xml
<ticket>My API key stopped working after I rotated it last night. I have a production deployment that is failing. This needs to be fixed immediately.</ticket>
```
**Good Prompt:**
```
"You are a support ticket processor. Extract the key information from each ticket and return only a JSON object with exactly these three fields: category (one of: billing, technical, escalation), urgency (one of: low, medium, high, critical), and summary (a single sentence describing the issue). Return only the JSON object. No other text."
```

### 2. Models
(choosing model to work with PR):

- **Sonnet is the balanced default for most production workloads**. It is the right default for resolving PR review comments. Most comments are well-scoped edits like renames, missing null checks, test additions and style fixes, and it handles those quickly and cheaply. It's also the model you're talking to now.
- **Haiku is built for speed and cost efficiency on tasks that fit its capability envelope**. Purely mechanical feedback, such as nits, typos, formatting and comment wording, especially if you have many of them.
- **Opus handles demanding work above the Sonnet envelope**. Comments that ask for a refactor, touch concurrency, security or performance, or need changes across several files. Also use it when a reviewer's concern is vague and you have to work out what they mean.
- **Fable is the most capable tier, built for the most demanding reasoning, coding, and agentic work where maximum intelligence is the priority**. Rarely needed here. Consider it only for a hard architectural rework the reviewer requested.

---
- **A practical workflow is** to run Sonnet over the whole batch first. Then rerun any comment it handled poorly, or that you suspect is subtle, on Opus. Whatever model you use, give it the full PR diff along with the comment threads, so it doesn't fix a line in isolation. Run the tests afterward, and reply on each thread yourself so the reviewer can see what changed.

> Confirm the current model lineup and identifiers against platform.claude.com/docs at build time, since the Claude family is evolving.

### 3. Reasoning modes are a separate setting from model choice

- Whether the model reasons before answering is a separate decision you make per call. 
- Model choice picks the family member, while the reasoning mode is configured per request.
- A capable model with reasoning off is fast and direct, while a smaller model with reasoning on spends more tokens to think.

### 4. zero-shot, one-shot, multi-shot

- How many examples you provided to Model to show good results.
- They sit in the prompt and show the model the exact shape of the answer you want.

### 5. Claude is reached over an HTTP REST API

- You can call that endpoint directly with **any HTTP client**. 
- More commonly you use an **official SDK** (handles authentication, request construction, retries, response parsing).
- A **synchronous request** is the simplest pattern: you send the request and wait for the complete response to come back in one piece, then act on it. 
- When a response is long or a user is watching, **streaming** sends the response in pieces as the model generates it. 
- **Asynchronous patterns for high-volume work**. 
- The **Message Batches API** is a separate pattern for bulk offline workloads. You submit a large set of requests in one call, receive an identifier, and poll for completion. Batch jobs can take up to 24 hours to complete and run at a lower per-token cost in exchange for that latency. 
