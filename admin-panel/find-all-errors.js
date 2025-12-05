const { execSync } = require('child_process');
const fs = require('fs');

console.log('=== Running TypeScript Type Check (noEmit) ===\n');

try {
  execSync('npx tsc --noEmit', { 
    encoding: 'utf-8',
    cwd: __dirname,
    stdio: 'pipe'
  });
  
  console.log('✅ No TypeScript errors found!');
  
} catch (error) {
  const output = error.stdout || error.stderr || '';
  
  // Save to file
  fs.writeFileSync('typescript-errors.txt', output);
  
  // Parse errors
  const lines = output.split('\n');
  const errors = [];
  
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    if (line.includes('error TS')) {
      errors.push({
        line: line,
        context: lines.slice(Math.max(0, i-1), Math.min(lines.length, i+3)).join('\n')
      });
    }
  }
  
  console.log(`❌ Found ${errors.length} TypeScript errors\n`);
  console.log('First 10 errors:\n');
  
  errors.slice(0, 10).forEach((err, idx) => {
    console.log(`\n--- Error ${idx + 1} ---`);
    console.log(err.context);
  });
  
  console.log(`\n\nFull error log saved to: typescript-errors.txt`);
  console.log(`Total errors: ${errors.length}`);
}
