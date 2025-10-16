#!/bin/bash

# 🎯 SCRIPT DE IMPORTAÇÃO EM 0 CRÉDITOS
# Execute este script após importar do GitHub (sem usar o Agent)

echo "🚀 Iniciando setup da plataforma ExecutiveAI Pro..."
echo ""

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Passo 1: Instalar dependências
echo -e "${YELLOW}📦 Passo 1/3: Instalando dependências...${NC}"
npm install
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Dependências instaladas com sucesso!${NC}"
else
    echo "❌ Erro ao instalar dependências"
    exit 1
fi
echo ""

# Passo 2: Criar tabelas do banco
echo -e "${YELLOW}🗄️  Passo 2/3: Criando tabelas do banco de dados...${NC}"
npm run db:push
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Tabelas criadas com sucesso!${NC}"
else
    echo "❌ Erro ao criar tabelas"
    exit 1
fi
echo ""

# Passo 3: Informações finais
echo -e "${GREEN}🎉 Setup concluído com sucesso!${NC}"
echo ""
echo "📋 Próximos passos:"
echo ""
echo "1. Configure o Workflow manualmente:"
echo "   - Tools → Workflows → + New Workflow"
echo "   - Name: Dev Server"
echo "   - Command: npm run dev"
echo "   - Port: 5000"
echo "   - Save e Run"
echo ""
echo "2. Acesse: http://localhost:5000"
echo ""
echo "3. Login padrão:"
echo "   - Email: admin@empresa.com"
echo "   - Senha: 123456"
echo ""
echo "4. Configure credenciais (opcional):"
echo "   - Pluggy: /faturamento → Configurações"
echo "   - Supabase: /configuracoes"
echo "   - Google Calendar: /configuracoes"
echo ""
echo -e "${GREEN}💰 Créditos gastos: 0${NC}"
echo ""
