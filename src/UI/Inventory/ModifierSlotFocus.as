package UI.Inventory
{
   import Facade.DBFacade;
   import UI.Modifiers.UIModifier;
   import flash.display.MovieClip;
   
   internal class ModifierSlotFocus extends CardFocusIcon
   {
      
      private var mModifier:UIModifier;
      
      public function ModifierSlotFocus(dbFacade:DBFacade, slot:MovieClip)
      {
         super(dbFacade,slot,true);
         this.enabled = false;
      }
      
      override protected function get glows() : Boolean
      {
         return mModifier != null;
      }
      
      public function set modifier(value:UIModifier) : void
      {
         if(mModifier != null)
         {
            mModifier.hideTooltip();
         }
         mModifier = value;
         this.enabled = value != null;
         if(mModifier != null && mIsFocused)
         {
            mModifier.showTooltip();
         }
         refreshGlow();
      }
      
      override protected function onFocused() : void
      {
         super.onFocused();
         if(mModifier != null)
         {
            mModifier.showTooltip();
         }
      }
      
      override protected function onUnfocused() : void
      {
         super.onUnfocused();
         if(mModifier != null)
         {
            mModifier.hideTooltip();
         }
      }
      
      override public function destroy() : void
      {
         mModifier = null;
         super.destroy();
      }
   }
}

