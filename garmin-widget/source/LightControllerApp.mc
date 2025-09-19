using Toybox.Application;
using Toybox.Lang;
using Toybox.WatchUi;

class LightControllerApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as Array<Views or InputDelegates>? {
        return [ new LightControllerView(), new LightControllerDelegate() ] as Array<Views or InputDelegates>;
    }

}