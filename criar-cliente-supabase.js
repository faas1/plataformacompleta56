#!/usr/bin/env node

import { createClient } from '@supabase/supabase-js';
import bcrypt from 'bcryptjs';

const SUPABASE_URL = process.env.REACT_APP_SUPABASE_URL;
const SUPABASE_KEY = process.env.REACT_APP_SUPABASE_ANON_KEY;

const supabase = createClient(SUPABASE_URL, SUPABASE_KEY);

console.log('\n🚀 CRIAR CLIENTE NO SUPABASE\n');

async function criarCliente() {
  const email = 'email23@teste.com';
  const senha = 'senha1234';
  const nome = 'teste';
  
  // Gerar hash bcrypt
  console.log('🔐 Gerando hash bcrypt...');
  const senhaHash = bcrypt.hashSync(senha, 10);
  console.log('✅ Hash gerado:', senhaHash);
  console.log('');
  
  // Inserir no Supabase
  console.log('📤 Inserindo cliente no Supabase...');
  
  const { data, error } = await supabase
    .from('admins')
    .insert([
      {
        id: '2b26df47-16ec-40fb-81f2-0a2b227765dc',
        email: email,
        senha: senhaHash,
        nome: nome,
        ativo: true,
        supabase_url: null,
        supabase_anon_key: null
      }
    ])
    .select();
  
  if (error) {
    console.log('❌ Erro ao inserir:', error.message);
    console.log('   Código:', error.code);
    console.log('');
    
    // Se for erro de duplicata, tentar atualizar
    if (error.code === '23505') {
      console.log('⚠️  Cliente já existe! Atualizando senha...');
      
      const { data: updateData, error: updateError } = await supabase
        .from('admins')
        .update({ senha: senhaHash, ativo: true })
        .eq('email', email)
        .select();
      
      if (updateError) {
        console.log('❌ Erro ao atualizar:', updateError.message);
        return;
      }
      
      console.log('✅ Senha atualizada com sucesso!');
      console.log('📋 Cliente:', updateData[0]);
    }
    return;
  }
  
  console.log('✅ Cliente criado com sucesso!');
  console.log('');
  console.log('📋 Dados do cliente:');
  console.log('   ID:', data[0].id);
  console.log('   Email:', data[0].email);
  console.log('   Nome:', data[0].nome);
  console.log('   Ativo:', data[0].ativo);
  console.log('');
  
  // Testar login
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('🧪 TESTANDO LOGIN...');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
  
  const { data: loginData, error: loginError } = await supabase
    .rpc('verificar_login', { 
      p_email: email, 
      p_senha: senha 
    });
  
  if (loginError) {
    console.log('❌ Erro ao testar login:', loginError.message);
    return;
  }
  
  console.log('📊 Resultado do login:');
  console.log(JSON.stringify(loginData, null, 2));
  console.log('');
  
  if (loginData && loginData[0] && loginData[0].sucesso) {
    console.log('🎉 SUCESSO! Login funcionando perfeitamente!');
    console.log('');
    console.log('✅ Agora você pode fazer login com:');
    console.log('   Email: email23@teste.com');
    console.log('   Senha: senha1234');
  } else {
    console.log('❌ Login ainda falhou. Verifique se a função verificar_login está correta.');
  }
}

criarCliente().catch(console.error);
