
CREATE TABLE public.column_mappings (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  file_kind TEXT NOT NULL CHECK (file_kind IN ('wallet','cases','requests','changes')),
  mapping JSONB NOT NULL,
  is_default BOOLEAN NOT NULL DEFAULT false,
  label TEXT,
  created_by UUID,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX column_mappings_one_default_per_kind
  ON public.column_mappings (file_kind) WHERE is_default = true;

ALTER TABLE public.column_mappings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Admins manage column_mappings"
ON public.column_mappings
FOR ALL
USING (has_role(auth.uid(), 'admin'::app_role))
WITH CHECK (has_role(auth.uid(), 'admin'::app_role));

CREATE POLICY "Collectors read column_mappings"
ON public.column_mappings
FOR SELECT
USING (has_role(auth.uid(), 'collector'::app_role));
