# LinguaPlay API

NestJS 12.7.3 · TypeORM · PostgreSQL · JWT · Swagger

## Run

```bash
docker compose up -d
cp .env.example .env
npm install
npm run start:dev
```

- API: http://localhost:3002/api/v1
- Docs: http://localhost:3002/docs
- Health: http://localhost:3002/api/v1/health

## Structure

```
src/
  main.ts                 global prefix, validation, CORS, Swagger
  app.module.ts           config, database, global JWT + roles guards
  auth/                   register, login, me (JWT)
  users/                  users + roles
  common/                 base entity, generic CRUD service, guards, decorators
  modules/                one folder per resource (entity, dto, service, controller)
```

## Conventions

- Every route needs a token unless it has `@Public()`. Restrict by role with `@Roles(Role.ADMIN)`.
- Resources with an owner (customer, student, user…) are scoped: non-admins only see and edit their own records.
- `synchronize` builds the tables automatically in development. Before production, switch it off and use TypeORM migrations.
- npm uses `legacy-peer-deps` (see `.npmrc`) because some Nest packages lag behind on peer ranges.
