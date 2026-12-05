package Town
{
   import Brain.Facade.Facade;
   import Brain.UI.UIButton;
   import DBGlobals.DBGlobal;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class TownBuildingButton extends UIButton
   {
      
      private static const HIGHLIGHT_SCALE:Number = 1.1;
      
      private var mRestX:Number;
      
      private var mRestY:Number;
      
      private var mRestScaleX:Number;
      
      private var mRestScaleY:Number;
      
      private var mCentre:Point;
      
      public function TownBuildingButton(facade:Facade, root:MovieClip)
      {
         super(facade,root);
         rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
         mRoot.mouseChildren = false;
         mRestX = mRoot.x;
         mRestY = mRoot.y;
         mRestScaleX = mRoot.scaleX;
         mRestScaleY = mRoot.scaleY;
      }
      
      override protected function onRollOver(event:MouseEvent) : void
      {
         super.onRollOver(event);
         scaleTo(1.1);
      }
      
      override protected function onRollOut(event:MouseEvent) : void
      {
         super.onRollOut(event);
         scaleTo(1);
      }
      
      private function scaleTo(factor:Number) : void
      {
         var _loc2_:Rectangle = null;
         if(!mRoot)
         {
            return;
         }
         if(!mCentre)
         {
            _loc2_ = visibleBounds();
            mCentre = new Point(_loc2_.x + _loc2_.width / 2,_loc2_.y + _loc2_.height / 2);
         }
         mRoot.scaleX = mRestScaleX * factor;
         mRoot.scaleY = mRestScaleY * factor;
         mRoot.x = mRestX + mRestScaleX * mCentre.x * (1 - factor);
         mRoot.y = mRestY + mRestScaleY * mCentre.y * (1 - factor);
      }
      
      private function visibleBounds() : Rectangle
      {
         var _loc2_:int = 0;
         var _loc3_:DisplayObject = null;
         var _loc1_:Rectangle = new Rectangle();
         _loc2_ = 0;
         while(_loc2_ < mRoot.numChildren)
         {
            _loc3_ = mRoot.getChildAt(_loc2_);
            if(_loc3_.visible)
            {
               _loc1_ = _loc1_.union(_loc3_.getBounds(mRoot));
            }
            _loc2_++;
         }
         return _loc1_;
      }
   }
}

