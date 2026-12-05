package UI.Inventory
{
   import Brain.UI.UIObject;
   import DBGlobals.DBGlobal;
   import Facade.DBFacade;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   
   internal class CardFocusIcon extends UIObject
   {
      
      private var mGlow:GlowFilter;
      
      public function CardFocusIcon(dbFacade:DBFacade, root:MovieClip, dontKillChildren:Boolean = false, glow:GlowFilter = null)
      {
         super(dbFacade,root,0,dontKillChildren);
         mGlow = glow ?? DBGlobal.UI_ROLLOVER_FILTER;
      }
      
      protected function get glows() : Boolean
      {
         return mTooltip != null && mTooltip.visible;
      }
      
      public function refreshGlow() : void
      {
         if(mRoot != null)
         {
            setGlow(mHighlightApplied && glows);
         }
      }
      
      override protected function onRollOver(event:MouseEvent) : void
      {
         super.onRollOver(event);
         setGlow(glows);
      }
      
      override protected function onRollOut(event:MouseEvent) : void
      {
         super.onRollOut(event);
         setGlow(false);
      }
      
      private function setGlow(on:Boolean) : void
      {
         var _loc3_:GlowFilter = null;
         var _loc4_:Array = [];
         for each(var _loc2_:Object in mRoot.filters)
         {
            _loc3_ = _loc2_ as GlowFilter;
            if(!(_loc3_ != null && _loc3_.color == mGlow.color && _loc3_.blurX == mGlow.blurX && _loc3_.strength == mGlow.strength))
            {
               _loc4_.push(_loc2_);
            }
         }
         if(on)
         {
            _loc4_.push(mGlow);
         }
         mRoot.filters = _loc4_;
      }
   }
}

