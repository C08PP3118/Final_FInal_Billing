-- Create voucher_items table (line items for sales and purchase vouchers)
CREATE TABLE public.voucher_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  voucher_id UUID REFERENCES public.vouchers(id) ON DELETE CASCADE NOT NULL,
  item_id UUID REFERENCES public.items(id) ON DELETE RESTRICT NOT NULL,
  quantity DECIMAL(12, 3) NOT NULL,
  rate DECIMAL(12, 2) NOT NULL,
  amount DECIMAL(12, 2) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL
);

-- Enable RLS on voucher_items
ALTER TABLE public.voucher_items ENABLE ROW LEVEL SECURITY;

-- Voucher items policies
CREATE POLICY "Users can view voucher items through vouchers"
  ON public.voucher_items FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.vouchers
      WHERE vouchers.id = voucher_items.voucher_id
      AND vouchers.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can create voucher items through vouchers"
  ON public.voucher_items FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.vouchers
      WHERE vouchers.id = voucher_items.voucher_id
      AND vouchers.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can update voucher items through vouchers"
  ON public.voucher_items FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.vouchers
      WHERE vouchers.id = voucher_items.voucher_id
      AND vouchers.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can delete voucher items through vouchers"
  ON public.voucher_items FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM public.vouchers
      WHERE vouchers.id = voucher_items.voucher_id
      AND vouchers.user_id = auth.uid()
    )
  );

-- Create function to update item stock on voucher creation
CREATE OR REPLACE FUNCTION public.update_item_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF (SELECT type FROM vouchers WHERE id = NEW.voucher_id) = 'sales' THEN
    -- Decrease stock for sales
    UPDATE items
    SET current_stock = current_stock - NEW.quantity,
        updated_at = now()
    WHERE id = NEW.item_id;
  ELSIF (SELECT type FROM vouchers WHERE id = NEW.voucher_id) = 'purchase' THEN
    -- Increase stock for purchase
    UPDATE items
    SET current_stock = current_stock + NEW.quantity,
        updated_at = now()
    WHERE id = NEW.item_id;
  END IF;
  RETURN NEW;
END;
$$;

-- Create trigger to update stock when voucher items are inserted
CREATE TRIGGER update_stock_on_insert
  AFTER INSERT ON public.voucher_items
  FOR EACH ROW
  EXECUTE FUNCTION public.update_item_stock();

-- Create function to update timestamps
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

-- Create triggers for updated_at columns
CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_companies_updated_at
  BEFORE UPDATE ON public.companies
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_parties_updated_at
  BEFORE UPDATE ON public.parties
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_items_updated_at
  BEFORE UPDATE ON public.items
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_vouchers_updated_at
  BEFORE UPDATE ON public.vouchers
  FOR EACH ROW
  EXECUTE FUNCTION public.update_updated_at_column();