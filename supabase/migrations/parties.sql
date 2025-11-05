-- Create party type enum
CREATE TYPE public.party_type AS ENUM ('customer', 'supplier');

-- Create parties table (customers and suppliers)
CREATE TABLE public.parties (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  company_id UUID REFERENCES public.companies(id) ON DELETE CASCADE NOT NULL,
  name TEXT NOT NULL,
  type public.party_type NOT NULL,
  address TEXT,
  mobile_number TEXT,
  opening_balance DECIMAL(12, 2) DEFAULT 0 NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL
);

-- Enable RLS on parties
ALTER TABLE public.parties ENABLE ROW LEVEL SECURITY;

-- Parties policies
CREATE POLICY "Users can view their own parties"
  ON public.parties FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own parties"
  ON public.parties FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own parties"
  ON public.parties FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own parties"
  ON public.parties FOR DELETE
  USING (auth.uid() = user_id);
