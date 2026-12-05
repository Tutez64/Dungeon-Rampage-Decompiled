package UI.InfiniteIsland
{
   import Brain.AssetRepository.SwfAsset;
   import Brain.Event.EventComponent;
   import Brain.Render.MovieClipRenderController;
   import Brain.Utils.TextUtil;
   import DistributedObjects.HeroGameObjectOwner;
   import Facade.DBFacade;
   import Facade.Locale;
   import GameMasterDictionary.GMChest;
   import GameMasterDictionary.GMDoober;
   import GeneratedCode.InfiniteRewardData;
   import UI.Popup.DBUITwoButtonPopup;
   import UI.Popup.ExitDungeonOptionsButton;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.Point;
   import flash.text.TextField;
   
   public class II_UIExitDungeonPopUp extends DBUITwoButtonPopup
   {
      
      protected static const SWF_SCREEN_PATH:String = "Resources/Art2D/UI/db_UI_screens.swf";
      
      protected static const POPUP_CLASS_NAME:String = "exitdungeon_infinite_popup";
      
      protected static const SWF_ITEM_PATH:String = "Resources/Art2D/Icons/Items/db_icons_items.swf";
      
      private static const OPTIONS_BUTTON_POSITION:Point = new Point(140,172);
      
      private var mOptionsCallback:Function;
      
      private var mOptionsButton:ExitDungeonOptionsButton;
      
      private var mItemAsset:SwfAsset;
      
      private var mCurrentRewardTF:TextField;
      
      private var mCoinTF:TextField;
      
      private var mRewardChests:Vector.<MovieClip>;
      
      private var mRewardSlots:Vector.<MovieClip>;
      
      private var mEventComponent:EventComponent;
      
      private var mRewards:Vector.<InfiniteRewardData>;
      
      private var mTotalGold:int;
      
      public function II_UIExitDungeonPopUp(dbFacade:DBFacade, leftCallback:Function, rightCallback:Function, optionsCallback:Function = null)
      {
         mOptionsCallback = optionsCallback;
         super(dbFacade,"EXIT_INFINITE_DUNGEON",Locale.getString("UI_HUD_EXIT_TITLE"),Locale.getString("II_UI_HUD_EXIT_MESSAGE"),Locale.getString("UI_HUD_EXIT_CONFIRM"),leftCallback,Locale.getString("UI_HUD_EXIT_CANCEL"),rightCallback);
      }
      
      override protected function setupUI(swfAsset:SwfAsset, titleText:String, content:*, allowClose:Boolean, closeCallback:Function) : void
      {
         var _loc6_:HeroGameObjectOwner = mDBFacade.gameObjectManager.getReferenceFromId(mDBFacade.dbAccountInfo.activeAvatarInfo.id) as HeroGameObjectOwner;
         if(_loc6_ == null || _loc6_.distributedDungeonFloor == null || _loc6_.distributedDungeonFloor.parentArea == null)
         {
            throw new Error("Infinite exit popup requires an active Infinite Dungeon");
         }
         mRewards = _loc6_.distributedDungeonFloor.parentArea.infiniteRewardData;
         mTotalGold = _loc6_.distributedDungeonFloor.parentArea.infiniteTotalGold;
         super.setupUI(swfAsset,titleText,content,allowClose,closeCallback);
         if(mOptionsCallback != null)
         {
            mOptionsButton = new ExitDungeonOptionsButton(mDBFacade,mAssetLoadingComponent,mPopup,OPTIONS_BUTTON_POSITION,mCloseButton,null,mOptionsCallback);
         }
         mEventComponent = new EventComponent(mDBFacade);
         mCurrentRewardTF = mPopup.current_reward.label_currentReward;
         mCoinTF = mPopup.coin_count;
         mRewardSlots = new Vector.<MovieClip>();
         mRewardSlots.push(mPopup.current_reward.loot_01);
         mRewardSlots.push(mPopup.current_reward.loot_02);
         mRewardSlots.push(mPopup.current_reward.loot_03);
         mRewardSlots.push(mPopup.current_reward.loot_04);
         mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath("Resources/Art2D/Icons/Items/db_icons_items.swf"),itemsLoaded);
      }
      
      override protected function handleInputCalledClosed() : void
      {
         if(mDBFacade.hud)
         {
            mDBFacade.hud.suppressNextExitMenuToggle();
         }
         super.handleInputCalledClosed();
      }
      
      private function itemsLoaded(swfAsset:SwfAsset) : void
      {
         mItemAsset = swfAsset;
         init();
      }
      
      private function init() : void
      {
         var _loc1_:InfiniteRewardData = null;
         var _loc2_:Boolean = false;
         var _loc3_:GMDoober = null;
         var _loc7_:GMChest = null;
         var _loc8_:Class = null;
         var _loc4_:MovieClip = null;
         var _loc6_:MovieClipRenderController = null;
         Locale.setText(mCurrentRewardTF,"II_DINGELPUS_EXIT_POPUP_CURRENT_REWARD");
         mRewardChests = new Vector.<MovieClip>();
         var _loc5_:int = 0;
         for each(_loc1_ in mRewards)
         {
            if(_loc5_ < mRewardSlots.length)
            {
               _loc2_ = false;
               if(_loc1_.status == 1)
               {
                  _loc2_ = true;
               }
               else
               {
                  if(_loc1_.status == 0)
                  {
                     break;
                  }
                  if(_loc1_.status == 3)
                  {
                     continue;
                  }
               }
               _loc3_ = mDBFacade.gameMaster.dooberById.itemFor(_loc1_.dooberId);
               _loc7_ = mDBFacade.gameMaster.chestsById.itemFor(_loc3_.ChestId);
               _loc8_ = mItemAsset.getClass(_loc7_.IconName);
               _loc4_ = new _loc8_();
               if(_loc5_ == 0)
               {
                  _loc4_.scaleY = 0.57;
                  _loc4_.scaleX = 0.57;
               }
               else
               {
                  _loc4_.scaleY = 0.72;
                  _loc4_.scaleX = 0.72;
               }
               if(_loc2_)
               {
                  desaturate(_loc4_);
               }
               _loc6_ = new MovieClipRenderController(mDBFacade,_loc4_);
               _loc6_.loop = false;
               _loc6_.stop();
               mRewardSlots[_loc5_].addChild(_loc4_);
               mRewardSlots[_loc5_].loot.visible = false;
               mRewardChests.push(_loc4_);
            }
            _loc5_++;
         }
         TextUtil.setText(mPopup.current_reward.coin_count,mTotalGold.toString());
      }
      
      public function desaturate(obj:DisplayObject) : void
      {
         var _loc2_:Number = 0.212671;
         var _loc5_:Number = 0.71516;
         var _loc3_:Number = 0.072169;
         var _loc6_:Number = 0.7;
         var _loc4_:Number = 0.6;
         var _loc7_:Number = 0.5;
         var _loc8_:Array = [_loc2_ * _loc6_,_loc5_ * _loc6_,_loc3_ * _loc6_,0,0,_loc2_ * _loc4_,_loc5_ * _loc4_,_loc3_ * _loc4_,0,0,_loc2_ * _loc7_,_loc5_ * _loc7_,_loc3_ * _loc7_,0,0,0,0,0,1,0];
         obj.filters = [new ColorMatrixFilter(_loc8_)];
      }
      
      override protected function getSwfPath() : String
      {
         return "Resources/Art2D/UI/db_UI_screens.swf";
      }
      
      override protected function getClassName() : String
      {
         return "exitdungeon_infinite_popup";
      }
      
      override public function destroy() : void
      {
         if(mDBFacade == null)
         {
            return;
         }
         if(mEventComponent)
         {
            mEventComponent.destroy();
            mEventComponent = null;
         }
         if(mOptionsButton)
         {
            mOptionsButton.destroy();
            mOptionsButton = null;
         }
         mOptionsCallback = null;
         mRewards = null;
         if(mDBFacade.hud)
         {
            mDBFacade.hud.clearExitMenu();
         }
         super.destroy();
      }
      
      override protected function setupMenuNavigation() : void
      {
         mCloseButton.isAbove(mRightButton);
         mRightButton.isAbove(mLeftButton);
      }
   }
}

