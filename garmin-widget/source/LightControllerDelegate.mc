using Toybox.WatchUi;
using Toybox.System;

class LightControllerDelegate extends WatchUi.BehaviorDelegate {

    private var _view as LightControllerView;

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function setView(view as LightControllerView) as Void {
        _view = view;
    }

    function onSelect() as Boolean {
        // Toggle lights when SELECT button is pressed
        if (_view != null) {
            _view.onToggle();
        }
        return true;
    }

    function onMenu() as Boolean {
        // Refresh status when MENU button is pressed
        if (_view != null) {
            _view.onRefresh();
        }
        return true;
    }

    function onBack() as Boolean {
        // Exit widget
        System.exit();
        return true;
    }

    function onNextPage() as Boolean {
        // Refresh on swipe up
        if (_view != null) {
            _view.onRefresh();
        }
        return true;
    }

    function onPreviousPage() as Boolean {
        // Toggle on swipe down
        if (_view != null) {
            _view.onToggle();
        }
        return true;
    }

}