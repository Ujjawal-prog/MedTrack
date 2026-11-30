# MedTrack — ER Model

```mermaid
erDiagram
    DEPARTMENTS ||--o{ DOCTORS : has
    DOCTORS ||--o{ APPOINTMENTS : attends
    PATIENTS ||--o{ APPOINTMENTS : books
    APPOINTMENTS ||--o| QUEUE_TOKENS : generates
    APPOINTMENTS ||--o| CONSULTATIONS : has
    CONSULTATIONS ||--o| PRESCRIPTIONS : creates
    PRESCRIPTIONS ||--o{ PRESCRIPTION_ITEMS : contains
    MEDICINES ||--o{ PRESCRIPTION_ITEMS : included_in
    APPOINTMENTS ||--o| BILLS : generates
    BILLS ||--o{ PAYMENTS : receives
    APPOINTMENTS ||--o{ AUDIT_LOG : records

    DEPARTMENTS { uuid id PK; varchar name UK; text description }
    DOCTORS { uuid id PK; uuid department_id FK; varchar full_name; varchar specialization; numeric consultation_fee }
    PATIENTS { uuid id PK; varchar full_name; varchar phone UK; varchar email }
    APPOINTMENTS { uuid id PK; uuid patient_id FK; uuid doctor_id FK; date appointment_date; time appointment_time; varchar status }
    QUEUE_TOKENS { uuid id PK; uuid appointment_id FK, UK; uuid doctor_id FK; integer token_number; varchar status }
    CONSULTATIONS { uuid id PK; uuid appointment_id FK, UK; text diagnosis }
    PRESCRIPTIONS { uuid id PK; uuid consultation_id FK, UK; date prescribed_on }
    MEDICINES { uuid id PK; varchar name UK; varchar strength }
    PRESCRIPTION_ITEMS { uuid id PK; uuid prescription_id FK; uuid medicine_id FK; varchar dosage; varchar frequency }
    BILLS { uuid id PK; uuid appointment_id FK, UK; numeric total_amount; varchar status }
    PAYMENTS { uuid id PK; uuid bill_id FK; numeric amount; varchar payment_method }
    AUDIT_LOG { bigint id PK; uuid appointment_id FK; varchar action; varchar old_status; varchar new_status }
```

## Relationship summary
- One department has many doctors (1:M).
- One doctor attends many appointments (1:M).
- One patient books many appointments (1:M).
- One appointment generates at most one queue token (1:0..1).
- One appointment has at most one consultation and one bill (1:0..1 each).
- One consultation has at most one prescription (1:0..1).
- Prescriptions and medicines have an M:N relationship through `prescription_items`.
- One bill can receive many payments (1:M).
- One appointment can have many audit-log entries (1:M).

`PK` = Primary Key, `FK` = Foreign Key, `UK` = Unique Key.
