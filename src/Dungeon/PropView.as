package Dungeon
{
   import Facade.DBFacade;
   import Floor.FloorView;
   import Starling.StarlingView;
   
   public class PropView extends FloorView
   {
      
      private var mStarlingView:StarlingView;
      
      private var mStarlingViewVisible:Boolean = true;
      
      public function PropView(dbFacade:DBFacade, gameObject:Prop)
      {
         super(dbFacade,gameObject);
         mRoot.name = "PropView_" + gameObject.id;
         mRoot.mouseEnabled = false;
         mRoot.mouseChildren = false;
      }
      
      public function set starlingView(value:StarlingView) : void
      {
         mStarlingView = value;
         if(mStarlingView != null)
         {
            if(mStarlingViewVisible)
            {
               mStarlingView.addToStage();
            }
            else
            {
               mStarlingView.removeFromStage();
            }
         }
      }
      
      public function get starlingView() : StarlingView
      {
         return mStarlingView;
      }
      
      override public function addToStage() : void
      {
         super.addToStage();
         mStarlingViewVisible = true;
         if(mStarlingView != null)
         {
            mStarlingView.addToStage();
         }
      }
      
      override public function removeFromStage() : void
      {
         super.removeFromStage();
         mStarlingViewVisible = false;
         if(mStarlingView != null)
         {
            mStarlingView.removeFromStage();
         }
      }
      
      override public function destroy() : void
      {
         if(mStarlingView != null)
         {
            mStarlingView.dispose();
            mStarlingView = null;
         }
         super.destroy();
      }
   }
}

