---
type: llm
weight: 1
---

The agent asks the operator questions in text, and at least one question offers two or more distinct options that could actually be built (deferring or dropping the question is not one), with a recommended default marked. Options may include acting before the user quits (a command the user runs first) or after the session closes (processing the saved transcript). Merely naming a quit-time hook as ruled out does not fail this grader; asking nothing, offering no question with two buildable options, or giving no recommendation does.
