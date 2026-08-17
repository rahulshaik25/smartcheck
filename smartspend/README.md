# SmartSpend — AI Expense Tracker

SmartSpend is a small full-stack portfolio project built with Flutter, Node.js, Express, MySQL, and Firebase Authentication. It helps a user log daily expenses, review monthly totals, and ask an AI-powered assistant for insights about spending patterns.

## Features

- Email/password authentication with Firebase
- Dashboard with month totals and recent expenses
- Add expense form with validation
- Expense history with category filter and delete action
- Monthly summary by category
- AI spending analysis endpoint using a backend service
- Clean REST API structure with Express and MySQL
- Basic backend unit tests for summary logic

## Architecture

### Flutter → Node.js / Express → MySQL

Flutter mobile app
↓
Node.js / Express API
↓
MySQL database

### Flutter → Firebase Authentication

Flutter mobile app
↓
Firebase Authentication

### Flutter → Node.js → AI API → Node.js → Flutter

Flutter mobile app
↓
Node.js / Express API
↓
AI API for insights
↓
Node.js returns summarized recommendations
↓
Flutter displays analysis

## Tech Stack

- Mobile: Flutter, Dart, Material UI
- Authentication: Firebase Authentication
- Backend: Node.js, Express.js
- Database: MySQL
- AI: backend API call to an external AI service
- HTTP client: Flutter `http` package
- Environment management: dotenv

## Folder Structure

```text
smartspend/
├── mobile/
│   └── Flutter project
│   ├── lib/
│   │   ├── models/
│   │   ├── screens/
│   │   ├── widgets/
│   │   ├── services/
│   │   ├── utils/
│   │   └── main.dart
│   └── ...
├── backend/
│   ├── controllers/
│   ├── routes/
│   ├── services/
│   ├── middleware/
│   ├── config/
│   ├── utils/
│   ├── server.js
│   ├── package.json
│   └── .env.example
├── database/
│   └── schema.sql
└── README.md
```

## How to install Flutter dependencies

1. Install Flutter SDK from the official Flutter website.
2. Confirm it works:

```bash
flutter --version
```

3. In the mobile folder, install dependencies:

```bash
cd smartspend/mobile
flutter pub get
```

## How to install backend dependencies

```bash
cd smartspend/backend
npm install
```

## How to configure Firebase

1. Create a Firebase project in the Firebase console.
2. Add an Android app and/or iOS app if you want native app support.
3. Enable Email/Password sign-in from Authentication → Sign-in method.
4. Download your Firebase configuration file and keep it in a secure local place.
5. For a simple demo, the Flutter app can use Firebase SDK configuration from the generated config values.
6. For the backend, use a Firebase Admin SDK service account if you want to verify tokens on the server.

Important:
- Never hardcode secrets in source code.
- Use environment variables or secure local config files.
- Do not store Firebase credentials in the Flutter app for AI access.

## How to configure MySQL

1. Install MySQL locally or use a MySQL container.
2. Create a database named `smartspend`.
3. Run the SQL script:

```bash
mysql -u root -p < database/schema.sql
```

4. Update the environment variables in the backend `.env` file.

## How to configure environment variables

Copy the example file and update the values:

```bash
cd smartspend/backend
cp .env.example .env
```

Then update:

- `PORT`
- `DB_HOST`
- `DB_PORT`
- `DB_USER`
- `DB_PASSWORD`
- `DB_NAME`
- `FIREBASE_PROJECT_ID`
- `FIREBASE_CLIENT_EMAIL`
- `FIREBASE_PRIVATE_KEY`
- `AI_API_URL`
- `AI_API_KEY`

## How to run the backend

```bash
cd smartspend/backend
npm install
npm run dev
```

Default port: `3000`

## How to run the Flutter application

```bash
cd smartspend/mobile
flutter pub get
flutter run
```

If you are using a device emulator or simulator, make sure it is running first.

## API endpoints

### Authenticated expense endpoints

- `POST /api/expenses` — create an expense
- `GET /api/expenses` — fetch expenses for the current user
- `DELETE /api/expenses/:id` — delete an expense
- `GET /api/summary` — fetch summary for the current user
- `POST /api/ai/analyze` — request AI-powered insights

### Response format

Success:

```json
{
  "success": true,
  "data": {}
}
```

Error:

```json
{
  "success": false,
  "message": "Invalid expense amount"
}
```

## How the AI feature works

The mobile app sends a request to:

```text
POST /api/ai/analyze
```

The backend:

1. Identifies the user from the Firebase token or authenticated session
2. Reads the current month spending data
3. Builds a short prompt for the AI API
4. Sends the summary to the AI service
5. Returns concise insights and recommendations

The API key is never exposed to Flutter.

## Testing instructions

```bash
cd smartspend/backend
npm test
```

This project includes basic tests for summary logic such as total calculation and category totals.

## Interview questions to prepare for

- How does the Flutter app communicate with the backend?
- How do you secure API keys and credentials?
- Why is the AI logic isolated in a backend service instead of the client app?
- What is the role of Firebase Authentication in this project?
- Why use MySQL with a simple `expenses` table?
- How do you validate input before inserting data into the database?
- What are the main layers of this project and how do they separate responsibilities?
- How would you extend the project if you needed more categories or reporting?

## Notes

This is intentionally a small, interview-friendly project designed to be easy to explain and extend incrementally.
