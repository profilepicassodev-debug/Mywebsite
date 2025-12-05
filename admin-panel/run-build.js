const { execSync } = require('child_process');

try {
  console.log('Starting build...');
  const output = execSync('npm run build', { 
    encoding: 'utf-8',
    stdio: 'pipe',
    cwd: __dirname
  });
  console.log(output);
  console.log('\n✓ BUILD SUCCESSFUL!');
  process.exit(0);
} catch (error) {
  console.log('BUILD FAILED!');
  console.log(error.stdout || '');
  console.log(error.stderr || '');
  console.log(error.message || '');
  process.exit(1);
}
