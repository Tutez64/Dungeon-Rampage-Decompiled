package Effects
{
   import Brain.Utils.IPoolable;
   import Brain.Utils.MemoryTracker;
   import Facade.DBFacade;
   import Floor.FloorObject;
   import Floor.FloorView;
   import flash.geom.Vector3D;
   
   public class EffectGameObject extends FloorObject implements IPoolable
   {
      
      protected var mEffectView:EffectView;
      
      public var atlasPath:String;
      
      public var className:String;
      
      public var iconInsert:EffectIconInsert;
      
      public var fallbackCategory:String;
      
      public function EffectGameObject(facade:DBFacade, atlasPath:String, className:String, playRate:Number, remoteId:uint = 0, iconInsert:EffectIconInsert = null, fallbackCategory:String = null)
      {
         this.atlasPath = atlasPath;
         this.className = className;
         this.iconInsert = iconInsert;
         this.fallbackCategory = fallbackCategory;
         super(facade,remoteId);
         this.layer = 20;
         this.init();
         mEffectView.setPlayRate(playRate);
      }
      
      public function setIconInsert(iconInsert:EffectIconInsert) : void
      {
         this.iconInsert = iconInsert;
         if(mEffectView != null)
         {
            mEffectView.setIconInsert(iconInsert);
         }
      }
      
      public function postCheckout(isNewObject:Boolean) : void
      {
      }
      
      public function postCheckin() : void
      {
         setIconInsert(null);
         mEffectView.stop();
      }
      
      public function getPoolKey() : String
      {
         return atlasPath + ":" + className;
      }
      
      override public function set position(pos:Vector3D) : void
      {
         super.position = pos;
         mEffectView.snapPosition(pos);
      }
      
      override protected function buildView() : void
      {
         mEffectView = new EffectView(mDBFacade,this);
         MemoryTracker.track(mEffectView,"EffectView \'" + atlasPath + ":" + className + "\' - created in EffectGameObject.buildView()","pool");
         this.view = mEffectView as FloorView;
      }
      
      public function get rotation() : Number
      {
         return mFloorView.rotation;
      }
      
      public function set rotation(rot:Number) : void
      {
         this.view.rotation = rot;
      }
      
      override public function destroy() : void
      {
         mEffectView = null;
         super.destroy();
      }
   }
}

