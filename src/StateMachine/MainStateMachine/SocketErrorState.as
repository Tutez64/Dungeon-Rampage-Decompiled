package StateMachine.MainStateMachine
{
   import Brain.Event.EventListeners;
   import Brain.StateMachine.State;
   import Brain.Utils.MemoryTracker;
   import Facade.DBFacade;
   import Facade.Locale;
   import UI.Popup.DBUIOneButtonPopup;
   import UI.Popup.DBUIUnescapablePopup;
   import flash.desktop.NativeApplication;
   import flash.events.Event;
   
   public class SocketErrorState extends State
   {
      
      public static const NAME:String = "SocketErrorState";
      
      public static const MAINTENANCE_CODE:uint = 1504;
      
      private var mDBFacade:DBFacade;
      
      public function SocketErrorState(dbFacade:DBFacade, finishedCallback:Function = null)
      {
         mDBFacade = dbFacade;
         super("SocketErrorState",finishedCallback);
      }
      
      override public function enterState() : void
      {
         super.enterState();
         if(!mDBFacade.mainLoopRunning)
         {
            EventListeners.add(mDBFacade.stageRef,"enterFrame",pollSteamInputBeforeMainLoop);
         }
      }
      
      override public function exitState() : void
      {
         stopPollingSteamInput();
         super.exitState();
      }
      
      override public function destroy() : void
      {
         stopPollingSteamInput();
         super.destroy();
      }
      
      private function pollSteamInputBeforeMainLoop(event:Event) : void
      {
         if(mDBFacade.mainLoopRunning)
         {
            stopPollingSteamInput();
            return;
         }
         mDBFacade.steamInputManager.runFrame();
         mDBFacade.steamInputManager.flushInputs();
      }
      
      private function stopPollingSteamInput() : void
      {
         EventListeners.remove(mDBFacade.stageRef,"enterFrame",pollSteamInputBeforeMainLoop);
      }
      
      private function errorDialogResponse() : void
      {
         NativeApplication.nativeApplication.exit();
      }
      
      public function enterReason(errorCode:uint, errorText:String = "") : DBUIOneButtonPopup
      {
         var _loc3_:DBUIOneButtonPopup = null;
         if(errorCode == 60)
         {
            _loc3_ = new DBUIUnescapablePopup(mDBFacade,"SOCKET_CLOSED_IDLE_POPUP",Locale.getString("SOCKET_CLOSE_60_HEADER"),Locale.getString("SOCKET_CLOSE_60_TEXT"),Locale.getString("EXIT"),errorDialogResponse);
         }
         else if(errorCode == 61)
         {
            _loc3_ = new DBUIUnescapablePopup(mDBFacade,"SOCKET_CLOSED_DUPLICATE_LOGIN_POPUP",Locale.getString("SOCKET_CLOSE_61_HEADER"),Locale.getString("SOCKET_CLOSE_61_TEXT"),Locale.getString("EXIT"),errorDialogResponse);
         }
         else if(errorCode == 1504)
         {
            _loc3_ = new DBUIUnescapablePopup(mDBFacade,"MAINTENANCE_POPUP",Locale.getString("SOCKET_CLOSE_61_HEADER"),errorText,Locale.getString("EXIT"),errorDialogResponse);
         }
         else
         {
            _loc3_ = new DBUIUnescapablePopup(mDBFacade,"SOCKET_UNEXPECTED_CLOSE_POPUP",Locale.getString("SOCKET_UNEXPECT_CLOSE"),Locale.getError(errorCode) + "\n" + errorText,Locale.getString("CENTER_BUTTON_POPUP_RELOAD_TEXT"),errorDialogResponse);
         }
         MemoryTracker.track(_loc3_,"DBUIOneButtonPopup - created in SocketErrorState.enterReason()");
         mDBFacade.enteringSocketError();
         return _loc3_;
      }
   }
}

