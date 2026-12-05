package UI.Inventory.Chests
{
   import Facade.DBFacade;
   import Facade.Locale;
   import UI.Popup.DBUIOneButtonPopup;
   
   public class ChestEmptyPopUp extends DBUIOneButtonPopup
   {
      
      public function ChestEmptyPopUp(dbFacade:DBFacade, closedCallback:Function = null)
      {
         super(dbFacade,"CHEST_EMPTY_POPUP",Locale.getString("CHEST_EMPTY_TITLE"),Locale.getString("CHEST_EMPTY_BODY"),Locale.getString("OK"),closedCallback,true,closedCallback);
      }
   }
}

