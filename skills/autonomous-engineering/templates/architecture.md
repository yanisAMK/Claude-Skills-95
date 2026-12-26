# Architecture: <task title>

Last updated: <date>

## Summary

<the solution in a few sentences>

## Fit with the existing system

<patterns, components and libraries reused, with `path:line`; anything new and why it is justified>

## Components

| Component | Responsibility | New / modified | Location |
|---|---|---|---|

## Data model

<entities, fields, relationships, migrations, rollback>

## API contracts

### <METHOD> <path>

- Auth / permission:
- Request:
- Response:
- Errors (status, shape):

## Frontend changes

<screens, components, state, calls made>

## Backend changes

<services, controllers, jobs>

## External integrations

<service, authentication, limits, failure behaviour; or "none">

## Security controls

<authentication, authorization, validation, data protection, secrets>

## Failure handling

| Failure | Behaviour | Recovery |
|---|---|---|

## Performance considerations

<expected load, queries, caching; or "none">

## Backwards compatibility and migration

<what existing behaviour is preserved; migration and rollback steps>

## Alternatives considered

| Option | Why not |
|---|---|
