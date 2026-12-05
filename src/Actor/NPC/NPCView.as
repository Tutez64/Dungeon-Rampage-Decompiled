package Actor.NPC
{
   import Actor.ActorRenderer;
   import Actor.ActorView;
   import Brain.Sound.SoundAsset;
   import DBGlobals.DBGlobal;
   import DistributedObjects.NPCGameObject;
   import Facade.DBFacade;
   import flash.geom.Vector3D;
   
   public class NPCView extends ActorView
   {
      
      public static var HIT_AREA_HALF_WIDTH:Number;
      
      public static var HIT_AREA_HALF_HEIGHT:Number;
      
      public static var HIT_AREA_Y_OFFSET:Number;
      
      private static const RAISED_TRAP_MARKERS:Array = ["TRAP_SPIKE","TRAP_SPEAR","SPIKETRAP","FLAMESPIKES","PALACE_SPIKES","PALACE_SLICER","NORDIC_CAVE_EMITTER"];
      
      protected var mParentNPCObject:NPCGameObject;
      
      protected var mBodyOffAnimRenderer:ActorRenderer;
      
      private var mAuthoredLayer:int = 0;
      
      protected var mActivateSoundEffect:SoundAsset;
      
      protected var mDeactivateSoundEffect:SoundAsset;
      
      public function NPCView(dbFacade:DBFacade, npcGameObject:NPCGameObject)
      {
         super(dbFacade,npcGameObject);
         mParentNPCObject = npcGameObject;
         HIT_AREA_HALF_WIDTH = mDBFacade.dbConfigManager.getConfigNumber("enemy_hit_area_half_width",100);
         HIT_AREA_HALF_HEIGHT = mDBFacade.dbConfigManager.getConfigNumber("enemy_hit_area_half_height",100);
         HIT_AREA_Y_OFFSET = mDBFacade.dbConfigManager.getConfigNumber("enemy_hit_area_y_offset",10);
      }
      
      override public function init() : void
      {
         mWantNametag = mParentNPCObject.gmNpc.HasHealthbar;
         super.init();
         if(!mParentNPCObject.isAttackable)
         {
            mRoot.mouseEnabled = false;
            mRoot.mouseChildren = false;
         }
         if(mParentNPCObject.gmNpc.IsMover)
         {
            setFixedMouseHitRect(-HIT_AREA_HALF_WIDTH,-HIT_AREA_HALF_HEIGHT + BODY_Y_OFFSET + HIT_AREA_Y_OFFSET,HIT_AREA_HALF_WIDTH * 2,HIT_AREA_HALF_HEIGHT * 2);
            root.mouseChildren = false;
         }
         if(mParentNPCObject.gmNpc.ActivateSound)
         {
            mAssetLoadingComponent.getSoundAsset(DBFacade.buildFullDownloadPath(DBGlobal.SFX_PATH),mParentNPCObject.gmNpc.ActivateSound,function(param1:SoundAsset):void
            {
               mActivateSoundEffect = param1;
            });
         }
         if(mParentNPCObject.gmNpc.DeactivateSound)
         {
            mAssetLoadingComponent.getSoundAsset(DBFacade.buildFullDownloadPath(DBGlobal.SFX_PATH),mParentNPCObject.gmNpc.DeactivateSound,function(param1:SoundAsset):void
            {
               mDeactivateSoundEffect = param1;
            });
         }
      }
      
      protected function initOffRenderer() : void
      {
         if(mNametag)
         {
            mNametag.visible = false;
         }
         if(mBodyOffAnimRenderer == null && mParentNPCObject.isInitialized)
         {
            mBodyOffAnimRenderer = new ActorRenderer(mDBFacade,mParentNPCObject,false);
            mBodyOffAnimRenderer.loadAssets();
            mBody.addChild(mBodyOffAnimRenderer);
            applyColor(mBodyOffAnimRenderer);
            mBodyOffAnimRenderer.heading = mParentNPCObject.heading;
         }
      }
      
      override public function destroy() : void
      {
         if(mBodyOffAnimRenderer)
         {
            mBodyOffAnimRenderer.destroy();
            mBodyOffAnimRenderer = null;
         }
         mParentNPCObject = null;
         super.destroy();
      }
      
      override public function actionsForDeadState() : void
      {
         super.actionsForDeadState();
         if(mNametag)
         {
            mNametag.visible = false;
         }
         if(mParentNPCObject.gmNpc.ViolentDeathClassName && mParentNPCObject.gmNpc.ViolentDeathAtlasPath && mParentNPCObject.distributedDungeonFloor)
         {
            mParentNPCObject.distributedDungeonFloor.effectManager.playEffect(DBFacade.buildFullDownloadPath(mParentNPCObject.gmNpc.ViolentDeathAtlasPath),mParentNPCObject.gmNpc.ViolentDeathClassName,new Vector3D(0,BODY_Y_OFFSET),mParentNPCObject,false);
         }
      }
      
      override public function set heading(angle:Number) : void
      {
         super.heading = angle;
         if(mBodyOffAnimRenderer)
         {
            mBodyOffAnimRenderer.heading = angle;
         }
         if(mBodyAnimRenderer)
         {
            mBodyAnimRenderer.heading = angle;
         }
      }
      
      override public function get bodyAnimRenderer() : ActorRenderer
      {
         if(mParentNPCObject.triggerState)
         {
            return mBodyAnimRenderer;
         }
         return mBodyOffAnimRenderer;
      }
      
      private function get isRaisedTrap() : Boolean
      {
         var _loc1_:String = mParentNPCObject.actorData != null ? mParentNPCObject.actorData.constant : null;
         if(_loc1_ == null)
         {
            return false;
         }
         for each(var _loc2_:String in RAISED_TRAP_MARKERS)
         {
            if(_loc1_.indexOf(_loc2_) >= 0)
            {
               return true;
            }
         }
         return false;
      }
      
      protected function get onStateLayer() : int
      {
         if(this.layer != mAuthoredLayer || mAuthoredLayer != 10 || mParentNPCObject.isDead() || !isRaisedTrap)
         {
            return this.layer;
         }
         return 20;
      }
      
      override public function addToStage() : void
      {
         if(mAuthoredLayer == 0)
         {
            mAuthoredLayer = this.layer;
         }
         super.addToStage();
         if(mParentNPCObject.triggerState && mBodyAnimRenderer != null)
         {
            mBodyAnimRenderer.setLayer(onStateLayer);
         }
      }
      
      public function set triggerState(value:Boolean) : void
      {
         var _loc2_:Boolean = mParentNPCObject.triggerState != value;
         if(value)
         {
            if(_loc2_ && mActivateSoundEffect)
            {
               mSoundComponent.playSfxOneShot(mActivateSoundEffect,worldCenter,0,mParentNPCObject ? mParentNPCObject.gmNpc.ActivateVolume : 1);
            }
            if(mBodyOffAnimRenderer)
            {
               mBodyOffAnimRenderer.stop();
               mBodyOffAnimRenderer.setLayer(0);
               mBodyOffAnimRenderer.visible = false;
            }
            if(mBodyAnimRenderer)
            {
               if(mSceneGraphComponent.contains(root,this.layer))
               {
                  mBodyAnimRenderer.setLayer(onStateLayer);
               }
               mBodyAnimRenderer.visible = true;
               mBodyAnimRenderer.play(mAnimName,0,_loc2_,mBodyAnimRenderer.loop);
            }
         }
         else
         {
            initOffRenderer();
            if(_loc2_)
            {
               if(mDeactivateSoundEffect)
               {
                  mSoundComponent.playSfxOneShot(mDeactivateSoundEffect,worldCenter,0,mParentNPCObject ? mParentNPCObject.gmNpc.DeactivateVolume : 1);
               }
               else if(mDeathSoundEffect && mParentNPCObject.gmNpc.PermCorpse)
               {
                  mSoundComponent.playSfxOneShot(mDeathSoundEffect,worldCenter,0,mParentNPCObject ? mParentNPCObject.gmNpc.DeathVolume : 1);
               }
            }
            if(mBodyAnimRenderer)
            {
               mBodyAnimRenderer.stop();
               mBodyAnimRenderer.setLayer(0);
               mBodyAnimRenderer.visible = false;
            }
            if(mBodyOffAnimRenderer)
            {
               if(mSceneGraphComponent.contains(root,this.layer))
               {
                  mBodyOffAnimRenderer.setLayer(this.layer);
               }
               mBodyOffAnimRenderer.visible = true;
               mBodyOffAnimRenderer.play(mAnimName,0,_loc2_,mBodyOffAnimRenderer.loop);
            }
            if(_loc2_)
            {
               mouseOverUnhighlight();
               disableMouse();
            }
         }
      }
   }
}

