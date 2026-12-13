# Practices 6–8: Normalization, Functional Dependencies, and Relational Algebra

Run `docker compose up --build` to start PostgreSQL 16, apply schema migrations and sample data, execute relational algebra SQL queries, and regenerate the RelaX group dataset (`practica6-8/relax/grupo.txt`).

## AI Assistance Disclosure
Parts of the documentation drafting, SQL templates, and script scaffolding were created with assistance from generative AI and verified against PostgreSQL 16 and RelaX outputs.

## Repository Layout
- `practica6-8/normalizacion.md`: Informal guidelines, functional dependencies (F), attribute closures, minimal cover, normal forms, and denormalization/migration exercise.
- `practica6-8/almacen-y-formas-normales.md`: Dimensional warehouse normal forms and denormalization trade-offs for the Sismos project.
- `practica6-8/algebra.md`: Relational algebra expressions, RelaX trees/results, equivalent SQL queries, and Sismos query analysis.
- `practica6-8/migraciones/`: Numbered SQL migration scripts built on Practices 4–5.
- `practica6-8/relax/`: Automated exporter (`exportar-grupo.*`) and generated `grupo.txt` (10–30 rows per table).
- `practica6-8/consultas/`: Executable SQL scripts for the algebra queries.
- `practica6-8/integrantes/`: Individual student deliverables.
- `practica6-8/evidencias/`: Screenshots and execution logs.
