begin;
set local timezone='Europe/Moscow';
do $$
declare
 o uuid:=gen_random_uuid(); b uuid:=gen_random_uuid(); r uuid:=gen_random_uuid();
 a uuid; t uuid[]:='{}'; c uuid[]:='{}'; g uuid; h uuid; s uuid; l uuid; v uuid; x uuid; z uuid;
 monday date:=date_trunc('week',now())::date; d date; ts timestamptz;
begin
 select id into strict a from auth.users where email='demo@edcrm.example';
 if exists(select from organizations) or (select count(*) from auth.users)<>1 then raise exception 'Expected empty demo'; end if;
 insert into organizations(id,name,slug,city,timezone) values(o,'EdCRM','education-center','Учебный город','Europe/Moscow');
 insert into profiles(id,full_name) values(a,'Демо Менеджер') on conflict(id) do update set full_name=excluded.full_name;
 insert into org_memberships(organization_id,user_id,role) values(o,a,'manager');
 insert into staff_auth_identities(organization_id,staff_profile_id,auth_user_id) values(o,a,a);
 insert into branches(id,organization_id,name) values(b,o,'Учебный центр');
 insert into rooms(id,organization_id,branch_id,name,capacity) values(r,o,b,'Лаборатория',12);
 for i in 1..3 loop
 t[i]:=gen_random_uuid(); c[i]:=gen_random_uuid();
 insert into profiles(id,full_name) values(t[i],(array['Анна Векторова','Игорь Схемин','Ольга Кодова'])[i]);
 insert into org_memberships(organization_id,user_id,role) values(o,t[i],'teacher');
 insert into courses(id,organization_id,title,slug,duration_minutes,price_monthly) values(c[i],o,(array['Робототехника','Python','3D-моделирование'])[i],'course-'||i,60,4800);
 end loop;
 for i in 1..4 loop
 g:=gen_random_uuid(); z:=gen_random_uuid();
 insert into groups(id,organization_id,course_id,title,teacher_id,branch_id,room_id,status,starts_on,capacity,billing_enabled) values(g,o,c[(i-1)%3+1],(array['Роботы 1','Python старт','3D студия','Роботы 2'])[i],t[(i-1)%3+1],b,r,'active',monday-7,12,false);
 insert into group_schedule_rules(id,organization_id,group_id,weekday,starts_at,ends_at) values(z,o,g,i+1,'16:00','17:00');
 for j in 1..4 loop
 if j%2=1 then
 h:=gen_random_uuid();
 insert into guardians(id,organization_id,full_name,phone,email) values(h,o,'Родитель '||i||j,'+700000000'||i||j,'family'||i||j||'@example.invalid');
 end if;
 s:=gen_random_uuid();
 insert into students(id,organization_id,full_name,birth_date,status) values(s,o,(array['Илья','Марк','Лев','Ян'])[j]||' '||(array['Звёздочкин','Лунов','Солнечный','Кометов'])[i],current_date-365*(8+j),'active');
 insert into student_guardians(organization_id,student_id,guardian_id,is_primary,is_billing_contact) values(o,s,h,true,true);
 insert into enrollments(organization_id,student_id,group_id,started_on,status) values(o,s,g,monday-7,'active');
 if j=1 then
 v:=gen_random_uuid();
 insert into invoices(id,organization_id,guardian_id,student_id,number,title,amount,status,due_date,paid_at) values(v,o,h,s,'DEMO-'||i,'Абонемент',4800,(case when i<=2 then 'paid' else 'overdue' end)::invoice_status,current_date-2,case when i<=2 then now()-interval '3 days' end);
 if i<=2 then insert into payments(organization_id,guardian_id,student_id,invoice_id,amount,status,provider,paid_at) values(o,h,s,v,4800,'paid','manual',now()-interval '3 days'); end if;
 end if;
 end loop;
 for w in -1..1 loop
 d:=monday+i+7*w; ts:=d+time '16:00'; l:=gen_random_uuid();
 insert into lesson_sessions(id,organization_id,group_id,course_id,teacher_id,room_id,schedule_rule_id,lesson_date,starts_at,ends_at,status,started_at,completed_at) values(l,o,g,c[(i-1)%3+1],t[(i-1)%3+1],r,z,d,ts,ts+interval '1 hour',(case when d<current_date then 'completed' else 'planned' end)::lesson_session_status,case when d<current_date then ts end,case when d<current_date then ts+interval '1 hour' end);
 if d<current_date then
 insert into attendance(organization_id,group_id,lesson_session_id,lesson_date,student_id,marked_by,is_present,attendance_status,marked_at) select o,g,l,d,student_id,a,true,'present',ts from enrollments where group_id=g;
 end if;
 end loop;
 for j in 1..2 loop
 x:=gen_random_uuid();
 insert into leads(id,organization_id,parent_name,parent_phone,child_name,course_id,status) values(x,o,'Семья '||i||j,'+700000001'||i||j,'Новичок '||i||j,c[(i-1)%3+1],(case when j=1 then 'trial_scheduled' else 'new' end)::lead_status);
 if j=1 then
 v:=gen_random_uuid();
 insert into trial_events(id,organization_id,mode,lesson_session_id,created_by) values(v,o,'attached_session',l,a);
 insert into trial_participants(organization_id,trial_event_id,lead_id) values(o,v,x);
 end if;
 end loop;
 end loop;
end $$;
commit;
