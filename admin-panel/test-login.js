// Quick test to verify password hash works
const bcrypt = require('bcryptjs');

const password = 'admin123';
const hash = '$2b$10$xXMUJWkUAns6XsnV4jgXeufkbDPmvxI5fuj6qc2zBObjtepjYTvwe';

bcrypt.compare(password, hash).then(result => {
  console.log('Password verification test:');
  console.log('Password:', password);
  console.log('Hash:', hash);
  console.log('Match:', result ? '✅ YES' : '❌ NO');
  
  if (result) {
    console.log('\n✅ Login should work with:');
    console.log('   Email: admin@thexlgym.com');
    console.log('   Password: admin123');
  }
});
