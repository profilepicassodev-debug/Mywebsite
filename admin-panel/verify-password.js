const bcrypt = require('bcryptjs');

const password = 'TheXL@Gym2024!Secure';

// Generate new hash
bcrypt.hash(password, 10).then(newHash => {
  console.log('Generated Hash:');
  console.log(newHash);
  console.log('\nHash Length:', newHash.length);
  
  // Verify it works
  bcrypt.compare(password, newHash).then(result => {
    console.log('\nVerification Result:', result ? '✅ PASS' : '❌ FAIL');
    
    if (result) {
      console.log('\n✅ Use this hash in src/lib/auth.ts:');
      console.log(`password: '${newHash}',`);
    }
  });
});
