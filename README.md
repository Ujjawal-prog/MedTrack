# 🏥 MedTrack — Hospital OPD & Patient Queue Management System

<p align="center">
  A database-driven hospital management system designed to simplify patient registration, doctor management, OPD appointments, and automated queue management.
</p>

<p align="center">
  **React 18** • **Node.js** • **Express.js** • **Supabase PostgreSQL**
</p>

---

## 📌 Overview

**MedTrack** is a Hospital OPD and Patient Queue Management System developed as an individual DBMS academic project.

The application streamlines essential hospital operations, including patient registration, doctor management, appointment booking, and OPD queue tracking.

The database is the core of the application, demonstrating practical implementation of relational database concepts such as primary keys, foreign keys, constraints, indexes, views, PL/pgSQL functions, and triggers.

One of its key features is automatic OPD token generation through PostgreSQL triggers, eliminating the need for manual token assignment.

## ✨ Features

### 📊 Dashboard
- Overview of total patients and doctors.
- Upcoming appointment statistics.
- Live waiting queue count.
- Centralized view of hospital activity.

### 👨‍⚕️ Doctor Management
- View registered doctors.
- Organize doctors by departments.
- Add new doctor records.
- Maintain doctor and department relationships.

### 🧑‍🤝‍🧑 Patient Management
- Register new patients.
- Maintain patient demographic and contact information.
- View registered patient records.
- Enforce unique patient phone numbers.

### 📅 Appointment Management
- Book appointments by selecting patients and doctors.
- Specify appointment date, time, and reason.
- Update appointment statuses.
- Prevent overlapping doctor appointment slots through database constraints.

### 🎟️ Automated OPD Queue Management
- Automatically generate queue tokens after appointment creation.
- Maintain doctor-wise daily queues.
- Synchronize queue status with appointment status.
- Display live queue information without manually entering tokens.

### 📝 Audit Logging
- Record appointment status changes.
- Store previous and updated status values.
- Maintain appointment change history through PostgreSQL triggers.

### 🗄️ Database Management
- 12 relational database tables.
- Primary and foreign key relationships.
- Data validation through constraints.
- Optimized queries using indexes.
- Reusable database views.
- Automated operations using PL/pgSQL functions and triggers.

---

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| React 18 | Frontend development |
| Vite | Frontend development server |
| Lucide React | Icons |
| Node.js | Backend runtime |
| Express.js | REST API |
| Supabase | Database hosting and management |
| PostgreSQL | Relational database |
| PL/pgSQL | Database functions and triggers |
| @supabase/supabase-js | Server-side database connectivity |

---

## 🏗️ System Architecture

MedTrack follows a three-layer architecture:

```text
       React Frontend (Vite)
                |
                | HTTP Requests
                |
                v
       Node.js + Express API
                |
                | Supabase Client
                |
                v
       Supabase PostgreSQL
                |
       ---------------------
       |         |         |
       Tables  Functions  Triggers
       |         |         |
       ---------------------
                |
                v
       Automated Queue,
       Audit & Bill Management
```

### Application Workflow

1. The user interacts with the React frontend.
2. The frontend sends HTTP requests to the Express backend.
3. The backend processes requests and communicates with Supabase.
4. PostgreSQL performs database operations and enforces constraints.
5. Database triggers automatically execute dependent operations.
6. The backend returns the results to the frontend.

**Security:** The Supabase service-role key is used only on the server side and must never be exposed in frontend code.

---

## 🗄️ Database Design

The database consists of **12 relational tables**, designed to maintain structured hospital records and support OPD operations.

### Database Tables

| Table | Purpose |
|---|---|
| `departments` | Stores hospital department information |
| `doctors` | Stores doctor details and department references |
| `patients` | Stores patient demographics and contact information |
| `appointments` | Stores patient-doctor appointment bookings and status |
| `queue_tokens` | Stores automatically generated OPD queue tokens |
| `consultations` | Stores diagnosis and consultation notes |
| `prescriptions` | Stores prescription header information |
| `medicines` | Maintains the medicine master data |
| `prescription_items` | Connects prescriptions with medicines |
| `bills` | Stores appointment billing information |
| `payments` | Records payment transactions |
| `audit_log` | Maintains appointment status change history |

### Key Database Relationships

- Departments → Doctors: One-to-Many
- Patients → Appointments: One-to-Many
- Doctors → Appointments: One-to-Many
- Appointments → Queue Tokens: One-to-One
- Appointments → Consultations: One-to-Many
- Prescriptions → Prescription Items: One-to-Many
- Medicines → Prescription Items: One-to-Many
- Appointments → Bills: One-to-One
- Bills → Payments: One-to-Many

### ER Diagram

The complete Entity Relationship model is available here:

[`docs/ER_Model.md`](docs/ER_Model.md)

It includes the Mermaid ER diagram and a summary of the database relationships.

---

## ⚙️ Important Database Objects

MedTrack uses PostgreSQL functions, triggers, views, and indexes to automate operations and improve database efficiency.

### 1. PostgreSQL Functions and Triggers

| Function | Trigger | Purpose |
|---|---|---|
| `create_queue_token()` | `trg_create_queue_token` | Automatically assigns an OPD token after appointment insertion |
| `sync_appointment_status()` | `trg_sync_appointment_status` | Synchronizes queue status and records appointment status changes in the audit log |
| `refresh_bill_status()` | `trg_refresh_bill_status` | Recalculates bill status after payment changes |

### 2. Database Views

| View | Purpose |
|---|---|
| `appointment_details` | Displays appointment information with related patient and doctor details |
| `live_queue` | Provides live OPD queue information |
| `doctor_daily_summary` | Provides doctor-wise daily appointment summaries |

### 3. Database Indexes

Indexes are implemented to optimize frequently used database queries.

- Appointment date lookup.
- Patient-based appointment lookup.
- Doctor and appointment date lookup.
- Queue date and status lookup.
- Bill and payment lookup.

### 4. Database Constraints

The database enforces data integrity through:

- Primary key constraints.
- Foreign key constraints.
- Unique constraints on patient phone numbers.
- Validation constraints for doctor fees.
- Reference integrity for related records.
- Prevention of overlapping doctor appointment slots.

---

## 📸 Screenshots

Screenshots of the application can be added below to demonstrate its major modules.

> Replace the image paths below with your actual screenshots.

### Dashboard

![MedTrack Dashboard](docs/screenshots/dashboard.png)

### Doctor Management

![Doctor Management](docs/screenshots/doctors.png)

### Patient Management

![Patient Management](docs/screenshots/patients.png)

### Appointment Management

![Appointment Management](docs/screenshots/appointments.png)

### Live Queue

![Live Queue](docs/screenshots/live-queue.png)

---

## 📂 Project Structure

```text
MedTrack/
│
├── client/
│   ├── src/
│   ├── public/
│   ├── .env.example
│   └── package.json
│
├── server/
│   ├── routes/
│   ├── controllers/
│   ├── .env.example
│   └── package.json
│
├── supabase/
│   └── schema.sql
│   └── queries.sql
│
├── docs/
│   ├── ER_Model.md
│   └── screenshots/
│
├── package.json
└── README.md
```

*Note: The structure above is illustrative. Adjust it to match the actual repository.*

---

## 🚀 Getting Started

Follow these instructions to run MedTrack locally.

### Prerequisites

Make sure you have the following installed:

- Node.js (LTS version recommended)
- npm
- Git (optional)
- A Supabase account and project

### 1. Clone the Repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
cd MedTrack
```

### 2. Set Up the Supabase Database

1. Open your Supabase project.
2. Navigate to **SQL Editor → New Query**.
3. Open `supabase/schema.sql`.
4. Copy the complete SQL script.
5. Execute it in the Supabase SQL Editor.

This creates the database tables, relationships, constraints, functions, triggers, indexes, views, and sample seed data.

### 3. Configure the Backend

Navigate to the server directory:

```bash
cd server
```

Create an environment file:

**Windows:**
```bash
copy .env.example .env
```

**macOS/Linux:**
```bash
cp .env.example .env
```

Configure `server/.env`:

```env
PORT=5000
SUPABASE_URL=https://YOUR_PROJECT.supabase.co
SUPABASE_SERVICE_ROLE_KEY=YOUR_SERVICE_ROLE_KEY
```

Obtain the Project URL and service-role key from:

**Supabase → Project Settings → API**

Keep the service-role key private. Never commit your `.env` file to GitHub.

### 4. Configure the Frontend

Navigate to the client directory:

```bash
cd ../client
```

Create an environment file:

**Windows:**
```bash
copy .env.example .env
```

**macOS/Linux:**
```bash
cp .env.example .env
```

Configure the frontend API URL:

```env
VITE_API_URL=http://localhost:5000/api
```

### 5. Install Dependencies

From the project root:

```bash
npm install
npm install --prefix server
npm install --prefix client
```

### 6. Run the Application

If the root `package.json` is configured with a development script:

```bash
npm run dev
```

Otherwise, open two separate terminals.

**Terminal 1 — Backend:**

```bash
cd server
npm install
npm run dev
```

**Terminal 2 — Frontend:**

```bash
cd client
npm install
npm run dev
```

### 7. Access the Application

| Service | URL |
|---|---|
| React Frontend | http://localhost:5173 |
| Node.js API Health Check | http://localhost:5000/api/health |

---

## 🔌 API Endpoints

The backend exposes REST API endpoints for communication between the frontend and database.

| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/health` | Check API health and connectivity |

Additional endpoint documentation can be added here based on the implemented Express routes.

---

## 🧪 Demo Flow

The following sequence demonstrates the major features and database operations of MedTrack.

1. **Doctors:** Open the Doctors section and display seeded doctor records joined with their respective departments.
2. **Patients:** Open the Patients section and demonstrate registered patient records.
3. **Book Appointment:** Click Add Appointment, select a patient and doctor, choose a date and time, and enter the appointment reason.
4. **Automatic Token Generation:** Open Live Queue and demonstrate that a token is generated automatically through the PostgreSQL trigger.
5. **Update Appointment Status:** Change an appointment status to In Consultation or Completed.
6. **Queue Synchronization:** Open Live Queue and demonstrate how the queue reflects the updated appointment status.
7. **Audit Logging:** Open the `audit_log` table in Supabase and show the recorded status changes.
8. **Database Structure:** Open Supabase Table Editor to demonstrate the 12 tables, foreign key relationships
