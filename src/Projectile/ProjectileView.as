package Projectile
{
   import Brain.AssetRepository.StarlingAssetMapper;
   import Brain.Clock.GameClock;
   import Brain.Logger.Logger;
   import Brain.Utils.ColorMatrix;
   import Brain.WorkLoop.LayerWorkComponent;
   import Brain.WorkLoop.LogicalWorkComponent;
   import Facade.DBFacade;
   import Floor.FloorView;
   import GameMasterDictionary.GMSkin;
   import GameMasterDictionary.GMSkinVisualOverride;
   import GameMasterDictionary.GMWeaponAesthetic;
   import Starling.SwfFallbackDebug;
   import starling.extensions.animate.Animation;
   
   public class ProjectileView extends FloorView
   {
      
      private var mLogicalWorkComponent:LogicalWorkComponent;
      
      private var mProjectileGameObject:ProjectileGameObject;
      
      private var mBodyClassName:String;
      
      private var mStarlingRenderer:StarlingProjectileRenderer;
      
      private var mStarlingSyncComponent:LayerWorkComponent;
      
      private var mOnStage:Boolean = false;
      
      private var mBodyRotation:Number = 0;
      
      private var mBodyScaleX:Number = 1;
      
      private var mBodyScaleY:Number = 1;
      
      private var mEffectRotation:Number = 0;
      
      private var mCreationGameTime:Number = NaN;
      
      public function ProjectileView(facade:DBFacade, gameObject:ProjectileGameObject)
      {
         super(facade,gameObject);
         mProjectileGameObject = gameObject;
         mLogicalWorkComponent = new LogicalWorkComponent(mDBFacade,"ProjectileView");
         mBodyRotation = 0;
         mBodyScaleX = 1;
         mBodyScaleY = 1;
         mEffectRotation = 0;
      }
      
      override public function init() : void
      {
         super.init();
         if(mLogicalWorkComponent.gameClock != null)
         {
            mCreationGameTime = mLogicalWorkComponent.gameClock.gameTime;
         }
         loadProjectileAssets();
      }
      
      private function effectDelayRemaining() : Number
      {
         if(isNaN(mCreationGameTime) || mLogicalWorkComponent.gameClock == null)
         {
            return mProjectileGameObject.effectTimeOffset;
         }
         var _loc1_:Number = mLogicalWorkComponent.gameClock.gameTime - mCreationGameTime;
         return Math.max(0,mProjectileGameObject.effectTimeOffset - _loc1_ / 1000);
      }
      
      private function loadProjectileAssets() : void
      {
         var atlasPath:String;
         var atlasFolder:String = mProjectileGameObject.gmProjectile.AtlasPath;
         mBodyClassName = mProjectileGameObject.gmProjectile.ProjModel;
         var skin:GMSkin = mProjectileGameObject.parentActorSkin;
         var visualOverride:GMSkinVisualOverride = skin ? skin.visualOverride(GMSkinVisualOverride.CHANNEL_PROJECTILE,mBodyClassName) : null;
         if(visualOverride)
         {
            mBodyClassName = visualOverride.To;
            if(visualOverride.hasAtlasPath())
            {
               atlasFolder = visualOverride.ToAtlasPath;
            }
         }
         atlasPath = atlasFolder ? DBFacade.buildFullDownloadPath(atlasFolder) : null;
         if(!atlasPath || !mProjectileGameObject.gmProjectile.ProjModel || mDBFacade.assetLoadingComponent == null || mDBFacade.starlingLayerManager == null || mDBFacade.starlingLayerManager.getLayer(mProjectileGameObject.layer) == null)
         {
            artMissing(atlasPath,!atlasPath ? "no AtlasPath in GameMaster data" : (!mProjectileGameObject.gmProjectile.ProjModel ? "no ProjModel in GameMaster data" : (mDBFacade.assetLoadingComponent == null ? "no asset loading component" : (mDBFacade.starlingLayerManager == null ? "no Starling layer manager (Stage3D not up)" : "no Starling layer for projectile layer " + mProjectileGameObject.layer))));
            return;
         }
         mDBFacade.assetLoadingComponent.queueStarlingAssetsForPath(atlasPath,function():void
         {
            if(mProjectileGameObject == null)
            {
               return;
            }
            onBodyAtlasLoaded(atlasPath);
         },false,mProjectileGameObject.belongsToRemotePlayer,mProjectileGameObject.backgroundLoadTier);
      }
      
      private function onBodyAtlasLoaded(atlasPath:String) : void
      {
         var effectAtlasPath:String;
         var effectAtlasKey:String;
         var bodyClassName:String = mBodyClassName;
         var atlasKey:String = StarlingAssetMapper.getActorAtlasKeyFromPath(atlasPath);
         var bodyAnimation:Animation = mDBFacade.assetLoadingComponent.createAnimationFromAtlas(atlasKey,bodyClassName);
         var bodyLabel:String = null;
         if(bodyAnimation == null)
         {
            bodyAnimation = mDBFacade.assetLoadingComponent.createAnimationFromAssetManager(atlasKey);
            if(bodyAnimation != null && bodyAnimation.getFrame(bodyClassName) >= 0)
            {
               bodyLabel = bodyClassName;
            }
            else if(bodyAnimation != null)
            {
               bodyAnimation.dispose();
               bodyAnimation = null;
            }
         }
         if(bodyAnimation == null)
         {
            artMissing(atlasPath,"no Starling animation for \'" + bodyClassName + "\' in atlas \'" + atlasKey + "\'");
            return;
         }
         if(mProjectileGameObject.effectName == null)
         {
            createStarlingRenderer(bodyAnimation,bodyLabel,null,null);
            return;
         }
         effectAtlasPath = DBFacade.buildFullDownloadPath(mProjectileGameObject.effectPath);
         effectAtlasKey = StarlingAssetMapper.getActorAtlasKeyFromPath(effectAtlasPath);
         if(effectAtlasKey == null)
         {
            Logger.warn("ProjectileView: no Starling atlas for trail " + effectAtlasPath + ", rendering body only");
            createStarlingRenderer(bodyAnimation,bodyLabel,null,null);
            return;
         }
         if(effectAtlasKey == atlasKey)
         {
            onEffectAtlasLoaded(bodyAnimation,bodyLabel,effectAtlasKey);
            return;
         }
         createStarlingRenderer(bodyAnimation,bodyLabel,null,null);
         mDBFacade.assetLoadingComponent.queueStarlingAssetsForPath(effectAtlasPath,function():void
         {
            onLateEffectAtlasLoaded(effectAtlasKey);
         },false,mProjectileGameObject.belongsToRemotePlayer,mProjectileGameObject.backgroundLoadTier);
      }
      
      private function onEffectAtlasLoaded(bodyAnimation:Animation, bodyLabel:String, effectAtlasKey:String) : void
      {
         var _loc6_:String = mProjectileGameObject.effectName;
         var _loc5_:Animation = mDBFacade.assetLoadingComponent.createAnimationFromAtlas(effectAtlasKey,_loc6_);
         var _loc4_:String = null;
         if(_loc5_ == null)
         {
            _loc5_ = mDBFacade.assetLoadingComponent.createAnimationFromAssetManager(effectAtlasKey);
            if(_loc5_ != null && _loc5_.getFrame(_loc6_) >= 0)
            {
               _loc4_ = _loc6_;
            }
            else if(_loc5_ != null)
            {
               _loc5_.dispose();
               _loc5_ = null;
            }
         }
         if(_loc5_ == null)
         {
            Logger.warn("ProjectileView: no Starling trail " + _loc6_ + " in " + effectAtlasKey + ", rendering body only");
            createStarlingRenderer(bodyAnimation,bodyLabel,null,null);
            return;
         }
         createStarlingRenderer(bodyAnimation,bodyLabel,_loc5_,_loc4_);
      }
      
      private function onLateEffectAtlasLoaded(effectAtlasKey:String) : void
      {
         if(mProjectileGameObject == null || mStarlingRenderer == null)
         {
            return;
         }
         var _loc4_:String = mProjectileGameObject.effectName;
         var _loc3_:Animation = mDBFacade.assetLoadingComponent.createAnimationFromAtlas(effectAtlasKey,_loc4_);
         var _loc2_:String = null;
         if(_loc3_ == null)
         {
            _loc3_ = mDBFacade.assetLoadingComponent.createAnimationFromAssetManager(effectAtlasKey);
            if(_loc3_ != null && _loc3_.getFrame(_loc4_) >= 0)
            {
               _loc2_ = _loc4_;
            }
            else if(_loc3_ != null)
            {
               _loc3_.dispose();
               _loc3_ = null;
            }
         }
         if(_loc3_ == null)
         {
            Logger.warn("ProjectileView: no Starling trail " + _loc4_ + " in " + effectAtlasKey + ", rendering body only");
            return;
         }
         if(!mStarlingRenderer.attachEffect(_loc3_,_loc2_))
         {
            _loc3_.dispose();
            return;
         }
         startStarlingEffect();
      }
      
      private function tearDownStarlingRenderer() : void
      {
         if(mStarlingSyncComponent != null)
         {
            mStarlingSyncComponent.destroy();
            mStarlingSyncComponent = null;
         }
         if(mStarlingRenderer != null)
         {
            mStarlingRenderer.destroy();
            mStarlingRenderer = null;
         }
      }
      
      private function artMissing(atlasPath:String, reason:String) : void
      {
         var _loc3_:String = mProjectileGameObject != null && mProjectileGameObject.gmProjectile != null ? mProjectileGameObject.gmProjectile.ProjModel : "?";
         SwfFallbackDebug.report(mDBFacade,"PROJECTILE",_loc3_,atlasPath,"nothing drawn: " + reason,false);
      }
      
      private function createStarlingRenderer(bodyAnimation:Animation, bodyLabel:String, effectAnimation:Animation, effectLabel:String) : void
      {
         var _loc6_:Number = NaN;
         mStarlingRenderer = new StarlingProjectileRenderer(mDBFacade,mProjectileGameObject.gmProjectile.ProjModel + "_" + mProjectileGameObject.id,this.layer,bodyAnimation,bodyLabel,effectAnimation,effectLabel);
         if(mOnStage)
         {
            mStarlingRenderer.setLayer(this.layer);
            mStarlingRenderer.visible = mRoot.visible;
         }
         else
         {
            mStarlingRenderer.setLayer(0);
            mStarlingRenderer.visible = false;
         }
         var _loc7_:Number = mProjectileGameObject.gmProjectile.Tint;
         var _loc5_:Number = mProjectileGameObject.gmProjectile.Saturation;
         applyStarlingColor(_loc7_,_loc5_,true);
         if(effectAnimation != null)
         {
            startStarlingEffect();
         }
         if(mProjectileGameObject.weapon)
         {
            applyStarlingWeaponAesthetic();
         }
         if(mProjectileGameObject.rotationSpeed == 0)
         {
            if(mProjectileGameObject.shouldRotate)
            {
               mStarlingRenderer.setBodyRotation(mBodyRotation = Math.atan2(mProjectileGameObject.velocity.y,mProjectileGameObject.velocity.x) * 180 / 3.141592653589793);
            }
         }
         else
         {
            mLogicalWorkComponent.doEveryFrame(updateRotation);
         }
         syncStarlingTransform();
         mStarlingRenderer.play();
         mStarlingSyncComponent = new LayerWorkComponent(mDBFacade,"ProjectileView");
         mStarlingSyncComponent.doEveryFrame(onStarlingSyncFrame);
      }
      
      private function startStarlingEffect() : void
      {
         var _loc2_:Number = mProjectileGameObject.gmProjectile.TrailTint;
         var _loc3_:Number = mProjectileGameObject.gmProjectile.TrailSaturation;
         applyStarlingColor(_loc2_,_loc3_,false);
         var _loc1_:Number = effectDelayRemaining();
         if(_loc1_ > 0)
         {
            mStarlingRenderer.setEffectVisible(false);
            mLogicalWorkComponent.doLater(_loc1_,showStarlingEffect);
         }
         else
         {
            showStarlingEffect();
         }
      }
      
      private function applyStarlingColor(tint:Number, saturation:Number, isBody:Boolean) : void
      {
         if(mStarlingRenderer == null)
         {
            return;
         }
         if(tint == 0 && saturation == 1)
         {
            if(isBody)
            {
               mStarlingRenderer.clearBodyColorFilter();
            }
            else
            {
               mStarlingRenderer.clearEffectColorFilter();
            }
            return;
         }
         var _loc4_:ColorMatrix = new ColorMatrix();
         _loc4_.adjustHue(tint);
         _loc4_.adjustSaturation(saturation);
         if(isBody)
         {
            mStarlingRenderer.setBodyColorFilter(_loc4_.matrix);
         }
         else
         {
            mStarlingRenderer.setEffectColorFilter(_loc4_.matrix);
         }
      }
      
      private function applyStarlingWeaponAesthetic() : void
      {
         var _loc1_:Array = null;
         if(mStarlingRenderer == null || mProjectileGameObject.weapon == null)
         {
            return;
         }
         var _loc4_:GMWeaponAesthetic = mProjectileGameObject.weapon.weaponAesthetic;
         var _loc7_:Number = mProjectileGameObject.weapon.collisionScale();
         mBodyScaleX = 1;
         mBodyScaleY = 1;
         if(_loc4_.HasColor)
         {
            _loc1_ = [_loc4_.ItemR,0,0,0,_loc4_.ItemRAdd,0,_loc4_.ItemG,0,0,_loc4_.ItemGAdd,0,0,_loc4_.ItemB,0,_loc4_.ItemBAdd,0,0,0,1,0];
            mStarlingRenderer.setBodyColorFilter(_loc1_);
         }
         var _loc6_:uint = 0;
         var _loc2_:Number = 1;
         var _loc5_:Number = 0;
         var _loc3_:Boolean = false;
         if(mProjectileGameObject.weapon.gmRarity.HasGlow)
         {
            _loc6_ = mProjectileGameObject.weapon.gmRarity.GlowColor;
            _loc2_ = 0.5 * mProjectileGameObject.weapon.gmRarity.GlowStr * _loc7_;
            _loc5_ = mProjectileGameObject.weapon.gmRarity.GlowDist * _loc7_;
            _loc3_ = true;
         }
         else if(_loc4_.HasGlow)
         {
            _loc6_ = _loc4_.GlowColor;
            _loc2_ = _loc4_.GlowStr;
            _loc5_ = _loc4_.GlowDist;
            _loc3_ = true;
         }
         if(_loc3_ && _loc5_ > 0)
         {
            mStarlingRenderer.setBodyGlowFilter(_loc6_,_loc2_,_loc5_,1);
         }
      }
      
      private function showStarlingEffect(gameClock:GameClock = null) : void
      {
         if(mStarlingRenderer == null)
         {
            return;
         }
         mEffectRotation = Math.atan2(mProjectileGameObject.velocity.y,mProjectileGameObject.velocity.x) * 180 / 3.141592653589793;
         mStarlingRenderer.setEffectRotation(mEffectRotation);
         mStarlingRenderer.setEffectVisible(true);
      }
      
      private function onStarlingSyncFrame(clock:GameClock) : void
      {
         syncStarlingTransform();
      }
      
      private function syncStarlingTransform() : void
      {
         if(mStarlingRenderer == null || mProjectileGameObject == null)
         {
            return;
         }
         var _loc1_:Number = mProjectileGameObject.weapon != null ? mProjectileGameObject.weapon.collisionScale() : 1;
         mStarlingRenderer.setTransform(mRoot.x,mRoot.y,mBodyScaleX * _loc1_,mBodyScaleY * _loc1_,mRoot.alpha);
         mStarlingRenderer.setBodyRotation(mBodyRotation);
         if(mStarlingRenderer.visible != (mOnStage && mRoot.visible))
         {
            mStarlingRenderer.visible = mOnStage && mRoot.visible;
         }
      }
      
      private function updateRotation(gameClock:GameClock) : void
      {
         mBodyRotation += mProjectileGameObject.rotationSpeed * mLogicalWorkComponent.gameClock.tickLength;
         if(mStarlingRenderer != null)
         {
            mStarlingRenderer.setBodyRotation(mBodyRotation);
         }
      }
      
      public function setRotation(newRotation:Number) : void
      {
         mBodyRotation = newRotation;
         if(mStarlingRenderer != null)
         {
            mStarlingRenderer.setBodyRotation(newRotation);
         }
      }
      
      override public function addToStage() : void
      {
         super.addToStage();
         mOnStage = true;
         if(mStarlingRenderer != null)
         {
            mStarlingRenderer.setLayer(this.layer);
            mStarlingRenderer.visible = mRoot.visible;
         }
      }
      
      override public function removeFromStage() : void
      {
         mOnStage = false;
         if(mStarlingRenderer != null)
         {
            mStarlingRenderer.setLayer(0);
            mStarlingRenderer.visible = false;
         }
         super.removeFromStage();
      }
      
      override public function destroy() : void
      {
         tearDownStarlingRenderer();
         mLogicalWorkComponent.destroy();
         mLogicalWorkComponent = null;
         mProjectileGameObject = null;
         super.destroy();
      }
   }
}

