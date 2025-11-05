-- Create voucher type enum
CREATE TYPE public.voucher_type AS ENUM ('sales', 'purchase', 'receipt', 'payment');

-- Create vouchers table
CREATE TABLE public.vouchers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  company_id UUID REFERENCES public.companies(id) ON DELETE CASCADE NOT NULL,
  party_id UUID REFERENCES public.parties(id) ON DELETE RESTRICT NOT NULL,
  voucher_number TEXT NOT NULL,
  type public.voucher_type NOT NULL,
  date DATE NOT NULL DEFAULT CURRENT_DATE,
  amount DECIMAL(12, 2) NOT NULL,
  narration TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL,
  UNIQUE(company_id, voucher_number)
);

-- Enable RLS on vouchers
ALTER TABLE public.vouchers ENABLE ROW LEVEL SECURITY;

-- Vouchers policies
CREATE POLICY "Users can view their own vouchers"
  ON public.vouchers FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create their own vouchers"
  ON public.vouchers FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own vouchers"
  ON public.vouchers FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own vouchers"
  ON public.vouchers FOR DELETE
  USING (auth.uid() = user_id);
