import express from 'express';
import cors from 'cors';
import 'dotenv/config';
import { supabase } from './supabase.js';
const app = express();
app.use(cors({ origin: process.env.CLIENT_ORIGIN || 'http://localhost:5173' }));
app.use(express.json());
const port = process.env.PORT || 5000;
const nullable = value => value === '' || value === undefined ? null : value;
const run = async (res, query) => { const { data, error } = await query; if (error) return res.status(400).json({ error: error.message }); return res.json(data); };
app.get('/api/health', (_req,res)=>res.json({status:'ok',service:'MedTrack API'}));
app.get('/api/dashboard', async (_req,res)=>{
  const [p,d,a,q] = await Promise.all([
    supabase.from('patients').select('*',{count:'exact',head:true}),
    supabase.from('doctors').select('*',{count:'exact',head:true}).eq('is_active',true),
    supabase.from('appointments').select('*',{count:'exact',head:true}).gte('appointment_date',new Date().toISOString().slice(0,10)).neq('status','cancelled'),
    supabase.from('queue_tokens').select('*',{count:'exact',head:true}).eq('status','waiting')
  ]);
  const errors=[p.error,d.error,a.error,q.error].filter(Boolean); if(errors.length) return res.status(400).json({error:errors[0].message});
  const {data:recent,error}=await supabase.from('appointment_details').select('*').order('appointment_date',{ascending:false}).order('appointment_time',{ascending:false}).limit(6);
  if(error) return res.status(400).json({error:error.message});
  res.json({patients:p.count||0,doctors:d.count||0,upcoming:a.count||0,waiting:q.count||0,recent});
});
app.get('/api/doctors', async (_req,res)=>run(res,supabase.from('doctors').select('*, departments(name)').order('full_name')));
app.post('/api/doctors', async (req,res)=>{ const {full_name,specialization,department_id,phone,email,consultation_fee,experience_years}=req.body; if(!full_name||!specialization||!department_id) return res.status(400).json({error:'Name, specialization and department are required.'}); return run(res,supabase.from('doctors').insert({full_name,specialization,department_id,phone:nullable(phone),email:nullable(email),consultation_fee:Number(consultation_fee||0),experience_years:Number(experience_years||0)}).select().single()); });
app.get('/api/departments', async (_req,res)=>run(res,supabase.from('departments').select('*').order('name')));
app.get('/api/patients', async (_req,res)=>run(res,supabase.from('patients').select('*').order('created_at',{ascending:false})));
app.post('/api/patients', async (req,res)=>{ const {full_name,phone,email,gender,date_of_birth,blood_group}=req.body; if(!full_name||!phone) return res.status(400).json({error:'Patient name and phone are required.'}); return run(res,supabase.from('patients').insert({full_name,phone,email:nullable(email),gender:nullable(gender),date_of_birth:nullable(date_of_birth),blood_group:nullable(blood_group)}).select().single()); });
app.get('/api/appointments', async (_req,res)=>run(res,supabase.from('appointment_details').select('*').order('appointment_date',{ascending:false}).order('appointment_time',{ascending:false})));
app.post('/api/appointments', async (req,res)=>{ const {patient_id,doctor_id,appointment_date,appointment_time,reason}=req.body; if(!patient_id||!doctor_id||!appointment_date||!appointment_time) return res.status(400).json({error:'Patient, doctor, date and time are required.'}); return run(res,supabase.from('appointments').insert({patient_id,doctor_id,appointment_date,appointment_time,reason}).select('*, queue_tokens(token_number,status)').single()); });
app.patch('/api/appointments/:id/status', async (req,res)=>{ const allowed=['scheduled','confirmed','in_consultation','completed','cancelled']; if(!allowed.includes(req.body.status)) return res.status(400).json({error:'Invalid appointment status.'}); return run(res,supabase.from('appointments').update({status:req.body.status}).eq('id',req.params.id).select().single()); });
app.get('/api/queue', async (_req,res)=>run(res,supabase.from('live_queue').select('*').order('appointment_date').order('token_number')));
app.get('/api/reports/doctor-daily', async (_req,res)=>run(res,supabase.from('doctor_daily_summary').select('*').order('appointment_date',{ascending:false})));
app.listen(port,()=>console.log(`MedTrack API running at http://localhost:${port}`));
