# MedTrack — Hospital OPD & Patient Queue Management

A React + Node.js + Supabase PostgreSQL DBMS project. The database is the centre of the application: relational tables, primary/foreign keys, constraints, indexes, views, PL/pgSQL functions and triggers.

## Stack
- Frontend: React 18 + Vite + Lucide icons
- Backend: Node.js + Express (small REST API)
- Database: Supabase PostgreSQL
- Data access: `@supabase/supabase-js` from the server only

## Features
- Dashboard with patient, doctor, upcoming appointment and waiting queue counts
- Doctor directory, departments and add-doctor form
- Patient registration and patient table
- Appointment booking with patient/doctor/date/time/reason
- PostgreSQL trigger automatically creates a queue token after appointment insert
- Appointment status updates synchronise the queue and write to `audit_log`
- Live queue and doctor-wise daily summary view
- Database constraints prevent invalid fees, invalid references, duplicate patient phone numbers and overlapping doctor slots

## Setup (one-time)

### 1. Create the Supabase database
1. Open your Supabase project.
2. Go to **SQL Editor → New query**.
3. Open `supabase/schema.sql`, copy all SQL and run it.
4. In **Project Settings → API**, copy the Project URL and `service_role` key. Never put the service-role key in React or commit it to GitHub.

### 2. Configure the Node API
```bash
cd server
copy .env.example .env
```
On macOS/Linux use `cp .env.example .env`. Edit `server/.env`:
```env
PORT=5000
SUPABASE_URL=https://YOUR_PROJECT.supabase.co
SUPABASE_SERVICE_ROLE_KEY=YOUR_SERVICE_ROLE_KEY
```

### 3. Configure the React app
From the project root:
```bash
cd client
copy .env.example .env
```
Edit only if your API runs on a different address:
```env
VITE_API_URL=http://localhost:5000/api
```

### 4. Install and run
Open a terminal in the project root:
```bash
npm install
npm install --prefix server
npm install --prefix client
npm run dev
```
- React app: http://localhost:5173
- Node API: http://localhost:5000/api/health

If `concurrently` is not installed, run two terminals:
```bash
cd server && npm install && npm run dev
```
```bash
cd client && npm install && npm run dev
```

## Database tables (12)
| Table | Purpose |
|---|---|
| departments | Department master data |
| doctors | Doctors and department FK |
| patients | Patient demographics/contact |
| appointments | Patient-doctor booking and status |
| queue_tokens | Auto-generated OPD token per doctor/date |
| consultations | Diagnosis and visit notes |
| prescriptions | Prescription header |
| medicines | Medicine master data |
| prescription_items | Prescription-to-medicine junction table |
| bills | Appointment billing |
| payments | Payment transactions |
| audit_log | Appointment status change history |

## Important database objects
- `create_queue_token()` + `trg_create_queue_token`: assigns token automatically after appointment insert.
- `sync_appointment_status()` + `trg_sync_appointment_status`: syncs queue status and writes audit history.
- `refresh_bill_status()` + `trg_refresh_bill_status`: recalculates bill state after payment changes.
- Views: `appointment_details`, `live_queue`, `doctor_daily_summary`.
- Indexes: appointment date, patient, doctor/date, queue date/status, bill payment lookup.

## Demo flow for viva
1. Open Doctors and show seeded doctor records joined with Departments.
2. Open Patients and show seeded patient records.
3. Click **Add Appointment**, select a patient and doctor, choose a date/time, then book.
4. Open **Live Queue**. The token appears without entering a token manually — it came from the PostgreSQL trigger.
5. In Appointments, change status to **In consultation** or **Completed**. Live Queue follows the status and `audit_log` stores the change.
6. In Supabase Table Editor, show the 12 tables, their foreign keys, and views under Database → Views.

## Security note
This is an academic demonstration, not a production medical-record system. The Node server uses the Supabase service-role key and currently exposes demo CRUD endpoints without authentication. Do not deploy it publicly or enter real patient/medical data. For production, add authentication, role-based authorization, RLS policy design, audit controls and privacy/compliance review.

## ER model and demo SQL queries
- ER diagram: `docs/ER_Model.md` (Mermaid ER diagram and relationship summary).
- Additional viva/demo queries: `supabase/queries.sql`.
- Full table creation, constraints, functions, triggers, indexes, views and sample seed data: `supabase/schema.sql`.
