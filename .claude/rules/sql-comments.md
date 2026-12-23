---
paths:
  - "**/*.sql"
---

# Comments in SQL files

- Always inside `/* */`, never `--` or `{# #}`.
- Written in English.
- Header with the developer responsible and the date of the change, then the content.
- The developer is the output of `git config user.name`; the date is the day of the change, as `YYYY-MM-DD`.
- When a comment changes, update the author and the date.
- Comment to explain why an unusual rule exists, not what the code already says.

## DO

```sql
    /*
    Author: Damodara Barbosa
    Date: 2026-12-23
    Some records come without id: in those cases the name is part of the key
    */
    , ranked_source as (
```

## DON'T

```sql
    -- Some records come without id        (line comment, no author, no date)

    /* Parte dos registros vem sem id */   (not in English, no author, no date)

    /*
    Author: Damodara Barbosa
    Date: 2026-12-23
    Removes duplicates                      (repeats what the code says)
    */
```
