package UI.Inventory
{
   import Account.InventoryBaseInfo;
   import Brain.UI.UIObject;
   import Facade.DBFacade;
   
   internal class TypedItemInfoCard
   {
      
      protected var mCard:ItemInfoCard;
      
      protected var mDBFacade:DBFacade;
      
      public function TypedItemInfoCard(card:ItemInfoCard, dbFacade:DBFacade)
      {
         super();
         mCard = card;
         mDBFacade = dbFacade;
      }
      
      public function show(info:InventoryBaseInfo) : void
      {
      }
      
      public function hide() : void
      {
      }
      
      public function setupMenuNavigation(returnObject:UIObject) : void
      {
      }
      
      public function get fallbackFocus() : UIObject
      {
         return null;
      }
      
      public function destroy() : void
      {
         mCard = null;
         mDBFacade = null;
      }
   }
}

