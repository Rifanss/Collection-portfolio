-- Remove Supabase Auth dependency. Open data tables to public access (auth is now app-level via employee ID).
ALTER TABLE public.customers DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.customer_states DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.contact_logs DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.customer_notes DISABLE ROW LEVEL SECURITY;

-- Make created_by / updated_by / imported_by nullable so anon inserts work
ALTER TABLE public.contact_logs ALTER COLUMN created_by DROP NOT NULL;
ALTER TABLE public.customer_notes ALTER COLUMN created_by DROP NOT NULL;