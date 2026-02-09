-- Create the 'alunos' table
CREATE TABLE public.alunos (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    nome text NOT NULL,
    turma text NOT NULL,
    codigo text NULL,
    saldo_atual numeric DEFAULT 0 NOT NULL,
    limite_diario numeric DEFAULT 0 NOT NULL,
    limite_mensal numeric DEFAULT 0 NOT NULL,
    permite_fiado boolean DEFAULT true NOT NULL,
    saldo_baixo_limite numeric DEFAULT 10 NOT NULL,
    ativo boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT alunos_pkey PRIMARY KEY (id)
);

-- Create the 'produtos' table
CREATE TABLE public.produtos (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    nome text NOT NULL,
    preco numeric NOT NULL,
    ativo boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT produtos_pkey PRIMARY KEY (id)
);

-- Create the 'vendas' table
CREATE TABLE public.vendas (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    id_aluno uuid NOT NULL,
    data_hora timestamp with time zone DEFAULT now() NOT NULL,
    valor_total numeric NOT NULL,
    tipo text NOT NULL, -- 'credito' or 'fiado'
    status text DEFAULT 'normal' NOT NULL, -- 'normal' or 'cancelada'
    usuario_criou text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT vendas_pkey PRIMARY KEY (id),
    CONSTRAINT fk_id_aluno FOREIGN KEY (id_aluno) REFERENCES public.alunos(id) ON DELETE RESTRICT
);

-- Create the 'itens_venda' table
CREATE TABLE public.itens_venda (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    id_venda uuid NOT NULL,
    id_produto uuid NOT NULL,
    quantidade integer NOT NULL,
    valor_unitario numeric NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT itens_venda_pkey PRIMARY KEY (id),
    CONSTRAINT fk_id_venda FOREIGN KEY (id_venda) REFERENCES public.vendas(id) ON DELETE CASCADE,
    CONSTRAINT fk_id_produto FOREIGN KEY (id_produto) REFERENCES public.produtos(id) ON DELETE RESTRICT
);

-- Create the 'recargas' table
CREATE TABLE public.recargas (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    id_aluno uuid NOT NULL,
    data_hora timestamp with time zone DEFAULT now() NOT NULL,
    valor numeric NOT NULL,
    forma text NOT NULL, -- 'pix', 'dinheiro', 'cartao'
    usuario_criou text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT recargas_pkey PRIMARY KEY (id),
    CONSTRAINT fk_id_aluno FOREIGN KEY (id_aluno) REFERENCES public.alunos(id) ON DELETE RESTRICT
);

-- Optional: Add RLS policies for security (example for 'alunos' table)
-- For a full production app, you'd want to configure RLS for all tables
-- and integrate with Supabase Auth roles.

-- Enable RLS on tables
ALTER TABLE public.alunos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.produtos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vendas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.itens_venda ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recargas ENABLE ROW LEVEL SECURITY;

-- Policies for public (anon) access - adjust based on your auth needs
-- For simplicity in this demo, we're allowing authenticated users to manage data.
-- You'd typically restrict writes to specific roles.

-- Allow authenticated users to view all data
CREATE POLICY "Enable read access for all users" ON public.alunos FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON public.produtos FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON public.vendas FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON public.itens_venda FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON public.recargas FOR SELECT USING (true);

-- Allow authenticated users to insert/update their own (or managed) data
-- For a canteen app, an authenticated 'cashier' user would manage all data.
-- This example allows any authenticated user to do CRUD. Adjust for production.
CREATE POLICY "Enable write access for authenticated users" ON public.alunos FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Enable write access for authenticated users" ON public.produtos FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Enable write access for authenticated users" ON public.vendas FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Enable write access for authenticated users" ON public.itens_venda FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Enable write access for authenticated users" ON public.recargas FOR ALL USING (auth.role() = 'authenticated');

-- Function to update 'updated_at' column automatically
CREATE OR REPLACE FUNCTION public.update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger for 'alunos' table
CREATE TRIGGER update_alunos_updated_at
BEFORE UPDATE ON public.alunos
FOR EACH ROW
EXECUTE FUNCTION public.update_timestamp();

-- Trigger for 'produtos' table
CREATE TRIGGER update_produtos_updated_at
BEFORE UPDATE ON public.produtos
FOR EACH ROW
EXECUTE FUNCTION public.update_timestamp();

-- Trigger for 'vendas' table
CREATE TRIGGER update_vendas_updated_at
BEFORE UPDATE ON public.vendas
FOR EACH ROW
EXECUTE FUNCTION public.update_timestamp();

-- Trigger for 'itens_venda' table
CREATE TRIGGER update_itens_venda_updated_at
BEFORE UPDATE ON public.itens_venda
FOR EACH ROW
EXECUTE FUNCTION public.update_timestamp();

-- Trigger for 'recargas' table
CREATE TRIGGER update_recargas_updated_at
BEFORE UPDATE ON public.recargas
FOR EACH ROW
EXECUTE FUNCTION public.update_timestamp();

-- Add indexes for performance on foreign keys and commonly searched columns
CREATE INDEX idx_vendas_id_aluno ON public.vendas (id_aluno);
CREATE INDEX idx_vendas_data_hora ON public.vendas (data_hora);
CREATE INDEX idx_itens_venda_id_venda ON public.itens_venda (id_venda);
CREATE INDEX idx_itens_venda_id_produto ON public.itens_venda (id_produto);
CREATE INDEX idx_recargas_id_aluno ON public.recargas (id_aluno);
CREATE INDEX idx_recargas_data_hora ON public.recargas (data_hora);
CREATE INDEX idx_alunos_nome_turma ON public.alunos (nome, turma);
CREATE INDEX idx_produtos_nome ON public.produtos (nome);
