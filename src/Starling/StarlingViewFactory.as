package Starling
{
   import Brain.AssetRepository.AssetLoadingComponent;
   import Brain.AssetRepository.StarlingAssetMapper;
   import Brain.Logger.Logger;
   import Brain.Starling.*;
   import Collections.Map;
   import Facade.DBFacade;
   import GameMasterDictionary.GMProp;
   import flash.utils.Dictionary;
   import starling.display.DisplayObjectContainer;
   import starling.display.Image;
   import starling.extensions.animate.Animation;
   import starling.textures.Texture;
   
   public class StarlingViewFactory
   {
      
      private static const DEFAULT_TARGET_LAYER:int = -1;
      
      protected var mFacade:DBFacade;
      
      protected var mAssetLoadingComponent:AssetLoadingComponent;
      
      protected var mStarlingLayerManager:StarlingLayerManager;
      
      protected var mLibraryMap:Map;
      
      private var mDisposed:Boolean = false;
      
      private var mFloorBackgrounds:Dictionary;
      
      public function StarlingViewFactory(inFacade:DBFacade)
      {
         super();
         mFacade = inFacade;
         mStarlingLayerManager = mFacade.starlingLayerManager;
         mAssetLoadingComponent = mFacade.assetLoadingComponent;
         mLibraryMap = new Map();
         mFloorBackgrounds = new Dictionary(true);
         buildLibraryMap();
      }
      
      public function get starlingLayerManager() : StarlingLayerManager
      {
         return mStarlingLayerManager;
      }
      
      public function get assetLoadingComponent() : AssetLoadingComponent
      {
         return mAssetLoadingComponent;
      }
      
      public function initializeBatch() : void
      {
         starlingLayerManager.cleanLayers();
      }
      
      protected function buildLibraryMap() : void
      {
         var _loc3_:int = 0;
         var _loc1_:Object = null;
         var _loc2_:Array = mFacade.libraryJson;
         while(_loc3_ < _loc2_.length)
         {
            _loc1_ = _loc2_[_loc3_];
            mLibraryMap.add(_loc1_.constant,_loc1_);
            _loc3_++;
         }
      }
      
      public function getPivotJson(constant:String) : Object
      {
         var _loc2_:Object = mLibraryMap.itemFor(constant);
         if(_loc2_)
         {
            return _loc2_.pivot;
         }
         return null;
      }
      
      public function buildViewFromAsset(inMovieClipKey:String, inX:Number, inY:Number, inScaleX:Number, inScaleY:Number, inRotation:Number, inIsOnStage:Boolean, inIsFiller:Boolean = false, inOnPlaced:Function = null) : void
      {
         var atlasPath:String;
         var assetClassName:String;
         var gmProp:GMProp = mFacade.gameMaster.propByConstant.itemFor(inMovieClipKey) as GMProp;
         if(gmProp == null)
         {
            Logger.warn("createProp constant not found in GM data: " + inMovieClipKey);
            return;
         }
         atlasPath = DBFacade.buildFullDownloadPath(gmProp.AtlasPath);
         assetClassName = gmProp.AssetClassName;
         assetLoadingComponent.queueStarlingAssetsForPath(atlasPath,function():void
         {
            if(mDisposed || mAssetLoadingComponent == null)
            {
               return;
            }
            var _loc2_:Texture = mAssetLoadingComponent.getTextureFromAssetManager(assetClassName,StarlingAssetMapper.getBiomeKeyFromPath(atlasPath));
            if(_loc2_ == null)
            {
               SwfFallbackDebug.report(mFacade,"TILE",inMovieClipKey + " (" + assetClassName + ")",atlasPath,"nothing drawn: no Starling texture for tile background in the floor biome atlas",true);
               return;
            }
            var _loc1_:StarlingView = onTextureAssetLoaded(_loc2_,inMovieClipKey,inX,inY,inScaleX,inScaleY,inRotation,inIsOnStage,5,"none");
            placeBackground(_loc1_,inIsFiller);
            if(inOnPlaced != null)
            {
               inOnPlaced(_loc1_);
            }
         },true);
      }
      
      public function onTextureAssetLoaded(inTexture:Texture, inMovieClipKey:String, inX:Number, inY:Number, inScaleX:Number, inScaleY:Number, inRotation:Number, inIsOnStage:Boolean, inTargetLayer:int = -1, inBlendMode:String = null) : StarlingView
      {
         inTargetLayer = resolveTargetLayer(inTargetLayer,"onTextureAssetLoaded");
         var _loc13_:StarlingView = new StarlingView(mFacade,inMovieClipKey);
         var _loc11_:Image = new StarlingSceneryImage(inTexture);
         _loc11_.name = inMovieClipKey;
         _loc11_.scaleX = inScaleX;
         _loc11_.scaleY = inScaleY;
         var _loc12_:Object = getPivotJson(inMovieClipKey);
         if(_loc12_ != null)
         {
            _loc11_.pivotX = _loc12_.pivotX;
            _loc11_.pivotY = _loc12_.pivotY;
         }
         _loc11_.touchable = false;
         _loc11_.pixelSnapping = false;
         if(inBlendMode != null)
         {
            _loc11_.blendMode = inBlendMode;
         }
         _loc11_.visible = true;
         _loc13_.image = _loc11_;
         _loc13_.x = inX;
         _loc13_.y = inY;
         _loc13_.rotation = inRotation;
         addChildToLayer(_loc13_,inTargetLayer);
         return _loc13_;
      }
      
      public function onAnimationLoaded(inAnimation:Animation, inMovieClipKey:String, inX:Number, inY:Number, inScaleX:Number, inScaleY:Number, inRotation:Number, inIsOnStage:Boolean, inTargetLayer:int = -1, inBlendMode:String = null) : StarlingView
      {
         inTargetLayer = resolveTargetLayer(inTargetLayer,"onAnimationLoaded");
         var _loc11_:StarlingView = new StarlingView(mFacade,inMovieClipKey);
         if(inBlendMode != null)
         {
            inAnimation.blendMode = inBlendMode;
         }
         _loc11_.animation = inAnimation;
         _loc11_.x = inX;
         _loc11_.y = inY;
         _loc11_.scaleX = inScaleX;
         _loc11_.scaleY = inScaleY;
         _loc11_.rotation = inRotation;
         addChildToLayer(_loc11_,inTargetLayer);
         return _loc11_;
      }
      
      private function resolveTargetLayer(inTargetLayer:int, inCallerName:String) : int
      {
         if(inTargetLayer == -1)
         {
            inTargetLayer = 10;
         }
         if(starlingLayerManager.getLayer(inTargetLayer) == null)
         {
            Logger.warn(inCallerName + ": no Starling layer for index " + inTargetLayer + ", falling back to SORTED");
            return 20;
         }
         return inTargetLayer;
      }
      
      private function addChildToLayer(inChild:StarlingView, inLayer:int) : void
      {
         starlingLayerManager.getLayer(inLayer).addChild(inChild);
         starlingLayerManager.markLayerDirty(inLayer);
      }
      
      private function placeBackground(inChild:StarlingView, inIsFiller:Boolean) : void
      {
         var _loc4_:int = 0;
         var _loc5_:DisplayObjectContainer = inChild.parent;
         if(!inIsFiller)
         {
            mFloorBackgrounds[inChild] = true;
            _loc5_.setChildIndex(inChild,0);
            return;
         }
         var _loc3_:int = 0;
         _loc4_ = 0;
         while(_loc4_ < _loc5_.numChildren)
         {
            if(mFloorBackgrounds[_loc5_.getChildAt(_loc4_)])
            {
               _loc3_++;
            }
            _loc4_++;
         }
         _loc5_.setChildIndex(inChild,_loc3_);
      }
      
      public function destroy() : void
      {
         mDisposed = true;
         mFacade = null;
         mAssetLoadingComponent = null;
         mStarlingLayerManager.cleanLayers();
         mStarlingLayerManager = null;
         mLibraryMap = null;
         mFloorBackgrounds = null;
      }
   }
}

