-- Only the identifiers and role fields used by the signed-in portal router.
-- Existing row policies remain mandatory. No anonymous or write grants.
grant select (role, user_id, is_active, organization_id) on public.org_memberships to authenticated;
grant select (id, user_id) on public.guardian_users, public.student_users to authenticated;
-- Server-side reads for the manager dashboard in the isolated demo.
grant select (id, organization_id, status, created_at, parent_name, child_name, course_id) on public.leads to service_role;
grant select (id, organization_id, title, amount, status, due_date, student_id) on public.invoices to service_role;
grant select (id, organization_id, full_name, status) on public.students to service_role;
grant select (student_id, guardian_id) on public.student_guardians to service_role;
grant select (id, full_name) on public.guardians to service_role;
grant select (organization_id, balance) on public.billing_accounts to service_role;
grant select (organization_id, amount, lesson_session_id) on public.teacher_payroll_entries to service_role;
