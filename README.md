# Expense Tracker REST API (with JWT Auth)

A professional REST API built with **Node.js, Express, MySQL, and Prisma ORM** for the Tanzanite Skills Academy technical assessment.

## 🚀 Features

- **JWT Authentication**: Secure Register/Login flow.
- **Data Isolation**: Users can only manage their own expenses.
- **Expense Management**: CRUD operations with category filtering.
- **Dockerized**: One-command setup for both API and Database.
- **Clean Architecture**: Controller-Service-Repository pattern.

## 🚦 Getting Started

### 1. Prerequisites
- Docker & Docker Compose
- Node.js (v18+)

### 2. Environment Setup
```bash
cp .env.example .env
# Open .env and set a random string for JWT_SECRET
```

### 3. Run with Docker (Recommended)
```bash
docker-compose up --build
```
This starts the MySQL database and the API. It will be available at `http://localhost:3000`.

### 4. Local Setup (Without Docker)
```bash
npm install
npx prisma migrate dev --name init
npm run dev
```

## 🛣 API Endpoints

### Authentication
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/register` | Create a new account |
| POST | `/api/auth/login` | Get JWT access token |

### Expenses (Requires Bearer Token)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/expenses` | List user's expenses |
| GET | `/api/expenses?category=Food` | Filter by category |
| POST | `/api/expenses` | Add new expense |
| DELETE | `/api/expenses/:id` | Remove an expense |

## 🧪 Testing
1. Import `bruno_collection.json` into the **Bruno API Client**.
2. Register a user, then login to get the `token`.
3. Add the token to the `Authorization` header as `Bearer <token>` for expense requests.
