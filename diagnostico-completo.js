#!/usr/bin/env node

import { createClient } from '@supabase/supabase-js';

const SUPABASE_URL = process.env.REACT_APP_SUPABASE_URL;
const SUPABASE_KEY = process.env.REACT_APP_SUPABASE_ANON_KEY;

const supabase = createClient(SUPABASE_URL, SUPABASE_KEY);

console.log('\n🔍 DIAGNÓSTICO COMPLETO DO SUPABASE\n');
console.log('📡 URL:', SUPABASE_URL);
console.log('🔑 Key:', SUPABASE_KEY.substring(0, 20) + '...');
console.log('');

async function diagnosticoCompleto() {
  
  // TESTE 1: Listar todas as tabelas disponíveis
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('TESTE 1: Quais tabelas existem?');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
  
  try {
    // Tentar acessar tabelas comuns
    const tabelas = ['admins', 'users', 'profiles', 'auth.users'];
    
    for (const tabela of tabelas) {
      const { data, error } = await supabase.from(tabela).select('*').limit(1);
      
      if (error) {
        console.log(`❌ ${tabela}: ${error.message}`);
      } else {
        console.log(`✅ ${tabela}: Acessível (${data.length} registros)`);
      }
    }
  } catch (error) {
    console.log('Erro:', error.message);
  }
  
  console.log('');
  
  // TESTE 2: Verificar se a tabela admins existe e tem dados
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('TESTE 2: A tabela admins tem dados?');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
  
  const { data: adminsData, error: adminsError, count } = await supabase
    .from('admins')
    .select('*', { count: 'exact' });
  
  if (adminsError) {
    console.log('❌ Erro ao acessar admins:', adminsError.message);
    console.log('   Código:', adminsError.code);
    console.log('   Detalhes:', adminsError.details);
    console.log('');
    console.log('🔧 CAUSA PROVÁVEL:');
    console.log('   - RLS (Row Level Security) está BLOQUEANDO o acesso');
    console.log('   - Ou a tabela não existe');
    console.log('');
    console.log('📝 SOLUÇÃO:');
    console.log('   Execute este SQL no Supabase SQL Editor:');
    console.log('');
    console.log('   ALTER TABLE admins DISABLE ROW LEVEL SECURITY;');
    console.log('');
  } else {
    console.log(`✅ Tabela admins acessível!`);
    console.log(`   Total de registros: ${count}`);
    console.log('');
    if (adminsData && adminsData.length > 0) {
      console.log('📋 Registros encontrados:');
      adminsData.forEach((admin, index) => {
        console.log(`   ${index + 1}. Email: ${admin.email}, Nome: ${admin.nome}, Ativo: ${admin.ativo}`);
      });
    }
  }
  
  console.log('');
  
  // TESTE 3: Testar a função verificar_login
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('TESTE 3: A função verificar_login existe?');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
  
  const { data: funcData, error: funcError } = await supabase
    .rpc('verificar_login', { 
      p_email: 'email23@teste.com', 
      p_senha: 'senha1234' 
    });
  
  if (funcError) {
    console.log('❌ Erro ao chamar verificar_login:', funcError.message);
    console.log('   Código:', funcError.code);
    console.log('');
    console.log('🔧 CAUSA: A função verificar_login não existe!');
    console.log('');
    console.log('📝 SOLUÇÃO:');
    console.log('   Execute o SQL do arquivo SETUP_SUPABASE_OWNER.sql');
    console.log('');
  } else {
    console.log('✅ Função verificar_login executada!');
    console.log('');
    console.log('📊 Resultado:');
    console.log(JSON.stringify(funcData, null, 2));
    
    if (funcData && funcData[0] && funcData[0].sucesso) {
      console.log('');
      console.log('🎉 LOGIN FUNCIONANDO! O problema deve ser no servidor.');
    } else {
      console.log('');
      console.log('❌ Login falhou - senha incorreta ou admin inativo');
    }
  }
  
  console.log('');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('✅ DIAGNÓSTICO COMPLETO');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
}

diagnosticoCompleto().catch(console.error);
