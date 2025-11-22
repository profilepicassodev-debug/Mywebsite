# TheXL Gym - Admin Panel (Next.js)

A comprehensive web-based admin panel for TheXL Gym management system with role-based authentication and dashboards.

## Features

### Authentication
- ✅ **Role-Based Login** - No role selector, admin assigns roles
- ✅ **Firebase Authentication** - Secure authentication with custom claims
- ✅ **Auto-Redirect** - Users redirected to role-specific dashboards

### Role-Based Dashboards
1. **Admin** - Full system control, staff management, analytics
2. **Front Desk** - Enquiries, registrations, member check-in
3. **Trainer** - PT sessions, member progress, schedules
4. **Nutritionist** - Diet plans, BC counselling, appointments
5. **Cafe** - Menu management, orders, stock
6. **Accountant** - Financial reports, expenses, payroll
7. **PT Manager** - Massage bookings, therapist management
8. **Maintenance** - Facility management, vendor contacts

## Tech Stack

- **Framework**: Next.js 14 (App Router)
- **Language**: TypeScript
- **Styling**: Tailwind CSS
- **State Management**: Zustand
- **Data Fetching**: TanStack Query (React Query)
- **Forms**: React Hook Form + Zod
- **Auth**: Firebase Authentication
- **Database**: Firebase Firestore (via Python backend)
- **Icons**: Lucide React

## Installation

### Prerequisites
- Node.js 18+ 
- npm or yarn
- Firebase project with Authentication enabled
- Python backend running (see `/backend`)

### Setup

1. **Install dependencies**:
```bash
cd admin-panel
npm install
```

2. **Configure environment variables**:
```bash
cp .env.example .env
```

Edit `.env` with your Firebase credentials:
```env
NEXT_PUBLIC_API_URL=http://localhost:8080
NEXT_PUBLIC_FIREBASE_API_KEY=your_api_key
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=your_project.firebaseapp.com
NEXT_PUBLIC_FIREBASE_PROJECT_ID=your_project_id
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=your_project.appspot.com
NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=your_sender_id
NEXT_PUBLIC_FIREBASE_APP_ID=your_app_id
```

3. **Run development server**:
```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000)

4. **Build for production**:
```bash
npm run build
npm start
```

## Project Structure

```
admin-panel/
├── src/
│   ├── app/                    # Next.js App Router pages
│   │   ├── login/             # Login page
│   │   ├── admin/             # Admin dashboard & pages
│   │   ├── front-desk/        # Front desk pages
│   │   ├── trainer/           # Trainer pages
│   │   ├── nutritionist/      # Nutritionist pages
│   │   ├── cafe/              # Cafe pages
│   │   ├── accountant/        # Accountant pages
│   │   ├── pt-manager/        # PT Manager pages
│   │   ├── maintenance/       # Maintenance pages
│   │   └── layout.tsx         # Root layout
│   ├── components/            # Reusable components
│   │   ├── ui/               # UI components
│   │   ├── layout/           # Layout components
│   │   └── providers.tsx     # App providers
│   ├── lib/                   # Utility functions
│   │   ├── firebase.ts       # Firebase config
│   │   └── api.ts            # API client
│   ├── store/                 # Zustand stores
│   │   └── auth-store.ts     # Auth state
│   └── types/                 # TypeScript types
├── public/                    # Static assets
├── package.json
├── tsconfig.json
├── tailwind.config.ts
└── next.config.js
```

## Admin Features

### Staff Management
- Add staff members with email and role
- Assign roles: front_desk, trainer, nutritionist, cafe, accountant, pt_manager, maintenance
- Set custom claims in Firebase Auth
- Manage staff permissions

### Role Assignment Process

1. Admin creates user in Firebase Authentication
2. Admin assigns role via custom claims:
```typescript
// Example: Setting custom claims
await admin.auth().setCustomUserClaims(uid, { role: 'trainer' })
```

3. User logs in with email/password
4. System reads role from ID token claims
5. User redirected to role-specific dashboard

## Backend Integration

The admin panel connects to the Python FastAPI backend at `NEXT_PUBLIC_API_URL`.

### API Endpoints Used
- `/members` - Member management
- `/bookings` - Service bookings
- `/attendance` - Attendance tracking
- `/enquiries` - Lead management
- `/nutrition` - Nutrition plans
- `/cafe` - Cafe operations
- `/accountant` - Financial data
- `/pt_manager` - PT management
- `/maintenance` - Facility management
- `/back_office` - Back office operations

## New Features Implemented

### Back Office Module
- Thumb attendance integration
- Daily follow-up system
- Swimming task management
- Birthday/Anniversary tracking

### Enhanced Cafe Module
- Menu management with visibility control
- Staff attendance tracking
- Stock management and checkout
- Monthly audit reports

### Enhanced Nutrition Module
- Nutritionist profile with shift timings
- BC counselling sessions
- Nutrition plan approvals
- Appointment scheduling
- Supplement stock and sales
- Member follow-ups (2x/week)

### Accountant Module
- PT session tracking
- Staff attendance reports
- Gym stock and equipment
- Expense management
- Cash handover tracking
- Monthly cash book

### PT Manager Module
- Massage therapist management
- Appointment slot booking
- QR code scanner
- Feedback collection
- Stock requisition

### Maintenance Module
- Vendor management
- Maintenance reports
- Equipment checklist

## Development Guidelines

### Adding New Pages

1. Create page in appropriate role directory:
```typescript
// src/app/admin/new-feature/page.tsx
export default function NewFeaturePage() {
  return <div>New Feature</div>
}
```

2. Add navigation link in dashboard
3. Protect route with role check

### Creating API Calls

```typescript
import api from '@/lib/api'

// GET request
const { data } = await api.get('/endpoint')

// POST request
const { data } = await api.post('/endpoint', payload)
```

### Using React Query

```typescript
import { useQuery, useMutation } from '@tanstack/react-query'

// Fetch data
const { data, isLoading } = useQuery({
  queryKey: ['members'],
  queryFn: () => api.get('/members').then(res => res.data)
})

// Mutate data
const mutation = useMutation({
  mutationFn: (newMember) => api.post('/members', newMember),
  onSuccess: () => {
    queryClient.invalidateQueries({ queryKey: ['members'] })
  }
})
```

## Deployment

### Vercel (Recommended)

1. Push code to GitHub
2. Import project in Vercel
3. Add environment variables
4. Deploy

### Docker

```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build
EXPOSE 3000
CMD ["npm", "start"]
```

## Security

- ✅ Firebase Authentication with ID tokens
- ✅ Role-based access control (RBAC)
- ✅ API requests include auth tokens
- ✅ Environment variables for sensitive data
- ✅ HTTPS in production

## Browser Support

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

## Contributing

1. Create feature branch
2. Make changes
3. Test thoroughly
4. Submit pull request

## License

Proprietary - TheXL Gym

## Support

Contact: admin@thexlgym.com
