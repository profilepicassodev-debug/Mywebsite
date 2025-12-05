# TheXL Gym Management System

A comprehensive gym management solution with Flutter mobile app, Next.js admin panel, and FastAPI backend.

## 🏗️ Architecture

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│   Flutter App   │     │   Admin Panel   │     │    Backend      │
│   (Mobile/Web)  │────▶│    (Next.js)    │────▶│   (FastAPI)     │
└─────────────────┘     └─────────────────┘     └────────┬────────┘
                                                         │
                                                         ▼
                                                ┌─────────────────┐
                                                │    Supabase     │
                                                │  (PostgreSQL +  │
                                                │    Storage)     │
                                                └─────────────────┘
```

## 📁 Project Structure

```
thexl_gym_app/
├── admin-panel/          # Next.js admin dashboard
│   ├── src/
│   │   ├── app/          # Next.js app router pages
│   │   ├── components/   # Reusable UI components
│   │   ├── lib/          # Utilities and helpers
│   │   └── services/     # API service layer
│   └── package.json
│
├── backend/              # FastAPI REST API
│   ├── app/
│   │   ├── routers/      # API endpoints
│   │   ├── services/     # Business logic
│   │   └── models/       # Pydantic schemas
│   ├── scripts/          # Database seed scripts
│   ├── setup.py          # Initial setup script
│   └── requirements.txt
│
├── lib/                  # Flutter app source
│   ├── core/             # Core utilities, themes, widgets
│   └── features/         # Feature modules
│       ├── auth/
│       ├── dashboard/
│       ├── members/
│       ├── booking/
│       └── ...
│
├── android/              # Android platform files
├── ios/                  # iOS platform files
├── web/                  # Web platform files
└── assets/               # Images, fonts, etc.
```

## 🚀 Quick Start

### Prerequisites

- **Flutter** 3.x+
- **Node.js** 18+
- **Python** 3.11+
- **Supabase** account (free tier works)

### 1. Clone & Setup

```bash
git clone <repository-url>
cd thexl_gym_app
```

### 2. Setup Supabase

1. Create a project at [supabase.com](https://supabase.com)
2. Go to SQL Editor and run `backend/supabase_schema.sql`
3. Create a storage bucket named `uploads` (set to public)
4. Copy your project URL and anon key from Settings → API

### 3. Backend Setup

```bash
cd backend

# Create virtual environment
python -m venv venv
venv\Scripts\activate  # Windows
# source venv/bin/activate  # Mac/Linux

# Install dependencies
pip install -r requirements.txt

# Create .env file
cp .env.example .env
# Edit .env with your Supabase credentials:
# SUPABASE_URL=https://your-project.supabase.co
# SUPABASE_ANON_KEY=your-anon-key
# ALLOW_ORIGINS=http://localhost:3000

# Run initial setup (creates locations + superadmin)
python setup.py

# Start development server
uvicorn app.main:app --reload --port 8080
```

### 4. Admin Panel Setup

```bash
cd admin-panel

# Install dependencies
npm install

# Create .env.local file
cp .env.example .env.local
# Edit with:
# NEXT_PUBLIC_API_URL=http://localhost:8080
# NEXTAUTH_SECRET=your-random-secret
# NEXTAUTH_URL=http://localhost:3000

# Start development server
npm run dev
```

### 5. Flutter App Setup

```bash
# From project root
flutter pub get
flutter run
```

## 🔐 Default Credentials

After running `python setup.py`:

| Role | Email | Password |
|------|-------|----------|
| Superadmin | superadmin@thexlgym.com | superadmin123 |

## 🌐 Deployment

### Backend (Vercel)

```bash
cd backend
npx vercel

# Set environment variables in Vercel dashboard:
# - SUPABASE_URL
# - SUPABASE_ANON_KEY
# - ALLOW_ORIGINS (your admin panel URL)
```

### Admin Panel (Vercel)

```bash
cd admin-panel
npx vercel

# Set environment variables in Vercel dashboard:
# - NEXT_PUBLIC_API_URL (your backend URL)
# - NEXTAUTH_SECRET
# - NEXTAUTH_URL
```

### Flutter App

```bash
# Android APK
flutter build apk --release

# iOS (requires Mac)
flutter build ios --release

# Web
flutter build web --release
```

## 📱 Features

### Mobile App (Flutter)
- Member registration & management
- Attendance tracking with QR codes
- Booking system (PT, classes, massage)
- Diet plans & nutrition tracking
- Push notifications
- Multi-location support

### Admin Panel (Next.js)
- Dashboard with analytics
- Member management
- Staff management
- Financial reports
- Enquiry tracking
- Cafe & merchandise management

### Backend API (FastAPI)
- JWT authentication
- Role-based access control
- Multi-location isolation
- RESTful API endpoints
- Supabase integration

## 🔧 API Endpoints

Base URL: `http://localhost:8080` (dev) or your Vercel URL

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/auth/login` | User login |
| POST | `/auth/refresh` | Refresh token |
| GET | `/members` | List members |
| POST | `/members` | Create member |
| GET | `/bookings` | List bookings |
| POST | `/registrations` | Register new member |
| GET | `/reports/dashboard` | Dashboard stats |

Full API docs available at `/docs` (Swagger UI)

## 🗄️ Database Schema

Key tables in Supabase:

- `users` - Staff and admin accounts
- `members` - Gym members
- `locations` - Gym branches
- `attendance` - Check-in/out records
- `bookings` - Service bookings
- `payments` - Payment records
- `enquiries` - Sales leads
- `notifications` - Push notifications

See `backend/supabase_schema.sql` for complete schema.

## 🔒 Environment Variables

### Backend (.env)
```env
SUPABASE_URL=https://xxx.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key  # Optional
ALLOW_ORIGINS=http://localhost:3000,https://your-app.vercel.app
ENVIRONMENT=development
```

### Admin Panel (.env.local)
```env
NEXT_PUBLIC_API_URL=http://localhost:8080
NEXTAUTH_SECRET=your-secret-key
NEXTAUTH_URL=http://localhost:3000
```

## 🏢 Multi-Location Support

The system supports multiple gym locations:

1. **Superadmin** - Access to all locations
2. **Location Staff** - Access only to assigned location
3. **Data Isolation** - Members, bookings, etc. are filtered by location

## 📞 Support

For issues or questions:
- Create a GitHub issue
- Email: support@thexlgym.com

## 📄 License

Proprietary - All rights reserved.
