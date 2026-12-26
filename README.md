# Santa SQL Pipeline 🎅
## Workflow

```mermaid
flowchart LR
    A["Raw Wish Lists\n(with duplicates)"] --> B["Data Cleaning\nDISTINCT"]
    C["Behavior Log\n(nice scores)"] --> D["Classify Kids\nCASE WHEN"]
    E["Addresses\n(missing rows)"] --> F["Match Data\nJOIN / LEFT JOIN"]
    B --> F
    D --> F
    F --> G["Count by City\nGROUP BY"]
    F --> H["Inventory Check\nDashboard Alert"]
    H --> I["Fix Data\nUPDATE & INSERT IGNORE"]
```

A beginner MySQL Workbench project practicing core SQL concepts:
- **Data cleaning:** `DISTINCT`
- **Classification:** `CASE WHEN`
- **Combining tables:** `JOIN` / `LEFT JOIN`
- **Summaries:** `GROUP BY`, `COUNT`, `SUM`, `AVG`
- **Updating & fixing data:** `UPDATE`, `INSERT IGNORE`
- **Personal reflection:** `my_2027_goals` query

## Files
- `santa_pipeline.sql` — Creates `santa_db`, sample data, and runs all 5 analytics steps + 2027 goals query
- `fix_santa_inventory.sql` — Adds the missing address and restocks bicycles to clear the shortage alert
- `my_2027_goals.sql` — Customizes your 2027 goals and finds the #1 postponed skill
- `sql_practice.sql` — 5 beginner practice queries (`WHERE`, `ORDER BY`, `COUNT`, `SUM`, `AVG`)
