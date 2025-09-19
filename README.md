# Garmin Light Controller Setup Guide

This project allows you to control your LED Vanced Plus lights through Google Home using your Garmin Fenix 6X Pro watch.

## System Architecture

```
Garmin Watch → Bridge Service → Google Home → LED Vanced Plus → Your Lights
```

## Prerequisites

1. **Garmin Connect IQ SDK** - Download from Garmin Developer website
2. **Node.js** (v16+) - For the bridge service
3. **Google Home device** on your network
4. **LED Vanced Plus app** configured with Google Home
5. **Network access** - All devices on same WiFi network

## Setup Steps

### 1. Bridge Service Setup

```bash
cd bridge-service
npm install
cp .env.example .env
```

Edit `.env` file with your configuration:
- `GOOGLE_HOME_IP`: Your Google Home IP address
- `LED_DEVICE_NAME`: Name of your lights in Google Home
- `PORT`: Server port (default: 3000)

### 2. Find Your Google Home IP Address

**Method 1: Router Admin Panel**
- Access your router (usually 192.168.1.1 or 192.168.0.1)
- Look for connected devices
- Find your Google Home device

**Method 2: Network Scanner**
```bash
# Windows
arp -a | findstr "Google"

# Or use network scanner apps
```

**Method 3: Google Home App**
- Open Google Home app
- Select your device
- Settings → Device information → IP address

### 3. LED Vanced Plus Integration

**Option A: Direct Google Home Integration**
1. Ensure LED Vanced Plus is connected to Google Home
2. Test voice commands: "Hey Google, turn on [device name]"
3. Use the same device name in the `.env` file

**Option B: IFTTT Integration (Alternative)**
1. Create IFTTT account
2. Create applets:
   - Webhook "lights_on" → Google Home "turn on lights"
   - Webhook "lights_off" → Google Home "turn off lights"
3. Add IFTTT_KEY to `.env` file

### 4. Start Bridge Service

```bash
cd bridge-service
npm start
```

The service will run on `http://your-computer-ip:3000`

### 5. Test Bridge Service

Test endpoints:
- `GET /` - Health check
- `GET /lights/status` - Get current status
- `POST /lights/toggle` - Toggle lights
- `POST /lights/on` - Turn lights on
- `POST /lights/off` - Turn lights off

### 6. Garmin Widget Development

**Install Garmin Connect IQ SDK:**
1. Download from [Garmin Developer](https://developer.garmin.com/connect-iq/sdk/)
2. Install SDK and VS Code extension
3. Set up simulator

**Update Widget Configuration:**
1. Edit `source/LightControllerView.mc`
2. Replace IP addresses with your bridge service IP
3. Update device names if needed

**Build and Install:**
```bash
# Using Connect IQ SDK
connectiq
# Or use VS Code Connect IQ extension
```

## Network Configuration

### Port Forwarding (if needed)
If your Garmin watch is on a different network segment:
1. Forward port 3000 on your router
2. Use external IP in widget configuration
3. Consider security implications

### Firewall Settings
Ensure these ports are open:
- Port 3000 (Bridge Service)
- Port 8008 (Google Home communication)

## Security Considerations

1. **API Key**: Set API_KEY in .env for additional security
2. **Network**: Keep devices on trusted network only
3. **HTTPS**: Consider adding SSL certificate for production
4. **Firewall**: Restrict access to necessary ports only

## Troubleshooting

### Bridge Service Issues
- Check `npm start` output for errors
- Verify Google Home IP is correct
- Test with curl/Postman first

### Garmin Widget Issues
- Check simulator console for errors
- Verify network permissions in manifest.xml
- Test on actual device (simulator may have network limitations)

### Google Home Issues
- Ensure Google Home and LED Vanced Plus are linked
- Test voice commands manually
- Check Google Home app for device status

### LED Vanced Plus Issues
- Verify app is connected to Google Home
- Check device names match exactly
- Test through Google Home app first

## Testing Checklist

- [ ] Bridge service starts without errors
- [ ] Can access http://your-ip:3000 in browser
- [ ] Bridge service can toggle lights via API
- [ ] Google Home responds to voice commands
- [ ] Garmin widget compiles successfully
- [ ] Widget can communicate with bridge service
- [ ] End-to-end: watch button → lights toggle

## Advanced Configuration

### Multiple Light Groups
Modify bridge service to support multiple endpoints:
- `/lights/living-room/toggle`
- `/lights/bedroom/toggle`
- `/lights/kitchen/toggle`

### Scheduling
Add time-based controls:
- Automatic sunset/sunrise lighting
- Schedule integration
- Motion detection triggers

### Status Indicators
Enhanced feedback:
- Battery level monitoring
- Network status
- Last command timestamp
- Error logging

## Support

For issues:
1. Check bridge service logs
2. Test each component separately
3. Verify network connectivity
4. Check Garmin Connect IQ documentation

## File Structure

```
garmin-light-controller/
├── bridge-service/
│   ├── package.json
│   ├── server.js
│   ├── .env.example
│   └── README.md
├── garmin-widget/
│   ├── manifest.xml
│   ├── source/
│   │   ├── LightControllerApp.mc
│   │   ├── LightControllerView.mc
│   │   └── LightControllerDelegate.mc
│   └── resources/
│       ├── strings/strings.xml
│       ├── layouts/layout.xml
│       └── drawables/drawables.xml
└── README.md
```