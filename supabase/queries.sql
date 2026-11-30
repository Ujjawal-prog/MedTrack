-- MedTrack: useful SQL queries for DBMS viva/demo
-- Run schema.sql first. Replace placeholder UUIDs before running write queries.

-- Q1. Doctors with department names (JOIN)
select d.id, d.full_name, d.specialization, d.consultation_fee, dep.name as department
from public.doctors d join public.departments dep on dep.id = d.department_id
order by dep.name, d.full_name;

-- Q2. Appointments with patient, doctor, department and token (VIEW)
select * from public.appointment_details
order by appointment_date desc, appointment_time;

-- Q3. Add a patient
insert into public.patients(full_name, phone, email, gender, blood_group)
values ('Demo Patient', '9899000011', 'demo.patient@example.com', 'Male', 'B+')
on conflict (phone) do nothing;

-- Q4. Book an appointment; trigger creates its queue token automatically
insert into public.appointments(patient_id, doctor_id, appointment_date, appointment_time, reason)
values ('REPLACE-WITH-PATIENT-UUID', 'REPLACE-WITH-DOCTOR-UUID', current_date + 1, time '10:30', 'General consultation');

-- Q5. Today's live queue
select * from public.live_queue
where appointment_date = current_date order by token_number;

-- Q6. Change appointment status; trigger syncs queue and writes audit_log
update public.appointments set status = 'in_consultation'
where id = 'REPLACE-WITH-APPOINTMENT-UUID';

-- Q7. Doctor-wise daily appointment summary (GROUP BY view)
select * from public.doctor_daily_summary
where appointment_date = current_date order by total_appointments desc;

-- Q8. Count appointments by status (GROUP BY)
select status, count(*) as total from public.appointments group by status order by total desc;

-- Q9. Patients with more than one appointment (GROUP BY + HAVING)
select p.id, p.full_name, count(a.id) as appointment_count
from public.patients p join public.appointments a on a.patient_id = p.id
group by p.id, p.full_name having count(a.id) > 1 order by appointment_count desc;

-- Q10. Appointment status change history
select al.*, a.appointment_date, p.full_name as patient_name
from public.audit_log al
left join public.appointments a on a.id = al.appointment_id
left join public.patients p on p.id = a.patient_id
order by al.changed_at desc;

-- Q11. Unpaid or partially paid bills
select b.id, p.full_name as patient_name, b.total_amount, b.status
from public.bills b join public.appointments a on a.id = b.appointment_id
join public.patients p on p.id = a.patient_id where b.status <> 'paid';

-- Q12. Transaction example; ROLLBACK cancels the update
begin;
update public.appointments set status = 'confirmed'
where id = 'REPLACE-WITH-APPOINTMENT-UUID';
rollback;
