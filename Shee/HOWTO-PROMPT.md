
### 1. Ask in plain English

### 2. A tiny bit of context

### 3. Attash what good looks like.

### 4. 

### 9. PR review:

- **Sonnet 5.5** is the right default for resolving PR review comments. Most comments are well-scoped edits like renames, missing null checks, test additions and style fixes, and it handles those quickly and cheaply. It's also the model you're talking to now.

- **Haiku 5.5:** Purely mechanical feedback, such as nits, typos, formatting and comment wording, especially if you have many of them.

- **Opus 5.5:** Comments that ask for a refactor, touch concurrency, security or performance, or need changes across several files. Also use it when a reviewer's concern is vague and you have to work out what they mean.

- **Fable 5.2:** Rarely needed here. Consider it only for a hard architectural rework the reviewer requested.

---
**A practical workflow is** to run Sonnet over the whole batch first. Then rerun any comment it handled poorly, or that you suspect is subtle, on Opus.

Whatever model you use, give it the full PR diff along with the comment threads, so it doesn't fix a line in isolation. Run the tests afterward, and reply on each thread yourself so the reviewer can see what changed.