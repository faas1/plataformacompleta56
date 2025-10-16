#!/bin/bash

# 🚀 SCRIPT DE SETUP - ZERO CRÉDITOS DO AGENT
# Este script configura a plataforma após importação do GitHub
# SEM GASTAR NENHUM CRÉDITO

echo "🚀 Iniciando setup da plataforma (0 créditos)..."
echo ""

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Função para verificar erros
check_error() {
    if [ $? -ne 0 ]; then
        echo -e "${RED}❌ Erro: $1${NC}"
        exit 1
    fi
}

# 1. Verificar se DATABASE_URL existe
echo "1️⃣ Verificando DATABASE_URL..."
if [ -z "$DATABASE_URL" ]; then
    echo -e "${RED}❌ DATABASE_URL não encontrado!${NC}"
    echo "   Crie o banco PostgreSQL via: Tools → Database → Create PostgreSQL Database"
    exit 1
fi
echo -e "${GREEN}✅ DATABASE_URL configurado${NC}"
echo ""

# 2. Criar tabelas do banco via Drizzle
echo "2️⃣ Criando tabelas do banco..."
npm run db:push
check_error "Falha ao criar tabelas"
echo -e "${GREEN}✅ Tabelas criadas com sucesso${NC}"
echo ""

# 3. Restaurar configurações da plataforma (se existir backup)
echo "3️⃣ Restaurando configurações da plataforma..."
if [ -f "BACKUP_CONFIGS.json" ]; then
    node -e "
    const fs = require('fs');
    const backup = JSON.parse(fs.readFileSync('BACKUP_CONFIGS.json', 'utf8'));
    
    if (backup.pluggy) {
        fs.writeFileSync('credentials.json', JSON.stringify(backup.pluggy, null, 2));
        console.log('✅ Credenciais Pluggy restauradas');
    }
    
    if (backup.automation) {
        fs.writeFileSync('automation-state.json', JSON.stringify(backup.automation, null, 2));
        console.log('✅ Estado de automação restaurado');
    }
    "
    echo -e "${GREEN}✅ Configurações restauradas${NC}"
else
    echo -e "${YELLOW}⚠️  BACKUP_CONFIGS.json não encontrado - usando configs padrão${NC}"
fi
echo ""

# 4. Restaurar dados do banco (se existir backup)
echo "4️⃣ Verificando backup do banco..."
if [ -f "backup_database.sql" ]; then
    echo "   Restaurando dados do banco..."
    psql $DATABASE_URL < backup_database.sql
    check_error "Falha ao restaurar banco"
    echo -e "${GREEN}✅ Dados do banco restaurados${NC}"
else
    echo -e "${YELLOW}⚠️  backup_database.sql não encontrado - iniciando com banco vazio${NC}"
fi
echo ""

# 5. Criar arquivo .replit se não existir
echo "5️⃣ Verificando configuração do Replit..."
if [ ! -f ".replit" ]; then
    cat > .replit << 'EOF'
modules = ["nodejs-20", "web", "bash"]
[agent]
expertMode = true

[nix]
channel = "stable-25_05"
EOF
    echo -e "${GREEN}✅ Arquivo .replit criado${NC}"
else
    echo -e "${GREEN}✅ Arquivo .replit já existe${NC}"
fi
echo ""

# 6. Verificar e criar .gitignore
echo "6️⃣ Verificando .gitignore..."
if [ ! -f ".gitignore" ]; then
    cat > .gitignore << 'EOF'
# Dependencies
node_modules/

# Build
dist/
build/

# Environment
.env
.env.local

# Development
.vite/

# IDE
.vscode/
.idea/

# OS
.DS_Store

# Logs
*.log

# Drizzle
drizzle/

# Git backups
.git.backup*/
.git.corrupted/
EOF
    echo -e "${GREEN}✅ .gitignore criado${NC}"
else
    echo -e "${GREEN}✅ .gitignore já existe${NC}"
fi
echo ""

# 7. Verificar secrets importantes
echo "7️⃣ Verificando secrets configurados..."
MISSING_SECRETS=()

if [ -z "$PLUGGY_CLIENT_ID" ]; then
    MISSING_SECRETS+=("PLUGGY_CLIENT_ID")
fi

if [ -z "$PLUGGY_CLIENT_SECRET" ]; then
    MISSING_SECRETS+=("PLUGGY_CLIENT_SECRET")
fi

if [ ${#MISSING_SECRETS[@]} -gt 0 ]; then
    echo -e "${YELLOW}⚠️  Secrets faltando (configure via Tools → Secrets):${NC}"
    for secret in "${MISSING_SECRETS[@]}"; do
        echo "   - $secret"
    done
else
    echo -e "${GREEN}✅ Todos os secrets principais configurados${NC}"
fi
echo ""

# 8. Testar conexão com banco
echo "8️⃣ Testando conexão com banco..."
node -e "
const { Pool } = require('pg');
const pool = new Pool({ connectionString: process.env.DATABASE_URL });

pool.query('SELECT NOW()', (err, res) => {
    if (err) {
        console.error('❌ Erro ao conectar:', err.message);
        process.exit(1);
    }
    console.log('✅ Conexão com banco OK');
    pool.end();
});
" 2>/dev/null
check_error "Falha na conexão com banco"
echo ""

# 9. Exibir resumo
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}✅ SETUP COMPLETO - 0 CRÉDITOS GASTOS!${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📋 Checklist:"
echo "   ✅ Banco de dados configurado"
echo "   ✅ Tabelas criadas"
echo "   ✅ Configurações restauradas"
echo "   ✅ .replit e .gitignore ok"
echo ""

if [ ${#MISSING_SECRETS[@]} -gt 0 ]; then
    echo -e "${YELLOW}⚠️  AÇÃO NECESSÁRIA:${NC}"
    echo "   Configure os secrets faltando via Tools → Secrets"
    echo ""
fi

echo "🚀 Para iniciar a aplicação:"
echo "   npm run dev"
echo ""
echo "📚 Para validar tudo está ok:"
echo "   bash validar-setup.sh"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
