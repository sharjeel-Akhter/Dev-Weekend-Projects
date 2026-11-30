-- -------- Tables Creation --------------

create table Patient(
        patient_id number primary KEY,
        patient_name VARCHAR2(100) not NULL,
        Gender VARCHAR2(10),
        DOB DATE,
        Phone VARCHAR2(15),
        Address VARCHAR2(200),
        Blood_Group VARCHAR2(5),
        Registration_Date DATE DEFAULT SYSDATE,
        Status VARCHAR2(20)
        );
        
create table Doctor(
        Doctor_id number primary key,
        Doctor_Name VARCHAR2(100) not null,
        Specialization VARCHAR2(50) not null,
        Phone varchar2(15),
        Email Varchar2(100) UNIQUE,
        Joining_Date Date,
        Status Varchar2(20)
        );

create table Appointment(
        Appoint_id number primary key, 
        Patient_id number Not Null, 
        Doctor_id number not null,
        Appointment_Date Date,
        Status Varchar2(20),
        Remarks Varchar2(200),
        constraint Patient_FK
        Foreign Key (Patient_id)
        References Patient(Patient_id),
        constraint Doctor_FK
        foreign Key (Doctor_id)
        references Doctor(Doctor_id)
        );   
        
create table Medical_Report(
        Report_id number primary key,
        Appoint_id number not null unique,
        Diagnosis varchar2(200),
        Findings varchar2(500),
        Report_Date Date,
        Notes Varchar2(200),
        constraint Appoint_FK
            foreign key (Appoint_id)
            references Appointment(Appoint_id)
        );
    
create table Medicine(
        Medicine_id number primary key,
        Medicine_name varchar2(200) not null,
        unit_price number(10, 2) check (unit_price >= 0),
        Stock_QTY number check (Stock_QTY >= 0),
        Reorder_level Number,
        Expiry_Date date,
        Status varchar2(200)
        );
        
create table Prescription_Item(
        Item_id number primary key,
        Report_id number not null,
        Medicine_id number not null,
        Dosage varchar2(250),
        frequency varchar2(250),
        Quantity number not null check (Quantity > 0),
        instructions varchar2(200),
        constraint Report_FK
            foreign key (Report_id)
            references Medical_Report(Report_id),
        constraint Medicine_FK
            foreign key (Medicine_id)
            references Medicine(Medicine_id)
        );

create table  Admission(
        Admission_id number primary key,
        Appoint_id number not null unique,
        Room_id number not null,
        Admission_Date Date,
        Discharge_Date Date,
        Status varchar2(20),
        Notes varchar2(200),
        constraint Admission_Appoint_FK
            foreign key (Appoint_id)
            references Appointment(Appoint_id),
        constraint Room_Fk
            foreign key (Room_id)
            references Room(Room_id)
        );

create table Room(
        Room_id number primary key,
        Room_no VARCHAR2(10),
        Room_type varchar2(30),
        status varchar2(20),
        Charges_Per_Day Number(10, 2) check (Charges_Per_Day >= 0),
        Description varchar2(100)
        );

create table Bill(
        Bill_id number primary key,
        Admission_id number not null unique,
        Bill_Date Date,
        Total_Amount Number not null check (Total_Amount >= 0),
        Payment_status varchar2(20),
        Payment_Date Date,
        Remarks varchar2(200),
        constraint Admission_FK
            foreign key (Admission_id)
            references Admission(Admission_id)
        );

-- ---------- Data insertion ---------

-- HMS sample dataset: 825 fictional records across 9 related tables.

-- Verification: each table should return its expected count.
SELECT 'PATIENT' AS TABLE_NAME, COUNT(*) AS TOTAL FROM PATIENT
UNION ALL SELECT 'DOCTOR', COUNT(*) FROM DOCTOR
UNION ALL SELECT 'MEDICINE', COUNT(*) FROM MEDICINE
UNION ALL SELECT 'ROOM', COUNT(*) FROM ROOM
UNION ALL SELECT 'APPOINTMENT', COUNT(*) FROM APPOINTMENT
UNION ALL SELECT 'MEDICAL_REPORT', COUNT(*) FROM MEDICAL_REPORT
UNION ALL SELECT 'PRESCRIPTION_ITEM', COUNT(*) FROM PRESCRIPTION_ITEM
UNION ALL SELECT 'ADMISSION', COUNT(*) FROM ADMISSION
UNION ALL SELECT 'BILL', COUNT(*) FROM BILL;


select * from patient;
select * from doctor;
select * from appointment;
select * from medical_report;
select * from Admission;
select * from Room;
select * from bill;
select * from medicine;
select * from prescription_item;


-- ----------- Manipulation Queries --------------

-- Queries Practice Joins ETC

-- 1- Display each patient's name along with their appointment ID and appointment date.

select p.patient_name,
        a.Appoint_ID,
        a.status,
        a.REMARKS,
        a.APPOINTMENT_DATE
from patient p
join appointment a
on p.patient_id = a.PATIENT_ID;


select p.patient_name,
        a.Appoint_ID,
        a.status,
        a.REMARKS,
        a.APPOINTMENT_DATE
from patient p
join appointment a
on p.patient_id = a.PATIENT_ID
where a.STATUS = 'Scheduled';   -- status could be cancelled, completed

-- 2- Display doctor names alongside their appointment IDs and appointment dates.

select d.doctor_name,
        -- a.Appoint_ID,
        -- a.Appointment_Date
        count(*) as Total_Appointments
from doctor d
join appointment a
on d.Doctor_id = a.Doctor_id
group by d.DOCTOR_NAME;

-- 3- Display patient names, doctor names and appointment dates for all appointments.

select p.patient_name,
        d.doctor_name,
        a.Appointment_Date
from PATIENT p
join APPOINTMENT a
 on p.PATIENT_ID = a.PATIENT_ID
join DOCTOR d
 on d.DOCTOR_ID = a.DOCTOR_ID;

SELECT 'APPOINTMENT', COUNT(*) FROM APPOINTMENT;

-- 4- Display patient names, appointment dates and appointment statuses for patients whose appointments are cancelled due to docotor unvailable;

select p.patient_name,
        d.doctor_name,
        a.Appointment_Date,
        a.STATUS,
        a.REMARKS
from PATIENT p
join APPOINTMENT a
 on p.PATIENT_ID = a.PATIENT_ID
join DOCTOR d
 on d.DOCTOR_ID = a.DOCTOR_ID
where a.REMARKS = 'Doctor unavailable';


-- 5- Display patient name, diagnosis and findings from their medical reports.

select p.patient_name,
        m.diagnosis,
        m.findings
from PATIENT p 
join APPOINTMENT a
 on p.PATIENT_ID = a.PATIENT_ID
join MEDICAL_REPORT m
 on m.APPOINT_ID = a.APPOINT_ID;

-- 5- Display doctor name, specialization, diagnosis and report date.

select d.doctor_name,
       d.specialization,
       a.appoint_id,
       m.diagnosis,
       m.Report_Date
from doctor d 
join APPOINTMENT a 
 on d.DOCTOR_ID = a.DOCTOR_ID
join MEDICAL_REPORT m 
 on m.APPOINT_ID = a.APPOINT_ID;

-- 6- Display patient name, doctor name, diagnosis and prescribed medicine name.

select p.patient_name,
       d.doctor_name,
       a.appointment_date,
       m.diagnosis,
       med.MEDICINE_NAME
from PATIENT p
join APPOINTMENT a 
 on p.PATIENT_ID = a.PATIENT_ID
join DOCTOR d 
 on d.DOCTOR_ID = a.DOCTOR_ID
join MEDICAL_REPORT m
 on m.APPOINT_ID = a.APPOINT_ID
join PRESCRIPTION_ITEM pr
 on pr.REPORT_ID = m.REPORT_ID
join MEDICINE med 
 on med.MEDICINE_ID = pr.MEDICINE_ID;


select * from APPOINTMENT;


-- Count completed appointments for each doctor.

select Doctor_id, count(*)
from APPOINTMENT
where status = 'Cancelled'
group by DOCTOR_ID;