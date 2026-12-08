# Integer amounts in Malagasy Ariary (MGA)

- **Status**: accepted

All monetary amounts (**Dépense**, **Charge fixe**, **Budget**, **Reste à vivre**) are stored as integers (`int` in Dart, `bigint`/`integer` in PostgreSQL) representing Malagasy Ariary (`MGA`) with no decimal places and no multi-currency support.

## Considered Options

- **Integer MGA**: matches everyday Ariary usage in Madagascar (e.g. `500 Ar`, `2 500 Ar`) with zero rounding errors or currency conversion complexity.
- **Decimal / multi-currency (`numeric` + currency code)**: supports other currencies, but adds unnecessary UI and schema complexity for the target audience.

## Consequences

Supporting additional currencies or decimal currencies later will require migrating monetary columns and formatting logic across the app.
