const axios = require('axios');

// Test script to verify bridge service endpoints
async function testEndpoints() {
    const baseUrl = 'http://localhost:3000';
    
    console.log('🧪 Testing Garmin Light Controller Bridge Service...\n');
    
    try {
        // Test 1: Health check
        console.log('1. Testing health endpoint...');
        const healthResponse = await axios.get(`${baseUrl}/`);
        console.log('✅ Health check:', healthResponse.data.status);
        
        // Test 2: Get status
        console.log('\n2. Testing status endpoint...');
        const statusResponse = await axios.get(`${baseUrl}/lights/status`);
        console.log('✅ Current light state:', statusResponse.data.lightState);
        
        // Test 3: Toggle lights
        console.log('\n3. Testing toggle endpoint...');
        const toggleResponse = await axios.post(`${baseUrl}/lights/toggle`);
        console.log('✅ Toggle result:', toggleResponse.data);
        
        // Test 4: Specific on/off commands
        console.log('\n4. Testing specific commands...');
        
        await new Promise(resolve => setTimeout(resolve, 1000));
        const onResponse = await axios.post(`${baseUrl}/lights/on`);
        console.log('✅ Turn ON result:', onResponse.data.action);
        
        await new Promise(resolve => setTimeout(resolve, 1000));
        const offResponse = await axios.post(`${baseUrl}/lights/off`);
        console.log('✅ Turn OFF result:', offResponse.data.action);
        
        console.log('\n🎉 All tests passed! Bridge service is working correctly.');
        
    } catch (error) {
        console.error('\n❌ Test failed:', error.message);
        if (error.response) {
            console.error('Response status:', error.response.status);
            console.error('Response data:', error.response.data);
        }
        console.log('\n🔧 Troubleshooting:');
        console.log('- Make sure bridge service is running (npm start)');
        console.log('- Check your .env configuration');
        console.log('- Verify Google Home IP address');
        console.log('- Test Google Home voice commands first');
    }
}

// Run tests
testEndpoints();