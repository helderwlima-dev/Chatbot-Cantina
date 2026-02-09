# Cantina Manager

Um sistema de gestão de contas de alunos para cantinas escolares, focado em agilidade no PDV e uso em dispositivos móveis. Desenvolvido com Next.js (React) no frontend, Next.js API Routes no backend e Supabase como banco de dados, pronto para deploy na Vercel.

## Objetivo do Sistema

Substituir cadernos de fiado e programas antigos, controlando exclusivamente alunos com conta (crédito/fiado).

## Tecnologias Utilizadas

*   **Frontend**: Next.js (React), TypeScript, Tailwind CSS
*   **Backend**: Next.js API Routes
*   **Banco de Dados**: Supabase (PostgreSQL)
*   **Autenticação**: Supabase Auth
*   **Deploy**: Vercel
*   **IA (estrutura futura)**: Google Gemini API (`@google/genai`)

## Funcionalidades Principais

*   **Gestão de Alunos**: Cadastro, edição, listagem e desativação de alunos.
*   **Gestão de Produtos**: Cadastro, edição, listagem e desativação de produtos.
*   **Ponto de Venda (PDV)**:
    *   Busca de aluno com autocomplete.
    *   Exibição de saldo, limites (diário/mensal) e alerta de saldo baixo.
    *   Seleção rápida de produtos e carrinho dinâmico.
    *   Lançamento de vendas com lógica automática para "crédito" ou "fiado".
    *   Verificação de limites diário/mensal antes da venda.
*   **Recargas**: Adição de crédito ao saldo do aluno com registro de forma de pagamento.
*   **Cancelamento de Vendas**: Invalida uma venda e estorna o saldo se for "crédito".
*   **Relatórios**: Vendas por período, recargas por período, saldo atual de alunos, total fiado em aberto.
*   **Exportação CSV**: Download de relatórios de vendas e recargas.
*   **Autenticação**: Login simples via Supabase Auth.
*   **Responsividade**: Otimizado para uso em celular.

## Modelo de Dados (Supabase)

O banco de dados Supabase (PostgreSQL) utiliza as seguintes tabelas:

*   **`alunos`**:
    *   `id` (uuid, PK)
    *   `nome` (text, obrigatório)
    *   `turma` (text)
    *   `codigo` (text, opcional, ex: RA)
    *   `saldo_atual` (numeric, default 0)
    *   `limite_diario` (numeric, default 0)
    *   `limite_mensal` (numeric, default 0)
    *   `permite_fiado` (boolean, default true)
    *   `saldo_baixo_limite` (numeric, default 10)
    *   `ativo` (boolean, default true)
    *   `created_at`, `updated_at` (timestamps)

*   **`produtos`**:
    *   `id` (uuid, PK)
    *   `nome` (text)
    *   `preco` (numeric)
    *   `ativo` (boolean, default true)
    *   `created_at`, `updated_at` (timestamps)

*   **`vendas`**:
    *   `id` (uuid, PK)
    *   `id_aluno` (uuid, FK para `alunos.id`)
    *   `data_hora` (timestamp)
    *   `valor_total` (numeric)
    *   `tipo` (text, 'credito' ou 'fiado')
    *   `status` (text, 'normal' ou 'cancelada')
    *   `usuario_criou` (text)
    *   `created_at`, `updated_at` (timestamps)

*   **`itens_venda`**:
    *   `id` (uuid, PK)
    *   `id_venda` (uuid, FK para `vendas.id`)
    *   `id_produto` (uuid, FK para `produtos.id`)
    *   `quantidade` (integer)
    *   `valor_unitario` (numeric)
    *   `created_at`, `updated_at` (timestamps)

*   **`recargas`**:
    *   `id` (uuid, PK)
    *   `id_aluno` (uuid, FK para `alunos.id`)
    *   `data_hora` (timestamp)
    *   `valor` (numeric)
    *   `forma` (text, 'pix', 'dinheiro', 'cartao')
    *   `usuario_criou` (text)
    *   `created_at`, `updated_at` (timestamps)

## Configuração do Projeto

### 1. Supabase Setup

1.  **Crie um projeto Supabase**: Acesse [Supabase](https://supabase.com/) e crie um novo projeto.
2.  **Crie as Tabelas**: Vá para o "SQL Editor" no seu projeto Supabase e execute o conteúdo do arquivo `schema.sql` (disponível neste projeto) para criar todas as tabelas e configurar as RLS policies e triggers de `updated_at`.
3.  **Obtenha suas Chaves**: No seu projeto Supabase, vá em "Settings" > "API" e copie a `Project URL` e a `anon public` key.

### 2. Variáveis de Ambiente

Crie um arquivo `.env.local` na raiz do seu projeto com as seguintes variáveis:

```
NEXT_PUBLIC_SUPABASE_URL="SUA_SUPABASE_PROJECT_URL"
NEXT_PUBLIC_SUPABASE_ANON_KEY="SUA_SUPABASE_ANON_PUBLIC_KEY"
NEXT_PUBLIC_GEMINI_API_KEY="SUA_CHAVE_API_GEMINI_AQUI" # Necessário apenas para futuras integrações Gemini
```

### 3. Instalação de Dependências

```bash
npm install next react react-dom @supabase/supabase-js @headlessui/react @heroicons/react recharts d3
```

### 4. Rodar Localmente

```bash
npm run dev
```

Abra [http://localhost:3000](http://localhost:3000) no seu navegador. Você será redirecionado para a tela de login.

## Deploy na Vercel

1.  **Crie um repositório Git**: Inicie um novo repositório Git e faça commit do seu código.
2.  **Conecte à Vercel**: Vá para [Vercel](https://vercel.com/), crie uma conta (se ainda não tiver) e importe seu repositório Git.
3.  **Configure Variáveis de Ambiente**: Durante a configuração do projeto na Vercel, adicione as mesmas variáveis de ambiente (`NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, `NEXT_PUBLIC_GEMINI_API_KEY`) que você usou no `.env.local`.
4.  **Deploy**: Confirme o deploy. A Vercel detectará que é um projeto Next.js e fará o build e deploy automaticamente.

## Estrutura para Chat/IA Interna (Gemini)

A rota `/api/chat-assistente.ts` está preparada para futuras integrações com o modelo `gemini-2.5-flash`.

```typescript
// pages/api/chat-assistente.ts
import { GoogleGenAI } from '@google/genai';
import type { NextApiRequest, NextApiResponse } from 'next';

// This is where you would initialize the GoogleGenAI client.
// Ensure NEXT_PUBLIC_GEMINI_API_KEY is set in your environment variables.
const ai = new GoogleGenAI({ apiKey: process.env.NEXT_PUBLIC_GEMINI_API_KEY as string });

export default async function handler(req: NextApiRequest, res: NextApiResponse) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method Not Allowed' });
  }

  const { message, id_aluno } = req.body;

  if (!message) {
    return res.status(400).json({ error: 'Message is required' });
  }

  try {
    // === FUTURA INTEGRAÇÃO COM GEMINI 2.5 FLASH ===
    // Aqui você adicionaria a lógica para chamar o modelo Gemini.
    // Por exemplo:
    /*
    const prompt = id_aluno ? `Sobre o aluno ${id_aluno}, me diga: ${message}` : message;
    const response = await ai.models.generateContent({
      model: "gemini-2.5-flash-preview", // Ou o modelo específico que você deseja usar
      contents: prompt,
      // Você pode adicionar configurações adicionais aqui, como systemInstruction, tools, etc.
      config: {
        // Exemplo: systemInstruction: "Você é um assistente de cantina escolar."
      },
    });

    const geminiResponseText = response.text; // Acessa diretamente a propriedade text
    */
    // === FIM DA INTEGRAÇÃO FUTURA ===

    // Por enquanto, retorna uma resposta mock ou uma mensagem indicando que a IA será integrada.
    res.status(200).json({
      response: `Olá! A integração com o assistente Gemini está pronta para ser implementada aqui. Sua mensagem: "${message}" (aluno: ${id_aluno || 'não especificado'})`,
      gemini_integration_status: 'placeholder_ready',
    });

  } catch (error) {
    console.error('Erro ao chamar o assistente Gemini (placeholder):', error);
    res.status(500).json({ error: 'Erro interno do servidor ao processar a solicitação da IA.' });
  }
}
```

---

**Observações Importantes:**

*   **Autenticação**: O sistema usa autenticação básica do Supabase. Em um ambiente de produção, você pode querer implementar controle de acesso mais granular (roles, permissions) para diferentes tipos de usuários (caixa, administrador).
*   **Transações**: As operações de venda e recarga nas API Routes utilizam transações de banco de dados para garantir a consistência dos dados, especialmente na atualização de saldo e criação de registros relacionados.
*   **Tratamento de Erros**: As API Routes possuem tratamento de erros básico. Para uma aplicação robusta, considere implementar um sistema de log e mensagens de erro mais detalhadas.
*   **UI/UX**: O foco na rapidez para o PDV e responsividade móvel foi priorizado na construção das telas e componentes, utilizando Tailwind CSS para uma estética limpa e funcional.

Divirta-se gerenciando sua cantina!
