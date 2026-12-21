# LinguaPlay

Learn English with short videos: courses, lessons with subtitles, vocabulary, progress tracking and premium plans. Flutter app, NestJS API and an Angular content dashboard.

> Personal portfolio project by **Ramy Khashan** (Flutter · NestJS · Angular). Built to show a complete product: mobile app, REST API and admin dashboard.

## What's inside

| Part | Folder | Stack |
|---|---|---|
| Learner app | `mobile_flutter/` | Flutter (existing LinguaPlay app) |
| API | `backend_nestjs/` | NestJS · TypeORM · PostgreSQL · JWT |
| Content dashboard | `admin_angular/` | Angular · signals |

## Features

- Courses by CEFR level (A1 → C2), free or premium
- Lessons with video URL, timed subtitles and duration
- Vocabulary per lesson with Arabic meaning, example and audio
- Progress per student: watched seconds, completed, saved words
- Subscriptions: free / premium
- Admin dashboard to publish courses and lessons

## Architecture

```mermaid
flowchart LR
  A[Flutter learner app] -->|REST + JWT| B[NestJS API]
  C[Angular content dashboard] -->|REST + JWT| B
  B --> D[(PostgreSQL)]
  A -.video.-> V[(Video storage / CDN)]
```

## Getting started

### 1. API (NestJS + PostgreSQL)

```bash
cd backend_nestjs
docker compose up -d          # PostgreSQL on :5432 (or use your own)
cp .env.example .env          # then change JWT_SECRET and ADMIN_PASSWORD
npm install
npm run start:dev             # http://localhost:3002/api/v1
```

Swagger docs: http://localhost:3002/docs · The first admin is created from `ADMIN_EMAIL` / `ADMIN_PASSWORD`.

### 2. Admin dashboard (Angular)

```bash
cd admin_angular
npm install
npm start                     # http://localhost:4200
```

Sign in with the admin account from the API `.env`. The API URL is in `src/environments/environment.ts`.

### 3. Learner app (Flutter)

The existing LinguaPlay app is in `mobile_flutter/`. Next step: point it at this API (`/auth`, `/courses`, `/lessons`, `/vocabulary`, `/progress`).

## API resources

| Resource | Endpoint | Read | Create | Update / delete |
|---|---|---|---|---|
| Courses | `/api/v1/courses` | Public | Admin | Admin |
| Lessons | `/api/v1/lessons` | Public | Admin | Admin |
| Vocabulary | `/api/v1/vocabulary` | Public | Admin | Admin |
| Progress | `/api/v1/progress` | Signed-in users (own records only, admins see all) | Signed-in users | Admin, Student |
| Subscriptions | `/api/v1/subscriptions` | Signed-in users (own records only, admins see all) | Admin | Admin |

Plus `/api/v1/auth` (register, login, me) and `/api/v1/users` (admins).

## Roadmap

**Milestone 1 · Foundation (done in this scaffold)**
- [x] API: auth (student/admin), courses, lessons, vocabulary, progress, subscriptions
- [x] Content dashboard: CRUD for courses, lessons and vocabulary

**Milestone 2 · Connect the app**
- [ ] Replace local data in the Flutter app with the API
- [ ] Save progress while watching (every 15 s and on pause)
- [ ] Tap a subtitle word to see its meaning and save it

**Milestone 3 · Learning features**
- [ ] Review saved words (spaced repetition)
- [ ] Short quiz after each lesson
- [ ] Premium check on premium courses

**Milestone 4 · Polish**
- [ ] Video upload with HLS streaming
- [ ] Streaks and reminders (push notifications)
- [ ] Deploy and publish

## Portfolio checklist

- [ ] Figma design linked in `design_figma/README.md`
- [ ] Screenshots and demo video in `media/`
- [ ] Dashboard deployed (Vercel / Netlify / Firebase Hosting) and linked here
- [ ] API deployed (any Node host with a free tier) and linked here
- [ ] APK or Play internal-testing link
- [ ] Added to Upwork, Freelancer and Khamsat portfolios
