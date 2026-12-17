begin;
set local timezone='Europe/Moscow';
do $$
declare o uuid; t timestamptz:=date_trunc('minute',now())-interval '10 minutes';
begin
select id into strict o from organizations where slug='education-center';
if (select count(*) from organizations)<>1 or (select count(*) from auth.users)<>1 or not exists(select from auth.users where email='demo@edcrm.example') then raise exception 'demo only'; end if;
insert into billing_accounts(organization_id,guardian_id) select o,id from guardians where organization_id=o on conflict do nothing;
insert into billing_ledger_entries(organization_id,account_id,guardian_id,payment_id,invoice_id,student_id,entry_type,amount,reason)
select o,b.id,p.guardian_id,p.id,p.invoice_id,p.student_id,'payment',p.amount,'Учебное пополнение' from payments p join billing_accounts b on b.guardian_id=p.guardian_id where p.organization_id=o and p.provider='manual';
update billing_accounts b set balance=(select coalesce(sum(amount),0) from billing_ledger_entries where account_id=b.id) where organization_id=o;
insert into lesson_sessions(organization_id,group_id,course_id,teacher_id,room_id,lesson_date,starts_at,ends_at,status,started_at,topic)
select o,id,course_id,teacher_id,room_id,t::date,t,t+interval '60 minutes','live',t,'Практикум' from groups where organization_id=o and title='Роботы 1';
end $$;
commit;
