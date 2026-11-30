-- MedTrack | Supabase PostgreSQL schema
-- Run this entire file in Supabase Dashboard > SQL Editor > New query.
create extension if not exists pgcrypto;

create table if not exists public.departments (
  id uuid primary key default gen_random_uuid(),
  name varchar(100) not null unique,
  description text,
  created_at timestamptz not null default now()
);
create table if not exists public.doctors (
  id uuid primary key default gen_random_uuid(),
  department_id uuid not null references public.departments(id) on update cascade on delete restrict,
  full_name varchar(120) not null,
  specialization varchar(120) not null,
  phone varchar(20) unique,
  email varchar(160) unique,
  experience_years integer not null default 0 check (experience_years >= 0),
  consultation_fee numeric(10,2) not null default 0 check (consultation_fee >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.patients (
  id uuid primary key default gen_random_uuid(),
  full_name varchar(120) not null,
  phone varchar(20) not null unique,
  email varchar(160),
  gender varchar(20) check (gender in ('Male','Female','Other') or gender is null),
  date_of_birth date,
  blood_group varchar(5) check (blood_group in ('A+','A-','B+','B-','AB+','AB-','O+','O-') or blood_group is null),
  created_at timestamptz not null default now()
);
create table if not exists public.appointments (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id) on update cascade on delete restrict,
  doctor_id uuid not null references public.doctors(id) on update cascade on delete restrict,
  appointment_date date not null,
  appointment_time time not null,
  reason text,
  status varchar(24) not null default 'scheduled' check (status in ('scheduled','confirmed','in_consultation','completed','cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint uq_doctor_slot unique(doctor_id, appointment_date, appointment_time)
);
create table if not exists public.queue_tokens (
  id uuid primary key default gen_random_uuid(),
  appointment_id uuid not null unique references public.appointments(id) on delete cascade,
  doctor_id uuid not null references public.doctors(id) on delete restrict,
  appointment_date date not null,
  token_number integer not null check (token_number > 0),
  status varchar(24) not null default 'waiting' check (status in ('waiting','in_consultation','completed','cancelled')),
  created_at timestamptz not null default now(),
  unique(doctor_id, appointment_date, token_number)
);
create table if not exists public.consultations (
  id uuid primary key default gen_random_uuid(),
  appointment_id uuid not null unique references public.appointments(id) on delete restrict,
  diagnosis text not null,
  notes text,
  follow_up_date date,
  created_at timestamptz not null default now()
);
create table if not exists public.prescriptions (
  id uuid primary key default gen_random_uuid(),
  consultation_id uuid not null unique references public.consultations(id) on delete cascade,
  prescribed_on date not null default current_date,
  instructions text,
  created_at timestamptz not null default now()
);
create table if not exists public.medicines (
  id uuid primary key default gen_random_uuid(),
  name varchar(140) not null unique,
  strength varchar(60),
  form varchar(60),
  created_at timestamptz not null default now()
);
create table if not exists public.prescription_items (
  id uuid primary key default gen_random_uuid(),
  prescription_id uuid not null references public.prescriptions(id) on delete cascade,
  medicine_id uuid not null references public.medicines(id) on delete restrict,
  dosage varchar(80) not null,
  frequency varchar(80) not null,
  duration_days integer check (duration_days > 0),
  instructions text,
  unique(prescription_id, medicine_id)
);
create table if not exists public.bills (
  id uuid primary key default gen_random_uuid(),
  appointment_id uuid not null unique references public.appointments(id) on delete restrict,
  total_amount numeric(10,2) not null check (total_amount >= 0),
  status varchar(20) not null default 'unpaid' check (status in ('unpaid','partially_paid','paid')),
  created_at timestamptz not null default now()
);
create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  bill_id uuid not null references public.bills(id) on delete restrict,
  amount numeric(10,2) not null check (amount > 0),
  payment_method varchar(20) not null check (payment_method in ('cash','upi','card','insurance')),
  transaction_reference varchar(120),
  paid_at timestamptz not null default now()
);
create table if not exists public.audit_log (
  id bigserial primary key,
  appointment_id uuid references public.appointments(id) on delete set null,
  action varchar(60) not null,
  old_status varchar(24),
  new_status varchar(24),
  changed_at timestamptz not null default now()
);

-- Automatic token assignment: one token sequence per doctor per appointment date.
create or replace function public.create_queue_token()
returns trigger language plpgsql as $$
declare next_token integer;
begin
  select coalesce(max(token_number),0)+1 into next_token
  from public.queue_tokens where doctor_id = new.doctor_id and appointment_date = new.appointment_date;
  insert into public.queue_tokens(appointment_id,doctor_id,appointment_date,token_number,status)
  values(new.id,new.doctor_id,new.appointment_date,next_token,case when new.status='cancelled' then 'cancelled' else 'waiting' end);
  return new;
end; $$;
drop trigger if exists trg_create_queue_token on public.appointments;
create trigger trg_create_queue_token after insert on public.appointments
for each row execute function public.create_queue_token();

create or replace function public.sync_appointment_status()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  if old.status is distinct from new.status then
    update public.queue_tokens set status = case new.status
      when 'in_consultation' then 'in_consultation'
      when 'completed' then 'completed'
      when 'cancelled' then 'cancelled'
      else 'waiting' end where appointment_id = new.id;
    insert into public.audit_log(appointment_id,action,old_status,new_status)
    values(new.id,'STATUS_CHANGED',old.status,new.status);
  end if;
  return new;
end; $$;
drop trigger if exists trg_sync_appointment_status on public.appointments;
create trigger trg_sync_appointment_status before update of status on public.appointments
for each row execute function public.sync_appointment_status();

create or replace function public.refresh_bill_status()
returns trigger language plpgsql as $$
declare total_paid numeric(10,2); bill_total numeric(10,2);
begin
  select coalesce(sum(amount),0) into total_paid from public.payments where bill_id = coalesce(new.bill_id,old.bill_id);
  select total_amount into bill_total from public.bills where id = coalesce(new.bill_id,old.bill_id);
  update public.bills set status = case when total_paid >= bill_total then 'paid' when total_paid > 0 then 'partially_paid' else 'unpaid' end where id = coalesce(new.bill_id,old.bill_id);
  return coalesce(new,old);
end; $$;
drop trigger if exists trg_refresh_bill_status on public.payments;
create trigger trg_refresh_bill_status after insert or update or delete on public.payments
for each row execute function public.refresh_bill_status();

create index if not exists idx_appointments_date on public.appointments(appointment_date);
create index if not exists idx_appointments_patient on public.appointments(patient_id);
create index if not exists idx_appointments_doctor_date on public.appointments(doctor_id,appointment_date);
create index if not exists idx_queue_date_status on public.queue_tokens(appointment_date,status);
create index if not exists idx_payments_bill on public.payments(bill_id);

create or replace view public.appointment_details as
select a.id,a.patient_id,a.doctor_id,a.appointment_date,a.appointment_time,a.reason,a.status,a.created_at,
 p.full_name as patient_name,p.phone as patient_phone,d.full_name as doctor_name,d.specialization,
 dep.name as department_name,q.token_number,q.status as queue_status
from public.appointments a join public.patients p on p.id=a.patient_id
join public.doctors d on d.id=a.doctor_id join public.departments dep on dep.id=d.department_id
left join public.queue_tokens q on q.appointment_id=a.id;
create or replace view public.live_queue as
select q.id,q.token_number,q.status,q.appointment_date,a.appointment_time,p.full_name as patient_name,
 d.full_name as doctor_name,d.specialization,dep.name as department_name,a.id as appointment_id
from public.queue_tokens q join public.appointments a on a.id=q.appointment_id
join public.patients p on p.id=a.patient_id join public.doctors d on d.id=q.doctor_id
join public.departments dep on dep.id=d.department_id where q.status <> 'cancelled';
create or replace view public.doctor_daily_summary as
select a.appointment_date,d.id as doctor_id,d.full_name as doctor_name,dep.name as department_name,
 count(a.id)::integer as total_appointments,
 count(a.id) filter(where a.status='completed')::integer as completed,
 count(a.id) filter(where a.status='cancelled')::integer as cancelled
from public.appointments a join public.doctors d on d.id=a.doctor_id
join public.departments dep on dep.id=d.department_id
group by a.appointment_date,d.id,d.full_name,dep.name;

-- Seed data (safe to re-run; unique department names prevent duplicates)
insert into public.departments(name,description) values
 ('Cardiology','Heart and cardiovascular care'),('Neurology','Brain and nervous system'),
 ('Orthopedics','Bones, joints and muscles'),('Dermatology','Skin and hair care'),
 ('General Medicine','Primary and general healthcare'),('Pediatrics','Child healthcare')
on conflict(name) do nothing;
insert into public.doctors(department_id,full_name,specialization,phone,email,experience_years,consultation_fee)
select dep.id,v.full_name,v.specialization,v.phone,v.email,v.experience_years,v.consultation_fee
from (values
 ('Cardiology','Dr. Aditi Mehra','Cardiologist','9876501001','aditi.mehra@medtrack.demo',12,800),
 ('Neurology','Dr. Rohan Kapoor','Neurologist','9876501002','rohan.kapoor@medtrack.demo',9,900),
 ('Orthopedics','Dr. Neha Bansal','Orthopedic Surgeon','9876501003','neha.bansal@medtrack.demo',11,750),
 ('Dermatology','Dr. Arjun Sethi','Dermatologist','9876501004','arjun.sethi@medtrack.demo',7,600),
 ('General Medicine','Dr. Kavita Rao','General Physician','9876501005','kavita.rao@medtrack.demo',15,500),
 ('Pediatrics','Dr. Sameer Khanna','Pediatrician','9876501006','sameer.khanna@medtrack.demo',10,650)
) as v(department,full_name,specialization,phone,email,experience_years,consultation_fee)
join public.departments dep on dep.name=v.department on conflict do nothing;
insert into public.patients(full_name,phone,email,gender,blood_group) values
 ('Aarav Sharma','9811100001','aarav.demo@email.com','Male','B+'),
 ('Ananya Verma','9811100002','ananya.demo@email.com','Female','O+'),
 ('Kabir Malhotra','9811100003','kabir.demo@email.com','Male','A+'),
 ('Ishita Gupta','9811100004','ishita.demo@email.com','Female','AB+')
on conflict(phone) do nothing;
