const { execSync } = require('child_process');
const fs = require('fs');

console.log('=== DEPLOYMENT STATUS CHECK ===\n');

try {
  // Check if vercel is installed
  const version = execSync('vercel --version', { encoding: 'utf-8' });
  console.log(`Vercel CLI Version: ${version.trim()}\n`);
  
  // Try to get deployment status
  console.log('Attempting deployment...\n');
  const output = execSync('vercel --prod --yes', { 
    encoding: 'utf-8',
    cwd: __dirname,
    stdio: ['pipe', 'pipe', 'pipe']
  });
  
  console.log(output);
  fs.writeFileSync('deployment-success.txt', output);
  console.log('\n✅ DEPLOYMENT COMPLETED SUCCESSFULLY!');
  
} catch (error) {
  console.log('\n❌ DEPLOYMENT FAILED!');
  console.log('\nSTDOUT:', error.stdout || 'none');
  console.log('\nSTDERR:', error.stderr || 'none');
  
  const errorOutput = `
STDOUT:
${error.stdout || 'none'}

STDERR:
${error.stderr || 'none'}

MESSAGE:
${error.message || 'none'}
`;
  
  fs.writeFileSync('deployment-error.txt', errorOutput);
  console.log('\n Error details saved to deployment-error.txt');
  process.exit(1);
}
