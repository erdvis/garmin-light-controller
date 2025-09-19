@echo off
echo ===========================================
echo    Garmin Light Controller Setup
echo ===========================================
echo.

echo [1/4] Installing Node.js dependencies...
cd bridge-service
call npm install

echo.
echo [2/4] Creating environment file...
if not exist .env (
    copy .env.example .env
    echo Environment file created. Please edit .env with your settings.
) else (
    echo Environment file already exists.
)

echo.
echo [3/4] Network discovery - Finding Google Home devices...
echo Scanning network for Google Home devices...
for /f "tokens=1" %%i in ('arp -a ^| findstr "Google"') do (
    echo Found potential Google device: %%i
)

echo.
echo [4/4] Testing network connectivity...
ping -n 1 8.8.8.8 >nul
if %errorlevel%==0 (
    echo ✓ Internet connectivity OK
) else (
    echo ✗ No internet connection
)

echo.
echo ===========================================
echo Setup complete! Next steps:
echo 1. Edit bridge-service\.env with your Google Home IP
echo 2. Run: npm start (in bridge-service folder)
echo 3. Install Garmin Connect IQ SDK
echo 4. Build and install the widget
echo ===========================================
pause