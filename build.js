#!/usr/bin/env node

/**
 * Resume Cannon Build Script
 * 
 * This script processes the HTML file to inject environment variables
 * and prepares the site for deployment to Netlify.
 */

const fs = require('fs');
const path = require('path');

// Environment variables to inject (prefixed with GATSBY_ for Netlify)
const ENV_VARS = [
    'GATSBY_SUPABASE_URL',
    'GATSBY_SUPABASE_ANON_KEY', 
    'GATSBY_STRIPE_PUBLIC_KEY'
];

function validateEnvironment() {
    console.log('🔍 Validating environment variables...');
    
    const missing = ENV_VARS.filter(varName => !process.env[varName]);
    
    if (missing.length > 0) {
        console.error('❌ Missing required environment variables:');
        missing.forEach(varName => console.error(`  - ${varName}`));
        console.error('\nPlease set these environment variables before building.');
        process.exit(1);
    }
    
    console.log('✅ All required environment variables are set');
}

function injectEnvironmentVariables() {
    console.log('📝 Injecting environment variables into HTML...');
    
    const inputFile = 'resume-cannon.html';
    const outputFile = 'dist/index.html';
    
    // Create dist directory if it doesn't exist
    if (!fs.existsSync('dist')) {
        fs.mkdirSync('dist');
    }
    
    // Read the source HTML file
    let htmlContent = fs.readFileSync(inputFile, 'utf8');
    
    // Replace environment variable placeholders
    ENV_VARS.forEach(varName => {
        const placeholder = `{{${varName}}}`;
        const value = process.env[varName] || '';
        
        // Replace all occurrences
        htmlContent = htmlContent.replace(new RegExp(placeholder, 'g'), value);
        
        console.log(`  ✓ ${varName}: ${value.substring(0, 20)}...`);
    });
    
    // Write the processed HTML to dist directory
    fs.writeFileSync(outputFile, htmlContent);
    
    console.log(`✅ Built file written to: ${outputFile}`);
}

function processNetlifyConfig() {
    console.log('⚙️  Processing netlify.toml...');
    
    const inputFile = 'netlify.toml';
    const outputFile = 'dist/_netlify.toml';
    
    // Read the source netlify.toml file
    let configContent = fs.readFileSync(inputFile, 'utf8');
    
    // Replace environment variable placeholders
    ENV_VARS.forEach(varName => {
        const placeholder = `{{${varName}}}`;
        const value = process.env[varName] || '';
        configContent = configContent.replace(new RegExp(placeholder, 'g'), value);
    });
    
    // Write the processed config to dist directory
    fs.writeFileSync(outputFile, configContent);
    
    console.log('✅ Netlify config processed');
}

function copyStaticFiles() {
    console.log('📂 Copying static files...');
    
    // Files to copy to dist directory
    const staticFiles = [
        'README.md',
        'CLAUDE.md'
    ];
    
    staticFiles.forEach(file => {
        if (fs.existsSync(file)) {
            fs.copyFileSync(file, `dist/${file}`);
            console.log(`  ✓ Copied ${file}`);
        }
    });
    
    console.log('✅ Static files copied');
}

function generateBuildInfo() {
    const buildInfo = {
        timestamp: new Date().toISOString(),
        version: process.env.npm_package_version || '1.0.0',
        environment: process.env.NODE_ENV || 'production',
        supabaseUrl: process.env.GATSBY_SUPABASE_URL || 'not-set',
        buildId: process.env.NETLIFY_BUILD_ID || 'local-build'
    };
    
    fs.writeFileSync('dist/build-info.json', JSON.stringify(buildInfo, null, 2));
    console.log('✅ Build info generated');
}

function main() {
    console.log('🚀 Starting Resume Cannon build process...\n');
    
    try {
        validateEnvironment();
        injectEnvironmentVariables();
        processNetlifyConfig();
        copyStaticFiles();
        generateBuildInfo();
        
        console.log('\n🎉 Build completed successfully!');
        console.log('📁 Output directory: ./dist');
        console.log('🌐 Ready for Netlify deployment');
        
    } catch (error) {
        console.error('❌ Build failed:', error.message);
        process.exit(1);
    }
}

// Run the build if this script is executed directly
if (require.main === module) {
    main();
}

module.exports = {
    validateEnvironment,
    injectEnvironmentVariables,
    processNetlifyConfig,
    main
};