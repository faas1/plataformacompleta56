#!/usr/bin/env node

/**
 * Script para gerar hash bcrypt de senhas
 * Uso: node criar-senha-hash.js <senha>
 * Exemplo: node criar-senha-hash.js senha123
 */

import bcrypt from 'bcryptjs';

const senha = process.argv[2];

if (!senha) {
  console.error('❌ Erro: Forneça uma senha como argumento');
  console.log('Uso: node criar-senha-hash.js <senha>');
  console.log('Exemplo: node criar-senha-hash.js senha123');
  process.exit(1);
}

console.log('\n🔐 Gerando hash bcrypt...\n');

const hash = bcrypt.hashSync(senha, 10);

console.log('✅ Hash gerado com sucesso!');
console.log('\n📋 Copie este hash e atualize a coluna "senha" no Supabase:\n');
console.log(`${hash}`);
console.log('\n📝 SQL para atualizar no Supabase:');
console.log(`UPDATE admins SET senha = '${hash}' WHERE email = 'email23@teste.com';\n`);
