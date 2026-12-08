# Online-only architecture with Supabase for MVP

- **Status**: accepted

We are building a mobile daily expense tracker with Flutter, Dart, and Supabase. For the MVP, the app operates online-only directly against Supabase (PostgreSQL + RLS), without a local SQLite database or offline-first sync engine.

## Considered Options

- **Online-only with Supabase**: direct reads/writes via `supabase_flutter`. Fast to build, zero conflict-resolution complexity, though requires network connectivity when logging an expense.
- **Offline-first with local SQLite + sync**: works without network (e.g., in classrooms or transit), but requires a local schema, write queue, and conflict resolution.

## Consequences

If offline capture proves critical after user testing, a local write queue or sync layer (e.g., Drift or PowerSync) will need to be introduced later.
