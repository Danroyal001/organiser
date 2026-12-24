# Dartvel

These are the working rules for `organiser`. The block below is written by `dartvel dev` and matched to the Dartvel version you have installed; text outside it is yours and is never touched.

<!-- dartvel:begin agents -->
<!-- Written by `dartvel dev`, matched to Dartvel 3.50.11.
     Edits inside this block are replaced; text outside it is kept. -->

## Dartvel 3.50.11

- Application code imports the generated `dartvel_client/dartvel_client.dart`
  barrel, never a generated sibling file directly.
- Data models are the only way data is written: `Order(...).save()`,
  `order.delete()`, `Order.find(...)`. Never a record insert, a table name, or
  a SQL string.
- Routes are typed: the generated `DVRoutes` member, never a path written out
  as a string.
- `@DVModel` inputs are private and start with `_`; application code uses the
  generated public API.
- One generator: `dartvel routes`, which `dartvel build` and `dartvel dev` run
  for you. No `build_runner`, no `build.yaml`.
- Native integrations are FFI/ffigen or JNI/jnigen. No `MethodChannel`.
- Application-facing Dart uses primary constructors and dot shorthands.

## Where to read more

Run `dartvel docs` to build this project's own reference from its routes, data models, backend functions and jobs.
<!-- dartvel:end agents -->
