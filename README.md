# Expense Tracker REST API (with JWT Auth)

## 🚀 Features
- **JWT Authentication**: Secure Register/Login flow.
- **Relational Categories**: Dedicated table for categories linked to users.
- **Data Isolation**: Users manage their own expenses and categories.
- **Dockerized**: One-command setup for API and MySQL.

## 🛣 API Endpoints

### Categories (Requires Bearer Token)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/categories` | List user's categories |
| POST | `/api/categories` | Create a new category |
| DELETE | `/api/categories/:id` | Remove a category |

### Expenses (Requires Bearer Token)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/expenses` | List user's expenses |
| GET | `/api/expenses?categoryId=1` | Filter by category ID |
| POST | `/api/expenses` | Add new expense (requires `categoryId`) |
| DELETE | `/api/expenses/:id` | Remove an expense |

## 🧪 Testing Flow
1. **Register/Login** to get your token.
2. **Create a Category** first (e.g., "Food"). Note the `id`.
3. **Create an Expense** using the `categoryId` from the previous step.
4. **List Expenses** to see the category details automatically included.
