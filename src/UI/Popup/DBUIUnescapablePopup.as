package UI.Popup
{
   import Facade.DBFacade;
   
   public class DBUIUnescapablePopup extends DBUIOneButtonPopup
   {
      
      public function DBUIUnescapablePopup(dbFacade:DBFacade, uiLayerName:String, titleText:String, content:*, centerText:String, centerCallback:Function)
      {
         super(dbFacade,uiLayerName,titleText,content,centerText,centerCallback,false);
      }
      
      override protected function getNavigationExitCallback() : Function
      {
         return null;
      }
   }
}

