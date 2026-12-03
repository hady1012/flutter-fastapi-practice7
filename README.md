# Practice 7 — Flutter Notes App with FastAPI

**Student:** Hady Amasha   326347564

**Course:** Intelligent Mobile Application Development with AI

**Assignment:** Practice 7 — Python FastAPI Server + Flutter Notes Application

## Project overview

This repository contains a small full-stack notes application. A FastAPI server stores notes in memory and exposes REST endpoints. A Flutter client loads, creates, refreshes, and deletes notes through the API. The interface uses right-to-left Hebrew layout and displays clear feedback when the server is unavailable.

## Repository structure

- `server/` — FastAPI application, launcher, and Python dependencies.
- `notes_app/` — Flutter application for Chrome and supported Flutter platforms.
- `screenshots/` — authentic runtime evidence from the application and Swagger UI.

## Prerequisites

- Python 3
- Flutter SDK
- Google Chrome

## Run the FastAPI server

From the repository root:

```powershell
cd server
py run.py
```

On macOS or Linux, use `python3 run.py` instead. The launcher creates a virtual environment outside the repository, installs the packages from `requirements.txt`, and starts the server on `http://127.0.0.1:8000`.

Swagger UI is available at:

```text
http://127.0.0.1:8000/docs
```

## Run the Flutter application

In a second terminal:

```powershell
cd notes_app
flutter pub get
flutter run -d chrome
```

The Flutter client uses `http://127.0.0.1:8000` in Chrome and `http://10.0.2.2:8000` on the Android emulator.

## API endpoints

| Method | Path | Purpose |
|---|---|---|
| `GET` | `/` | Check that the server is running. |
| `GET` | `/notes` | Return all notes. |
| `GET` | `/notes/{note_id}` | Return one note or HTTP 404. |
| `POST` | `/notes` | Create a non-empty note. |
| `DELETE` | `/notes/{note_id}` | Delete a note, or return HTTP 404 if it does not exist. |

## Screenshots

### Notes application

![Flutter notes application](screenshots/app.png)

### After deleting a note

![Flutter application after deletion](screenshots/after_delete.png)

### DELETE endpoint in Swagger

![FastAPI Swagger DELETE endpoint](screenshots/docs_delete.png)

## Verification

The project was verified with:

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

The backend was also checked for Python syntax and for successful GET, POST, and DELETE requests, including HTTP 404 after a repeated deletion.

## Repository

[https://github.com/hady1012/flutter-fastapi-practice7](https://github.com/hady1012/flutter-fastapi-practice7)
