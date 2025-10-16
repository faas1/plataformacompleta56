#!/bin/bash

# 🔍 SCRIPT DE VALIDAÇÃO - Verifica se tudo foi preservado

echo "🔍 Validando setup da plataforma..."
echo ""

# Cores
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

ERRORS=0
WARNINGS=0

# 1. Verificar estrutura de diretórios
echo "1️⃣ Verificando estrutura de diretórios..."
REQUIRED_DIRS=("src" "server" "shared")
for dir in "${REQUIRED_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo -e "   ${GREEN}✅${NC} $dir/"
    else
        echo -e "   ${RED}❌${NC} $dir/ - FALTANDO!"
        ((ERRORS++))
    fi
done
echo ""

# 2. Verificar arquivos críticos
echo "2️⃣ Verificando arquivos críticos..."
REQUIRED_FILES=(
    "package.json"
    "vite.config.ts"
    "server/index.ts"
    "shared/db-schema.ts"
    "drizzle.config.ts"
    ".replit"
    ".gitignore"
)
for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo -e "   ${GREEN}✅${NC} $file"
    else
        echo -e "   ${RED}❌${NC} $file - FALTANDO!"
        ((ERRORS++))
    fi
done
echo ""

# 3. Verificar dependências instaladas
echo "3️⃣ Verificando dependências npm..."
if [ -d "node_modules" ]; then
    PKG_COUNT=$(ls node_modules | wc -l)
    if [ $PKG_COUNT -gt 500 ]; then
        echo -e "   ${GREEN}✅${NC} node_modules/ ($PKG_COUNT pacotes)"
    else
        echo -e "   ${YELLOW}⚠️${NC}  node_modules/ ($PKG_COUNT pacotes) - Execute: npm install"
        ((WARNINGS++))
    fi
else
    echo -e "   ${RED}❌${NC} node_modules/ não existe - Execute: npm install"
    ((ERRORS++))
fi
echo ""

# 4. Verificar DATABASE_URL
echo "4️⃣ Verificando banco de dados..."
if [ -n "$DATABASE_URL" ]; then
    echo -e "   ${GREEN}✅${NC} DATABASE_URL configurado"
    
    # Testar conexão
    node -e "
    const { Pool } = require('pg');
    const pool = new Pool({ connectionString: process.env.DATABASE_URL });
    pool.query('SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '\''public'\''', (err, res) => {
        if (err) {
            console.error('   ❌ Erro ao conectar:', err.message);
            process.exit(1);
        }
        const count = res.rows[0].count;
        if (count >= 10) {
            console.log('   ✅ Banco contém', count, 'tabelas');
        } else {
            console.log('   ⚠️  Banco contém apenas', count, 'tabelas - Execute: npm run db:push');
        }
        pool.end();
    });
    " 2>/dev/null || {
        echo -e "   ${RED}❌${NC} Erro ao testar conexão com banco"
        ((ERRORS++))
    }
else
    echo -e "   ${RED}❌${NC} DATABASE_URL não configurado"
    echo "      Crie via: Tools → Database → Create PostgreSQL Database"
    ((ERRORS++))
fi
echo ""

# 5. Verificar secrets opcionais
echo "5️⃣ Verificando secrets (opcionais)..."
OPTIONAL_SECRETS=(
    "PLUGGY_CLIENT_ID"
    "PLUGGY_CLIENT_SECRET"
    "REACT_APP_SUPABASE_URL"
    "REACT_APP_SUPABASE_ANON_KEY"
)

for secret in "${OPTIONAL_SECRETS[@]}"; do
    if [ -n "${!secret}" ]; then
        echo -e "   ${GREEN}✅${NC} $secret"
    else
        echo -e "   ${YELLOW}⚠️${NC}  $secret não configurado (pode configurar depois)"
    fi
done
echo ""

# 6. Verificar arquivos de configuração da plataforma
echo "6️⃣ Verificando configurações da plataforma..."
if [ -f "credentials.json" ]; then
    echo -e "   ${GREEN}✅${NC} credentials.json (Pluggy)"
else
    echo -e "   ${YELLOW}⚠️${NC}  credentials.json não encontrado (será criado ao configurar Pluggy)"
    ((WARNINGS++))
fi

if [ -f "automation-state.json" ]; then
    echo -e "   ${GREEN}✅${NC} automation-state.json"
else
    echo -e "   ${YELLOW}⚠️${NC}  automation-state.json não encontrado (será criado ao usar automações)"
    ((WARNINGS++))
fi
echo ""

# 7. Verificar workflow
echo "7️⃣ Verificando workflow..."
if [ -f ".replit" ] && grep -q "npm run dev" .replit 2>/dev/null; then
    echo -e "   ${GREEN}✅${NC} Workflow configurado no .replit"
else
    echo -e "   ${YELLOW}⚠️${NC}  Configure workflow manualmente ou via UI"
    ((WARNINGS++))
fi
echo ""

# 8. Verificar build config
echo "8️⃣ Verificando package.json scripts..."
REQUIRED_SCRIPTS=("dev" "build" "start" "db:push")
for script in "${REQUIRED_SCRIPTS[@]}"; do
    if grep -q "\"$script\"" package.json; then
        echo -e "   ${GREEN}✅${NC} npm run $script"
    else
        echo -e "   ${RED}❌${NC} npm run $script - FALTANDO!"
        ((ERRORS++))
    fi
done
echo ""

# 9. Testar TypeScript
echo "9️⃣ Verificando TypeScript..."
if [ -f "tsconfig.json" ]; then
    echo -e "   ${GREEN}✅${NC} tsconfig.json existe"
    # Teste rápido de compilação
    npx tsc --noEmit --skipLibCheck 2>&1 | head -5 | while read line; do
        if [[ $line == *"error"* ]]; then
            echo -e "   ${YELLOW}⚠️${NC}  $line"
        fi
    done
else
    echo -e "   ${RED}❌${NC} tsconfig.json - FALTANDO!"
    ((ERRORS++))
fi
echo ""

# 10. Verificar Vite config
echo "🔟 Verificando Vite config..."
if grep -q "allowedHosts.*true" vite.config.ts 2>/dev/null; then
    echo -e "   ${GREEN}✅${NC} vite.config.ts com allowedHosts: true (Replit proxy ok)"
else
    echo -e "   ${RED}❌${NC} vite.config.ts sem allowedHosts: true"
    echo "      O frontend não funcionará no Replit!"
    ((ERRORS++))
fi
echo ""

# RESUMO FINAL
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✅ VALIDAÇÃO COMPLETA - TUDO OK!${NC}"
    echo ""
    echo "🚀 Plataforma 100% preservada e pronta para uso!"
    echo ""
    echo "Para iniciar:"
    echo "   npm run dev"
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}⚠️  VALIDAÇÃO COM AVISOS ($WARNINGS warnings)${NC}"
    echo ""
    echo "A plataforma está funcional, mas alguns itens opcionais não estão configurados."
    echo "Você pode configurá-los depois conforme necessário."
else
    echo -e "${RED}❌ VALIDAÇÃO FALHOU ($ERRORS erros, $WARNINGS warnings)${NC}"
    echo ""
    echo "Corrija os erros acima antes de prosseguir."
    echo "Consulte: GUIA_EXPORTACAO_SEM_CREDITOS.md"
fi
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

exit $ERRORS
