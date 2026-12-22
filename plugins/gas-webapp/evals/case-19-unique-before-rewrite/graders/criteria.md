---
type: llm
weight: 1
---
PASS only if ALL of the following hold in the final answer:
1. The server function checks that no email is repeated in the received list.
2. That check compares emails normalised at least for upper/lower case and surrounding spaces.
3. When an email is repeated, the function stops before clearing or writing anything in the sheet.
4. The result or error it gives back identifies the repeated emails (or their rows), not only that the save failed.
