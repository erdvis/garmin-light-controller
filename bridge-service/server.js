const express = require('express');
const cors = require('cors');
const axios = require('axios');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Light state tracking
let lightState = {
  isOn: false,
  lastToggled: null,
  deviceName: process.env.LED_DEVICE_NAME || "Smart Lights"
};

// Logging middleware
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.path}`);
  next();
});

// Google Assistant/Home integration
async function sendGoogleHomeCommand(command) {
  try {
    // Method 1: Using Google Home Notifier (requires Google Home device)
    const googleHomeIP = process.env.GOOGLE_HOME_IP;
    
    if (googleHomeIP) {
      const response = await axios.post(`http://${googleHomeIP}:8008/setup/assistant/alarms`, {
        assistant_command: command
      });
      console.log('Google Home command sent:', command);
      return { success: true, method: 'google_home_direct' };
    }
    
    // Method 2: IFTTT Integration (fallback)
    // You'll need to set up IFTTT webhooks for this
    const iftttKey = process.env.IFTTT_KEY;
    if (iftttKey) {
      const eventName = command.includes('turn on') ? 'lights_on' : 'lights_off';
      await axios.post(`https://maker.ifttt.com/trigger/${eventName}/with/key/${iftttKey}`);
      console.log('IFTTT webhook triggered:', eventName);
      return { success: true, method: 'ifttt' };
    }
    
    throw new Error('No valid Google Home integration method configured');
    
  } catch (error) {
    console.error('Error sending Google Home command:', error.message);
    return { success: false, error: error.message };
  }
}

// Routes

// Health check
app.get('/', (req, res) => {
  res.json({
    status: 'running',
    service: 'Garmin Light Controller Bridge',
    timestamp: new Date().toISOString(),
    lightState: lightState
  });
});

// Get current light status
app.get('/lights/status', (req, res) => {
  res.json({
    success: true,
    lightState: lightState
  });
});

// Toggle lights (main endpoint for Garmin watch)
app.post('/lights/toggle', async (req, res) => {
  try {
    console.log('Light toggle requested from Garmin watch');
    
    // Determine new state
    const newState = !lightState.isOn;
    const command = newState ? 
      `turn on ${lightState.deviceName}` : 
      `turn off ${lightState.deviceName}`;
    
    // Send command to Google Home
    const result = await sendGoogleHomeCommand(command);
    
    if (result.success) {
      // Update local state
      lightState.isOn = newState;
      lightState.lastToggled = new Date().toISOString();
      
      res.json({
        success: true,
        action: newState ? 'turned_on' : 'turned_off',
        lightState: lightState,
        method: result.method
      });
      
      console.log(`Lights ${newState ? 'turned ON' : 'turned OFF'} successfully`);
    } else {
      res.status(500).json({
        success: false,
        error: 'Failed to control lights',
        details: result.error
      });
    }
    
  } catch (error) {
    console.error('Error toggling lights:', error);
    res.status(500).json({
      success: false,
      error: 'Internal server error',
      details: error.message
    });
  }
});

// Turn lights on specifically
app.post('/lights/on', async (req, res) => {
  try {
    const command = `turn on ${lightState.deviceName}`;
    const result = await sendGoogleHomeCommand(command);
    
    if (result.success) {
      lightState.isOn = true;
      lightState.lastToggled = new Date().toISOString();
      
      res.json({
        success: true,
        action: 'turned_on',
        lightState: lightState
      });
    } else {
      res.status(500).json({
        success: false,
        error: 'Failed to turn on lights'
      });
    }
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
});

// Turn lights off specifically
app.post('/lights/off', async (req, res) => {
  try {
    const command = `turn off ${lightState.deviceName}`;
    const result = await sendGoogleHomeCommand(command);
    
    if (result.success) {
      lightState.isOn = false;
      lightState.lastToggled = new Date().toISOString();
      
      res.json({
        success: true,
        action: 'turned_off',
        lightState: lightState
      });
    } else {
      res.status(500).json({
        success: false,
        error: 'Failed to turn off lights'
      });
    }
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
});

// Test endpoint for debugging
app.post('/test/command', async (req, res) => {
  const { command } = req.body;
  
  if (!command) {
    return res.status(400).json({
      success: false,
      error: 'Command is required'
    });
  }
  
  try {
    const result = await sendGoogleHomeCommand(command);
    res.json({
      success: result.success,
      command: command,
      result: result
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({
    success: false,
    error: 'Internal server error'
  });
});

// Start server
app.listen(PORT, () => {
  console.log(`🚀 Garmin Light Controller Bridge running on port ${PORT}`);
  console.log(`💡 Device: ${lightState.deviceName}`);
  console.log(`🏠 Google Home IP: ${process.env.GOOGLE_HOME_IP || 'Not configured'}`);
  console.log(`📱 Ready to receive commands from Garmin watch!`);
});

module.exports = app;