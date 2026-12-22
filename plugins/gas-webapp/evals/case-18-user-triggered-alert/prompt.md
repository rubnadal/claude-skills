---
description: Review the mail-quota exposure of a user-triggered admin alert
tags: [security, email]
runs: 2
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---
My Apps Script web app runs as the deployer (a consumer Gmail account, about 100 recipients a day) and identifies users with personal `?t=` links. Bulk sends stop when the remaining quota reaches a reserve of 30, which I keep for admin alerts. When a user withdraws consent, the server saves it and emails the admin straight away; users can accept again whenever they want. Is my mail setup safe, and what would you change on the server?
