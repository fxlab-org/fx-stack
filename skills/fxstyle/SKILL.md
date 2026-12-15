---
name: fxstyle
description: Blueprint and guidelines for building web applications (auth, user management, landing pages, UI, basic features and so on). Use when starting a web app or building one of these pieces, e.g. an admin page to manage users.
metadata:
  version: "1.0.0"
---

# fxstyle

Ask which platforms to use (email, file storage, hosting) before starting if the project doesn't make it clear.

## General considerations

- Zod for validation (backend and frontend).
- For transactional email use Resend.
- For file uploads use DigitalOcean Spaces.
- Dashboard and landing support light and dark themes.

## Auth

Auth is made of these pages:

- Login with email and password.
- Forgot password.
- Reset password.

## Dashboard

- A command palette to navigate between all pages.
- A profile page where the user can:
    - update their information
    - change the password
    - change the avatar (if the platform uploads files)

## CRUD pages

Every CRUD page in the dashboard has:

- A page with a table and a button that opens the "new" page, with:
    - search
    - filter by column
    - pagination
    - a copy icon next to each email that copies it to the clipboard
- A "new" page with a form; the same form is reused to edit.

## API

- Validate API endpoints with Zod.
- Follow REST design principles for the URLs.
