package UI.Inventory.Chests
{
   import Facade.DBFacade;
   import Facade.Locale;
   import UI.Popup.DBUIOneButtonPopup;
   
   public class ChestNotEnoughCoinsPopUp extends DBUIOneButtonPopup
   {
      
      public function ChestNotEnoughCoinsPopUp(dbFacade:DBFacade, closedCallback:Function = null)
      {
         super(dbFacade,"CHEST_NOT_ENOUGH_COINS_POPUP",Locale.getString("SHOP_NOT_ENOUGH_COINS_TITLE"),Locale.getString("CHEST_NOT_ENOUGH_COINS_BODY"),Locale.getString("OK"),closedCallback,true,closedCallback);
      }
   }
}

