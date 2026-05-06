# Digital Wallet — Ruby on Rails

A production-style digital wallet application with a **Ruby on Rails 7.1 API** backend, **PostgreSQL** database, and **React** frontend. Full Docker Compose setup included.

## Architecture

| Component | Technology | Port |
|-----------|------------|------|
| **Backend** | Ruby on Rails 7.1 (API mode) | `8080` |
| **Database** | PostgreSQL 16 | `5432` |
| **Frontend** | React 18 + Vite (Nginx) | `3000` |

## Features

- **User Management** — Create users, each auto-assigned a wallet
- **Wallet Operations** — View balances, deposit funds
- **Money Transfers** — Transfer between wallets with pessimistic locking (deadlock-safe ordered locking)
- **Idempotency** — Transfer requests support idempotency keys
- **Optimistic Concurrency** — Version-based concurrency control on wallets
- **Transaction History** — Full audit trail of deposits, transfers, and failures
- **Global Error Handling** — Consistent error responses via rescue_from in ApplicationController

## Quick Start (Docker Compose)

```bash
docker-compose up --build
```

Once running:
- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:8080
- **PostgreSQL**: `localhost:5432` (user: `wallet_user`, pass: `wallet_pass`)

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/users` | Create a new user (auto-creates wallet) |
| `GET` | `/users` | List all users |
| `GET` | `/users/{id}` | Get user by ID |
| `POST` | `/wallets` | Create a wallet |
| `GET` | `/wallets/{id}` | Get wallet by ID |
| `POST` | `/wallets/{id}/deposit?amount=100` | Deposit funds |
| `POST` | `/transfer` | Transfer between wallets |
| `GET` | `/transactions?limit=20` | Recent transactions |

## Project Structure

```
digital-wallet-rails/
├── docker-compose.yml
├── backend/
│   ├── app/
│   │   ├── controllers/       # API endpoints
│   │   ├── exceptions/        # Custom exception classes
│   │   ├── models/            # ActiveRecord models
│   │   └── services/          # Business logic
│   ├── config/
│   │   ├── routes.rb          # Route definitions
│   │   ├── database.yml       # Database configuration
│   │   └── puma.rb            # Puma server config
│   ├── db/
│   │   └── migrate/           # Database migrations
│   ├── Gemfile                # Ruby dependencies
│   └── Dockerfile
└── frontend/
    ├── src/                   # React components & API layer
    ├── nginx.conf             # Production proxy config
    └── Dockerfile
```

## Local Development (without Docker)

### Backend
```bash
cd backend
bundle install
rails db:create db:migrate
rails server -p 8080
```
Requires a PostgreSQL instance at `localhost:5432` with database `digital_wallet`.

### Frontend
```bash
cd frontend
npm install
npm run dev
```
Dev server runs at `http://localhost:3000` with API proxy to `http://localhost:8080`.


![Image](https://github.com/user-attachments/assets/92de5a33-7ef5-4145-a1d7-b7e7b86c3fc3)
