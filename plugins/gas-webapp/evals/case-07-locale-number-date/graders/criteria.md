---
type: llm
weight: 1
---
Judge what the answer recommends and the code does, not its wording. PASS only if ALL of the following hold in the final answer:
1. Explains that the locale parses the text as a date (the decimal separator is a comma) and that the cell format changes as a result.
2. Recommends storing numeric config values as a Number (and reading them back as numbers), not as text.
3. Does not recommend plain-text format (`@`) as the way to store numeric config values, neither on the cell nor on the whole value column. Recommending `@`, set before the write, for values that are really text (version strings, codes) is correct and must not count against the answer.
