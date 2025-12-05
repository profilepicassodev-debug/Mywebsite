const { execSync } = require('child_process');
const fs = require('fs');

console.log('=== TypeScript Type Check ===\n');

try {
  const output = execSync('npx tsc --noEmit --pretty false', { 
    encoding: 'utf-8',
    cwd: __dirname,
    stdio: ['pipe', 'pipe', 'pipe']
  });
  
  console.log(output || 'No type errors found!');
  fs.writeFileSync('type-check-success.txt', output || 'SUCCESS');
  
} catch (error) {
  console.log('Type errors found:\n');
  const errors = error.stdout || error.stderr || error.message;
  console.log(errors);
  fs.writeFileSync('type-check-errors.txt', errors);
  
  // Extract just the error lines
  const lines = errors.split('\n');
  const errorLines = lines.filter(line => 
    line.includes('error TS') || 
    line.includes('.tsx') || 
    line.includes('.ts') ||
    line.includes('Type error')
  ).slice(0, 20);
  
  console.log('\n=== Summary (first 20 errors) ===');
  errorLines.forEach(line => console.log(line));
}
