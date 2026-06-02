
-- Requests file (Admin uploads)
CREATE TABLE IF NOT EXISTS public.requests_file (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_number text,
  national_id text,
  customer_name text,
  product text,
  amount numeric,
  request_type text,
  request_status text,
  siebel_request_no text,
  raw jsonb,
  file_name text,
  uploaded_at timestamptz NOT NULL DEFAULT now(),
  uploaded_by uuid
);
CREATE INDEX IF NOT EXISTS idx_requests_account ON public.requests_file(account_number);
CREATE INDEX IF NOT EXISTS idx_requests_nid ON public.requests_file(national_id);

ALTER TABLE public.requests_file ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Admins manage requests" ON public.requests_file
  FOR ALL USING (has_role(auth.uid(),'admin'::app_role))
  WITH CHECK (has_role(auth.uid(),'admin'::app_role));

CREATE POLICY "Collectors read matching requests" ON public.requests_file
  FOR SELECT USING (
    has_role(auth.uid(),'collector'::app_role) AND EXISTS (
      SELECT 1 FROM public.customers c
      WHERE c.agent_employee_id = current_employee_id()
        AND (
          (requests_file.account_number IS NOT NULL AND c.account_number = requests_file.account_number)
          OR (requests_file.national_id IS NOT NULL AND c.national_id = requests_file.national_id)
        )
    )
  );

-- Cases file (Admin uploads)
CREATE TABLE IF NOT EXISTS public.cases_file (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  account_number text,
  national_id text,
  customer_name text,
  case_no text,
  case_status text,
  case_details text,
  raw jsonb,
  file_name text,
  uploaded_at timestamptz NOT NULL DEFAULT now(),
  uploaded_by uuid
);
CREATE INDEX IF NOT EXISTS idx_cases_account ON public.cases_file(account_number);
CREATE INDEX IF NOT EXISTS idx_cases_nid ON public.cases_file(national_id);

ALTER TABLE public.cases_file ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Admins manage cases" ON public.cases_file
  FOR ALL USING (has_role(auth.uid(),'admin'::app_role))
  WITH CHECK (has_role(auth.uid(),'admin'::app_role));

CREATE POLICY "Collectors read matching cases" ON public.cases_file
  FOR SELECT USING (
    has_role(auth.uid(),'collector'::app_role) AND EXISTS (
      SELECT 1 FROM public.customers c
      WHERE c.agent_employee_id = current_employee_id()
        AND (
          (cases_file.account_number IS NOT NULL AND c.account_number = cases_file.account_number)
          OR (cases_file.national_id IS NOT NULL AND c.national_id = cases_file.national_id)
        )
    )
  );

-- Wallet changes log
CREATE TABLE IF NOT EXISTS public.wallet_changes_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  change_type text NOT NULL,
  description text,
  affected_count integer DEFAULT 0,
  details jsonb,
  performed_by uuid,
  performed_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.wallet_changes_log ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Admins manage changelog" ON public.wallet_changes_log
  FOR ALL USING (has_role(auth.uid(),'admin'::app_role))
  WITH CHECK (has_role(auth.uid(),'admin'::app_role));
