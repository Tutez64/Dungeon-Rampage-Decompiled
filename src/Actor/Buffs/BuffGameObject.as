package Actor.Buffs
{
   import Actor.ActorGameObject;
   import Actor.ActorView;
   import Brain.GameObject.GameObject;
   import Brain.Render.Tweens.TweenHandle;
   import Brain.Utils.MemoryTracker;
   import Facade.DBFacade;
   import Floor.FloorObject;
   import Floor.FloorView;
   import GameMasterDictionary.GMBuff;
   import GameMasterDictionary.GMSkinVisualOverride;
   import GameMasterDictionary.StatVector;
   
   public class BuffGameObject extends FloorObject
   {
      
      protected var mData:GMBuff;
      
      protected var mParentView:ActorView;
      
      private var mBuffView:BuffView;
      
      private var mActorGameObject:ActorGameObject;
      
      public var instanceCount:uint = 1;
      
      public var buffId:uint;
      
      public var atlasPath:String;
      
      public var className:String;
      
      public var deltaValues:StatVector;
      
      public var mSortLayer:String;
      
      public var mCameraTweenMax:TweenHandle;
      
      public function BuffGameObject(facade:DBFacade, actorGameObject:ActorGameObject, actorView:ActorView, id:uint, remoteId:uint = 0, attackerId:uint = 0)
      {
         mActorGameObject = actorGameObject;
         mParentView = actorView;
         buffId = id;
         mData = facade.gameMaster.buffById.itemFor(buffId);
         var _loc7_:String = mData.VFXAtlasPath;
         this.className = mData.VFX;
         var _loc8_:GMSkinVisualOverride = attackerVisualOverride(facade,attackerId,this.className);
         if(_loc8_)
         {
            this.className = _loc8_.To;
            if(_loc8_.hasAtlasPath())
            {
               _loc7_ = _loc8_.ToAtlasPath;
            }
         }
         this.atlasPath = DBFacade.buildFullDownloadPath(_loc7_);
         this.deltaValues = mData.DeltaValues;
         this.mSortLayer = mData.SortLayer;
         super(facade,remoteId);
         position = mActorGameObject.position;
      }
      
      private static function attackerVisualOverride(facade:DBFacade, attackerId:uint, vfx:String) : GMSkinVisualOverride
      {
         if(attackerId == 0 || !vfx)
         {
            return null;
         }
         var _loc4_:GameObject = facade.gameObjectManager.getReferenceFromId(attackerId);
         var _loc5_:ActorGameObject = _loc4_ as ActorGameObject;
         if(!_loc5_ || !_loc5_.gmSkin)
         {
            return null;
         }
         return _loc5_.gmSkin.visualOverride(GMSkinVisualOverride.CHANNEL_BUFF_VFX,vfx);
      }
      
      override public function destroy() : void
      {
         if(mActorGameObject.isOwner && mData.ShakeLocalCamera)
         {
            this.mDBFacade.camera.removeShakes();
            mDBFacade.mTween.killTween(mCameraTweenMax);
         }
         mData = null;
         mParentView = null;
         if(mBuffView)
         {
            mBuffView.destroy();
         }
         mBuffView = null;
         mActorGameObject = null;
         deltaValues = null;
         super.destroy();
      }
      
      public function get Ability() : uint
      {
         return mData.Ability;
      }
      
      public function get ExpMult() : Number
      {
         return mData.Exp;
      }
      
      public function get EventExpMult() : Number
      {
         return mData.EventExp;
      }
      
      public function get attackCooldownMultiplier() : Number
      {
         return mData.AttackCooldownMultiplier;
      }
      
      public function get GoldMult() : Number
      {
         return mData.Gold;
      }
      
      public function get CanSwapDisplay() : Boolean
      {
         return mData.SwapDisplay;
      }
      
      override protected function buildView() : void
      {
         mBuffView = new BuffView(mDBFacade,this,mParentView,mData.TintColor,mData.TintAmountF,mData.Scale,mData.ScaleStartDelay,mData.ScaleUpIncrementTime,mData.ScaleUpIncrementScale);
         MemoryTracker.track(mBuffView,"BuffView - created in BuffGameObject.buildView()");
         this.view = mBuffView as FloorView;
         if(mActorGameObject.isOwner)
         {
            if(mData.ShakeLocalCamera)
            {
               mCameraTweenMax = this.mDBFacade.camera.shakeX(mData.Duration,10,mData.Duration * 2);
            }
            if(mData.ShowInHUD)
            {
               mBuffView.showInHUD();
            }
         }
      }
      
      public function updateInstanceCountOnHud() : void
      {
         if(mData.ShowInHUD)
         {
            mDBFacade.hud.updateBuffInstance(this);
         }
      }
      
      public function get buffView() : BuffView
      {
         return mBuffView;
      }
      
      public function get actorGameObject() : ActorGameObject
      {
         return mActorGameObject;
      }
      
      public function get buffData() : GMBuff
      {
         return mData;
      }
   }
}

