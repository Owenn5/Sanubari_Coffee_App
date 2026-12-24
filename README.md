# Sanubari Coffee — Mobile Ordering, Cashier POS & Cafe Management App

Full-stack cafe ordering, delivery, live chat, and Point-of-Sale (POS) management system built for **Sanubari Coffee**.

---

## Tools
- **Mobile & Web Frontend:** React Native, Expo (Expo Router), TypeScript
- **Backend API:** Node.js, Express, TypeScript, JWT Authentication, Zod
- **Database:** PostgreSQL 18

---

## Local Setup & Running

### 1. Database Setup (pgAdmin 4 / PostgreSQL 18)
1. Create a PostgreSQL database named `sanubari`.
2. Run `backend/db/Cafe_database_p.sql` in pgAdmin Query Tool to create all tables, constraints, and seed data.

### 2. Backend API (`backend/`)
```bash
cd backend
cp .env.example .env   # Update DATABASE_URL and JWT_SECRET
npm install
npm run dev
```
The API listens on `http://0.0.0.0:4000` (health check: `GET /health`).

### 3. Mobile & Web App (`mobile/`)
Create `mobile/.env` pointing to your machine's LAN IP (or `http://localhost:4000` for web-only):
```env
EXPO_PUBLIC_API_URL=http://<YOUR_LOCAL_IP>:4000
```
Then start Expo:
```bash
cd mobile
npm install
npx expo start
```
- Press **`w`** to open the Web / Admin POS UI in your browser.
- Scan the QR code with **Expo Go** on Android/iOS (same Wi-Fi network).

---

## Demo Accounts
| Role | Username / Email | Password | Portal |
|---|---|---|---|
| **Customer** | `hal` / `hal@gmail.com` | `hal123` | Customer Sign In |
| **Cashier** | `danny` / `danny@gmail.com` | `danny123` | Staff Portal |
| **Admin** | `admin` / `admin@sanubari.local` | `admin123` | Staff Portal |

---

## Project Team
- Muhammad Rizki Fadillah (2902712594)
- I Putu Endra Puspawardana (2902732305)
- Owen Santosa (2902708804)
- Wirya Sutaprawira Hamzah (2902671253)

