package Town
{
   import Brain.AssetRepository.AssetLoader;
   import Brain.Event.EventListeners;
   import Brain.Render.Tweens.Linear;
   import Brain.Render.Tweens.TweenHandle;
   import Facade.DBFacade;
   import Facade.Locale;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.events.MouseEvent;
   import flash.filesystem.File;
   import flash.filesystem.FileStream;
   import flash.geom.Matrix;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class CreditsTownSubState extends TownSubState
   {
      
      private static const SCROLL_SPEED:uint = 250;
      
      private static const BITMAP_SCALE:uint = 2;
      
      private static const BOTTOM_OF_THE_SCREEN_Y:uint = 603;
      
      private static const KICKSTARTER_BACKER_HEADER_STRING:String = "Kickstarters Backers!";
      
      public static const NAME:String = "CreditsTownSubState";
      
      private static const Headers:Vector.<String> = Vector.<String>(["Dungeon Rampage\'s Revivalist","Gamebreaking Studios","Original Developers","Additional Help","Special Thanks","Additional Thanks","Kickstarters Backers!"]);
      
      private var mHeaderLines:Vector.<int> = Vector.<int>([]);
      
      private var mTween:TweenHandle;
      
      private var mFile:File;
      
      private var mFileStream:FileStream;
      
      private var mFileContents:String;
      
      private var mHeaderFormat:TextFormat;
      
      private var mDevFormat:TextFormat;
      
      private var mBitMapData:BitmapData;
      
      private var mBitMapMatrix:Matrix;
      
      private var mBitMapCreator:Bitmap;
      
      private var mCreditsBitMap:Bitmap;
      
      public function CreditsTownSubState(dbFacade:DBFacade, townStateMachine:TownStateMachine)
      {
         super(dbFacade,townStateMachine,"CreditsTownSubState");
      }
      
      override protected function setupState() : void
      {
         super.setupState();
         mHeaderFormat = new TextFormat();
         mHeaderFormat.color = 16711680;
         mHeaderFormat.bold = true;
         mHeaderFormat.size = 40;
         mDevFormat = new TextFormat();
         mDevFormat.size = 20;
      }
      
      override public function enterState() : void
      {
         super.enterState();
         mFile = AssetLoader.resolveFile("Resources/credits.txt");
         mFileStream = new FileStream();
         mFileStream.open(mFile,"read");
         mFileContents = mFileStream.readUTFBytes(mFileStream.bytesAvailable);
         mFileStream.close();
         mTownStateMachine.townHeader.showCloseButton(true);
         mTownStateMachine.townHeader.title = Locale.getString("CREDITS_HEADER");
         mRootMovieClip.label.text = mFileContents;
         mRootMovieClip.label.selectable = false;
         mRootMovieClip.label.autoSize = "center";
         applyHeaderFormatting();
         mCreditsBitMap = textFieldToBitmap(mRootMovieClip.label);
         mRootMovieClip.addChild(mCreditsBitMap);
         mRootMovieClip.label.visible = false;
         mCreditsBitMap.y = 603 + 100;
         mCreditsBitMap.x = mRootMovieClip.label.x;
         mTween = mDBFacade.mTween.tweenMaxTo(mCreditsBitMap,250,{
            "y":603 - mRootMovieClip.label.height,
            "ease":Linear.easeNone,
            "onComplete":onTweenCompleted
         });
         EventListeners.add(mRoot,"mouseUp",resumeAutoScroll);
         EventListeners.add(mRoot,"mouseWheel",onScrollWheel);
         EventListeners.add(mRoot,"mouseDown",stopAutoScroll);
         super.resetHeaderLinks();
         super.setupHeaderLinks();
         mDBFacade.menuNavigationController.pushNewLayer("CREDITS_MENU",mTownStateMachine.townHeader.determineCallback,mTownStateMachine.townHeader.closeButton,mTownStateMachine.townHeader.closeButton);
      }
      
      private function textFieldToBitmap(tf:TextField) : Bitmap
      {
         mBitMapData = new BitmapData(tf.width * 2,tf.height * 2,true,0);
         mBitMapMatrix = new Matrix();
         mBitMapMatrix.scale(2,2);
         mBitMapData.draw(tf,mBitMapMatrix,null,null,null,true);
         mBitMapCreator = new Bitmap(mBitMapData,"auto",true);
         mBitMapCreator.scaleX = mBitMapCreator.scaleY = 1 / 2;
         return mBitMapCreator;
      }
      
      private function applyHeaderFormatting() : void
      {
         var _loc6_:int = 0;
         var _loc4_:String = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc11_:int = 0;
         var _loc10_:Array = mFileContents.split("\n");
         mHeaderLines.length = 0;
         var _loc5_:int = 0;
         _loc6_ = 0;
         while(_loc6_ < _loc10_.length)
         {
            _loc4_ = _loc10_[_loc6_];
            if(_loc4_.indexOf("Kickstarters Backers!") != -1)
            {
               _loc5_ = _loc6_;
            }
            for each(var _loc7_:String in Headers)
            {
               if(_loc4_.indexOf(_loc7_) != -1)
               {
                  mHeaderLines.push(_loc6_);
               }
            }
            _loc6_++;
         }
         var _loc3_:int = _loc5_;
         _loc8_ = 0;
         while(_loc8_ < mHeaderLines.length)
         {
            if(mHeaderLines[_loc8_] > _loc3_)
            {
               _loc3_ = mHeaderLines[_loc8_];
            }
            _loc8_++;
         }
         var _loc1_:Vector.<int> = new Vector.<int>(_loc3_ + 1);
         var _loc2_:Vector.<int> = new Vector.<int>(_loc3_ + 1);
         _loc9_ = 0;
         while(_loc9_ <= _loc3_)
         {
            _loc1_[_loc9_] = mRootMovieClip.label.getLineOffset(_loc9_);
            _loc2_[_loc9_] = mRootMovieClip.label.getLineLength(_loc9_);
            _loc9_++;
         }
         _loc9_ = 0;
         while(_loc9_ <= _loc5_)
         {
            mRootMovieClip.label.setTextFormat(mDevFormat,_loc1_[_loc9_],_loc1_[_loc9_] + _loc2_[_loc9_]);
            _loc9_++;
         }
         _loc8_ = 0;
         while(_loc8_ < mHeaderLines.length)
         {
            _loc11_ = mHeaderLines[_loc8_];
            mRootMovieClip.label.setTextFormat(mHeaderFormat,_loc1_[_loc11_],_loc1_[_loc11_] + _loc2_[_loc11_]);
            _loc8_++;
         }
      }
      
      private function onScrollWheel(event:MouseEvent) : void
      {
         if(event.delta > 0)
         {
            mDBFacade.mTween.reverseTween(mTween);
         }
         else if(event.delta < 0)
         {
            mDBFacade.mTween.playTween(mTween);
         }
      }
      
      private function resumeAutoScroll(event:MouseEvent) : void
      {
         mDBFacade.mTween.resumeTween(mTween);
      }
      
      private function stopAutoScroll(event:MouseEvent) : void
      {
         mDBFacade.mTween.pauseTween(mTween);
      }
      
      private function onTweenCompleted() : void
      {
         mDBFacade.steamAchievementsHelper.unlockAchievement("WATCH_CREDITS");
      }
      
      override public function exitState() : void
      {
         mDBFacade.menuNavigationController.popLayer("CREDITS_MENU");
         super.exitState();
         EventListeners.remove(mRoot,"mouseDown",stopAutoScroll);
         EventListeners.remove(mRoot,"mouseUp",resumeAutoScroll);
         EventListeners.remove(mRoot,"mouseWheel",onScrollWheel);
         mBitMapData.dispose();
         mRootMovieClip.removeChild(mCreditsBitMap);
         mBitMapData = null;
         mBitMapMatrix = null;
         mBitMapCreator = null;
         mCreditsBitMap = null;
         mFile = null;
         mFileStream = null;
         mFileContents = null;
         if(mTween)
         {
            mDBFacade.mTween.killTween(mTween);
         }
      }
      
      override public function destroy() : void
      {
         mHeaderLines = null;
         mHeaderFormat = null;
         mDevFormat = null;
         super.destroy();
      }
   }
}

