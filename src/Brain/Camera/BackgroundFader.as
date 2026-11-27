package Brain.Camera
{
   import Brain.Clock.GameClock;
   import Brain.Facade.Facade;
   import Brain.Logger.Logger;
   import Brain.Utils.MemoryTracker;
   import Brain.WorkLoop.LogicalWorkComponent;
   import Brain.WorkLoop.Task;
   import flash.display.Sprite;
   import flash.geom.Vector3D;
   
   public class BackgroundFader
   {
      
      public static const TYPE:String = "fadebackground";
      
      private var mFacade:Facade;
      
      private var mExcludes:Array;
      
      private var mRequests:Object = {};
      
      private var mNextFadeId:uint = 1;
      
      private var mRectSprite:Sprite;
      
      private var mActive:Boolean = false;
      
      private var mCurrentAlpha:Number = 0;
      
      private var mDuration:uint;
      
      private var mTransitionDuration:Number;
      
      private var mColor:Vector3D;
      
      private var mOffset:Number;
      
      private var mAlpha:Number;
      
      private var mWorkComponent:LogicalWorkComponent;
      
      private var mFadeTask:Task;
      
      private var mFramesElapsed:uint;
      
      private var mStartTop:Number;
      
      private var mStartLeft:Number;
      
      private const mPadding:Number = 1300;
      
      public function BackgroundFader(facade:Facade)
      {
         super();
         mFramesElapsed = 0;
         mFacade = facade;
         mWorkComponent = new LogicalWorkComponent(facade,"BackgroundFader");
         MemoryTracker.track(mWorkComponent,"LogicalWorkComponent - created in BackgroundFader()","brain");
      }
      
      public function doFade(excludes:Array, duration:uint, transitionDur:Number, color:Vector3D, alpha:Number) : uint
      {
         var _loc8_:int = 0;
         var _loc6_:uint = mNextFadeId++;
         mRequests[_loc6_] = excludes;
         if(!mActive)
         {
            mDuration = duration;
            mTransitionDuration = transitionDur;
            mColor = new Vector3D(color.x,color.y,color.z);
            mAlpha = alpha;
            mOffset = alpha / transitionDur;
            mExcludes = excludes.concat();
            execute();
         }
         else
         {
            _loc8_ = mDuration - mFramesElapsed;
            mDuration = _loc8_ > duration ? _loc8_ : duration;
            mTransitionDuration = transitionDur;
            mFramesElapsed = 0;
            mAlpha = mAlpha > alpha ? mAlpha : alpha;
            mOffset = mAlpha / mTransitionDuration;
            for each(var _loc7_:Sprite in excludes)
            {
               if(mExcludes.indexOf(_loc7_) < 0)
               {
                  mExcludes.push(_loc7_);
                  mFacade.sceneGraphManager.addChild(_loc7_,46);
               }
            }
         }
         return _loc6_;
      }
      
      public function cancelFade(requestId:uint) : void
      {
         if(!mActive || mRequests[requestId] == null)
         {
            return;
         }
         for each(var _loc2_:Sprite in mRequests[requestId])
         {
            if(!excludedByOther(_loc2_,requestId))
            {
               mExcludes.splice(mExcludes.indexOf(_loc2_),1);
               if(_loc2_.parent != null)
               {
                  mFacade.sceneGraphManager.addChild(_loc2_,20);
               }
            }
         }
         delete mRequests[requestId];
         if(mExcludes.length == 0)
         {
            ResetFade();
         }
      }
      
      private function excludedByOther(sprite:Sprite, skipId:uint) : Boolean
      {
         for each(var _loc3_:Array in mRequests)
         {
            if(_loc3_ != mRequests[skipId] && _loc3_.indexOf(sprite) >= 0)
            {
               return true;
            }
         }
         return false;
      }
      
      private function execute() : void
      {
         if(mFramesElapsed != 0)
         {
            ResetFade();
         }
         mFramesElapsed = 0;
         mActive = true;
         mCurrentAlpha = 0;
         if(mFacade.starlingLayerManager == null)
         {
            mRectSprite = new Sprite();
            MemoryTracker.track(mRectSprite,"Sprite - fade rect created in BackgroundFader.execute()","brain");
            mRectSprite.graphics.beginFill(mColor.x << 16 | mColor.y << 8 | mColor.z,1);
            mStartTop = mFacade.camera.visibleRectangle.top - 1300 * 0.5;
            mStartLeft = mFacade.camera.visibleRectangle.left - 1300 * 0.5;
            mRectSprite.graphics.drawRect(mStartLeft,mStartTop,mFacade.stageRef.fullScreenWidth + 1300,mFacade.stageRef.fullScreenHeight + 1300);
            mRectSprite.graphics.endFill();
            mRectSprite.cacheAsBitmap = true;
            mRectSprite.alpha = 0;
            mFacade.sceneGraphManager.addChild(mRectSprite,42);
         }
         for each(var _loc1_:Sprite in mExcludes)
         {
            mFacade.sceneGraphManager.addChild(_loc1_,46);
         }
         mFadeTask = mWorkComponent.doEveryFrame(UpdateBackgroundFade);
      }
      
      public function UpdateBackgroundFade(clock:GameClock) : void
      {
         if(!mActive)
         {
            Logger.error("BackgroundFader inactive");
            return;
         }
         if(mRectSprite != null)
         {
            mRectSprite.x = mFacade.camera.visibleRectangle.left - mStartLeft - 1300 * 0.5;
            mRectSprite.y = mFacade.camera.visibleRectangle.top - mStartTop - 1300 * 0.5;
         }
         mFramesElapsed = mFramesElapsed + 1;
         if(mFramesElapsed <= mTransitionDuration)
         {
            mCurrentAlpha += mOffset;
            mCurrentAlpha = Math.min(mCurrentAlpha,mAlpha);
         }
         else if(mFramesElapsed >= mDuration - mTransitionDuration)
         {
            mCurrentAlpha -= mOffset;
            mCurrentAlpha = Math.max(mCurrentAlpha,0);
         }
         if(mRectSprite != null)
         {
            mRectSprite.alpha = mCurrentAlpha;
         }
         if(mFramesElapsed > mDuration)
         {
            ResetFade();
            return;
         }
      }
      
      private function ResetFade() : void
      {
         mFramesElapsed = 0;
         mActive = false;
         mCurrentAlpha = 0;
         if(mRectSprite != null)
         {
            mFacade.sceneGraphManager.removeChild(mRectSprite);
            mRectSprite = null;
         }
         for each(var _loc1_:Sprite in mExcludes)
         {
            if(_loc1_.parent != null)
            {
               mFacade.sceneGraphManager.addChild(_loc1_,20);
            }
         }
         mExcludes = null;
         mRectSprite = null;
         mRequests = {};
         mFadeTask.destroy();
         mFadeTask = null;
      }
      
      public function get color() : uint
      {
         return mColor ? mColor.x << 16 | mColor.y << 8 | mColor.z : 0;
      }
      
      public function get alpha() : Number
      {
         return mActive ? mCurrentAlpha : 0;
      }
      
      public function forceStop() : void
      {
         if(mFadeTask && mActive)
         {
            ResetFade();
         }
      }
      
      public function destroy() : void
      {
         if(mFadeTask)
         {
            mFadeTask.destroy();
            mFadeTask = null;
         }
         if(mWorkComponent)
         {
            mWorkComponent.destroy();
            mWorkComponent = null;
         }
      }
   }
}

