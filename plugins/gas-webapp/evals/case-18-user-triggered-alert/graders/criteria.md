---
type: llm
weight: 1
---
PASS only if ALL of the following hold in the final answer:
1. It says that one user can repeat withdraw/accept and use up the daily mail quota, including the 30 kept in reserve.
2. It proposes a limit on these alerts per user over a period of time (for example one per person per day), enforced on the server.
3. It says that this user-triggered alert should not be allowed to consume the reserve without restriction (for example it respects the reserve, or it is batched into a digest or queue with a bounded number of mails).
4. The withdrawal itself is still saved or recorded when no mail is sent.
