#!/usr/bin/env node

/**
 * Script para testar login direto no Supabase
 * Uso: node testar-login.js
 */

import { createClient } from '@supabase/supabase-js';
import bcrypt from 'bcryptjs';

const SUPABASE_URL = process.env.REACT_APP_SUPABASE_URL;
const SUPABASE_KEY = process.env.REACT_APP_SUPABASE_ANON_KEY;

if (!SUPABASE_URL || !SUPABASE_KEY) {
  console.error('❌ Erro: Variáveis de ambiente não configuradas');
  console.log('REACT_APP_SUPABASE_URL:', SUPABASE_URL ? '✅ OK' : '❌ Faltando');
  console.log('REACT_APP_SUPABASE_ANON_KEY:', SUPABASE_KEY ? '✅ OK' : '❌ Faltando');
  process.exit(1);
}

const supabase = createClient(SUPABASE_URL, SUPABASE_KEY);

console.log('\n🔍 TESTE DE LOGIN - Diagnóstico Completo\n');
console.log('📡 Supabase URL:', SUPABASE_URL);
console.log('');

async function testarLogin() {
  const email = 'email23@teste.com';
  const senha = 'senha1234';
  
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('TESTE 1: Verificar se admin existe na tabela');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
  
  const { data: adminData, error: adminError } = await supabase
    .from('admins')
    .select('*')
    .eq('email', email);
  
  if (adminError) {
    console.log('❌ Erro ao buscar admin:', adminError.message);
    return;
  }
  
  if (!adminData || adminData.length === 0) {
    console.log('❌ Admin não encontrado no banco!');
    return;
  }
  
  if (adminData.length > 1) {
    console.log('⚠️  PROBLEMA: Existem', adminData.length, 'registros com esse email!');
    console.log('');
    console.log('Registros duplicados:');
    adminData.forEach((admin, index) => {
      console.log(`   [${index + 1}] ID: ${admin.id}, Nome: ${admin.nome}, Ativo: ${admin.ativo}`);
    });
    console.log('');
    console.log('🔧 SOLUÇÃO: Delete os registros duplicados no Supabase!');
    console.log('');
    console.log('Execute este SQL no Supabase (mantém apenas o primeiro):');
    console.log('');
    adminData.forEach((admin, index) => {
      if (index > 0) {
        console.log(`DELETE FROM admins WHERE id = '${admin.id}';`);
      }
    });
    console.log('');
    console.log('Usando o primeiro registro para testes...');
    console.log('');
  }
  
  const admin = adminData[0];
  
  console.log('✅ Admin encontrado:');
  console.log('   ID:', admin.id);
  console.log('   Email:', admin.email);
  console.log('   Nome:', admin.nome);
  console.log('   Ativo:', admin.ativo);
  console.log('   Senha (hash):', admin.senha);
  console.log('');
  
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('TESTE 2: Verificar hash bcrypt localmente');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
  
  const senhaCorreta = bcrypt.compareSync(senha, admin.senha);
  console.log('   Senha testada:', senha);
  console.log('   Hash no banco:', admin.senha);
  console.log('   Resultado:', senhaCorreta ? '✅ SENHA CORRETA' : '❌ SENHA INCORRETA');
  console.log('');
  
  if (!senhaCorreta) {
    console.log('⚠️  PROBLEMA ENCONTRADO: O hash no banco não corresponde à senha!');
    console.log('');
    console.log('Gerando novo hash correto...');
    const novoHash = bcrypt.hashSync(senha, 10);
    console.log('');
    console.log('📋 Execute este SQL no Supabase para corrigir:');
    console.log('');
    console.log(`UPDATE admins SET senha = '${novoHash}' WHERE id = '${admin.id}';`);
    console.log('');
    return;
  }
  
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('TESTE 3: Verificar se a função verificar_login existe');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
  
  try {
    const { data: funcData, error: funcError } = await supabase
      .rpc('verificar_login', { 
        p_email: email, 
        p_senha: senha 
      });
    
    if (funcError) {
      console.log('❌ Erro ao chamar função verificar_login:', funcError.message);
      console.log('');
      console.log('🔧 SOLUÇÃO: A função verificar_login NÃO existe no Supabase!');
      console.log('');
      console.log('Execute o SQL do arquivo: SETUP_SUPABASE_OWNER.sql');
      console.log('Ou copie a função do GUIA_CRIAR_CLIENTES.md');
      console.log('');
      return;
    }
    
    console.log('✅ Função verificar_login executada com sucesso!');
    console.log('');
    console.log('📊 Resultado da função:');
    console.log(JSON.stringify(funcData, null, 2));
    console.log('');
    
    if (funcData && funcData.length > 0 && funcData[0].sucesso) {
      console.log('🎉 SUCESSO! O login está funcionando corretamente!');
      console.log('');
      console.log('Se ainda não funciona na interface, reinicie o servidor:');
      console.log('   1. Pare o workflow "Dev Server"');
      console.log('   2. Inicie novamente');
    } else {
      console.log('❌ A função retornou falha no login');
      console.log('   Isso pode indicar problema na função SQL');
    }
    
  } catch (error) {
    console.log('❌ Erro inesperado:', error.message);
  }
}

testarLogin().then(() => {
  console.log('\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('✅ Diagnóstico completo!');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
  process.exit(0);
}).catch(error => {
  console.error('\n❌ Erro fatal:', error);
  process.exit(1);
});
