using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Lang;
using Toybox.Communications;

class LightControllerView extends WatchUi.View {

    private var _isOn as Boolean = false;
    private var _isLoading as Boolean = false;
    private var _lastUpdate as String = "";
    private var _errorMessage as String = "";

    function initialize() {
        View.initialize();
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.MainLayout(dc));
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
        // Request current status when view shows
        requestLightStatus();
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        // Clear the screen
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        
        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;
        
        // Draw background
        if (_isOn) {
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_BLACK);
        } else {
            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_BLACK);
        }
        
        // Draw circle for light bulb
        var radius = width / 4;
        dc.fillCircle(centerX, centerY - 20, radius);
        
        // Draw light bulb icon
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        if (_isOn) {
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        }
        
        // Simple bulb shape
        dc.drawCircle(centerX, centerY - 20, radius - 5);
        dc.drawLine(centerX - 10, centerY + 5, centerX + 10, centerY + 5);
        dc.drawLine(centerX - 8, centerY + 10, centerX + 8, centerY + 10);
        
        // Status text
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var font = Graphics.FONT_SMALL;
        
        if (_isLoading) {
            dc.drawText(centerX, centerY + 30, font, "Loading...", Graphics.TEXT_JUSTIFY_CENTER);
        } else if (_errorMessage.length() > 0) {
            dc.drawText(centerX, centerY + 30, Graphics.FONT_TINY, _errorMessage, Graphics.TEXT_JUSTIFY_CENTER);
        } else {
            var statusText = _isOn ? "Lights ON" : "Lights OFF";
            dc.drawText(centerX, centerY + 30, font, statusText, Graphics.TEXT_JUSTIFY_CENTER);
        }
        
        // Instructions
        dc.drawText(centerX, height - 40, Graphics.FONT_TINY, "Press SELECT to toggle", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, height - 25, Graphics.FONT_TINY, "Press MENU for options", Graphics.TEXT_JUSTIFY_CENTER);
        
        // Last update time
        if (_lastUpdate.length() > 0) {
            dc.drawText(centerX, height - 10, Graphics.FONT_XTINY, _lastUpdate, Graphics.TEXT_JUSTIFY_CENTER);
        }
        
        View.onUpdate(dc);
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }

    // Network request methods
    function requestLightStatus() as Void {
        _isLoading = true;
        _errorMessage = "";
        WatchUi.requestUpdate();
        
        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :headers => {
                "Content-Type" => Communications.REQUEST_CONTENT_TYPE_JSON
            }
        };
        
        // Replace with your bridge service IP address
        var url = "http://192.168.1.100:3000/lights/status";
        
        Communications.makeWebRequest(
            url,
            null,
            options,
            method(:onStatusResponse)
        );
    }
    
    function toggleLights() as Void {
        _isLoading = true;
        _errorMessage = "";
        WatchUi.requestUpdate();
        
        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_POST,
            :headers => {
                "Content-Type" => Communications.REQUEST_CONTENT_TYPE_JSON
            }
        };
        
        // Replace with your bridge service IP address
        var url = "http://192.168.1.100:3000/lights/toggle";
        
        Communications.makeWebRequest(
            url,
            {},
            options,
            method(:onToggleResponse)
        );
    }
    
    // Response handlers
    function onStatusResponse(responseCode as Number, data as Dictionary?) as Void {
        _isLoading = false;
        
        if (responseCode == 200 and data != null) {
            var lightState = data.get("lightState");
            if (lightState != null) {
                _isOn = lightState.get("isOn") as Boolean;
                var lastToggled = lightState.get("lastToggled");
                if (lastToggled != null) {
                    _lastUpdate = "Updated: " + lastToggled.substring(11, 16);
                }
            }
            _errorMessage = "";
        } else {
            _errorMessage = "Status Error: " + responseCode.toString();
        }
        
        WatchUi.requestUpdate();
    }
    
    function onToggleResponse(responseCode as Number, data as Dictionary?) as Void {
        _isLoading = false;
        
        if (responseCode == 200 and data != null) {
            var success = data.get("success") as Boolean;
            if (success) {
                var lightState = data.get("lightState");
                if (lightState != null) {
                    _isOn = lightState.get("isOn") as Boolean;
                    var lastToggled = lightState.get("lastToggled");
                    if (lastToggled != null) {
                        _lastUpdate = "Updated: " + lastToggled.substring(11, 16);
                    }
                }
                _errorMessage = "";
                
                // Provide haptic feedback
                if (System has :Attention) {
                    var vibeData = [
                        new Attention.VibeProfile(50, 200),
                    ];
                    Attention.vibrate(vibeData);
                }
            } else {
                _errorMessage = "Toggle failed";
            }
        } else {
            _errorMessage = "Error: " + responseCode.toString();
        }
        
        WatchUi.requestUpdate();
    }
    
    // Public methods for delegate
    function onToggle() as Void {
        toggleLights();
    }
    
    function onRefresh() as Void {
        requestLightStatus();
    }

}