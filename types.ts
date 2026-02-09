export interface Aluno {
  id: string;
  nome: string;
  turma: string;
  codigo: string | null;
  saldo_atual: number;
  limite_diario: number;
  limite_mensal: number;
  permite_fiado: boolean;
  saldo_baixo_limite: number;
  ativo: boolean;
  created_at?: string;
  updated_at?: string;
  // Computed property for UI
  is_saldo_baixo?: boolean;
}

export interface Produto {
  id: string;
  nome: string;
  preco: number;
  ativo: boolean;
  created_at?: string;
  updated_at?: string;
}

export type TipoVenda = 'credito' | 'fiado';
export type StatusVenda = 'normal' | 'cancelada';

export interface Venda {
  id: string;
  id_aluno: string;
  data_hora: string;
  valor_total: number;
  tipo: TipoVenda;
  status: StatusVenda;
  usuario_criou: string; // Could be UUID later, using text for simplicity now
  created_at?: string;
  updated_at?: string;
  aluno_nome?: string; // Joined from aluno table for display
  aluno_turma?: string; // Joined from aluno table for display
}

export interface ItemVenda {
  id: string;
  id_venda: string;
  id_produto: string;
  quantidade: number;
  valor_unitario: number;
  created_at?: string;
  updated_at?: string;
  produto_nome?: string; // Joined from produto table for display
}

export type FormaRecarga = 'pix' | 'dinheiro' | 'cartao';

export interface Recarga {
  id: string;
  id_aluno: string;
  data_hora: string;
  valor: number;
  forma: FormaRecarga;
  usuario_criou: string; // Could be UUID later
  created_at?: string;
  updated_at?: string;
  aluno_nome?: string; // Joined from aluno table for display
  aluno_turma?: string; // Joined from aluno table for display
}

export interface CartItem extends Produto {
  quantity: number;
}

export interface ApiResponse<T> {
  data?: T;
  error?: string;
}

export type UserSession = {
  id: string;
  email: string;
  // Add other user properties if needed
};

// Generic interface for form props
export interface FormProps<T> {
  initialData?: T;
  onSubmit: (data: T) => Promise<void>;
  onCancel?: () => void;
  isLoading?: boolean;
}

export interface ChartDataPoint {
  date: string;
  value: number;
}
