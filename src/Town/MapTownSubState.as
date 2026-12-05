package Town
{
   import Account.FriendInfo;
   import Brain.AssetRepository.AssetLoadingComponent;
   import Brain.Clock.GameClock;
   import Brain.Event.EventComponent;
   import Brain.Render.MovieClipRenderController;
   import Brain.WorkLoop.LogicalWorkComponent;
   import Facade.DBFacade;
   import Facade.Locale;
   import GameMasterDictionary.GMInventoryBase;
   import UI.Leaderboard.UILeaderboard;
   import UI.Map.UIMapWorldMap;
   import flash.display.MovieClip;
   import flash.events.Event;
   
   public class MapTownSubState extends TownSubState
   {
      
      public static const SCREENS_PATH:String = "Resources/Art2D/UI/db_UI_screens.swf";
      
      public static const NAME:String = "MapTownSubState";
      
      private var mScreensMovieClip:MovieClip;
      
      private var mWorkComponent:LogicalWorkComponent;
      
      private var mEventComponent:EventComponent;
      
      private var mAssetLoadingComponent:AssetLoadingComponent;
      
      private var mClipRenderController:MovieClipRenderController;
      
      private var mWorldMap:UIMapWorldMap;
      
      private var mUILeaderboard:UILeaderboard;
      
      public function MapTownSubState(dbFacade:DBFacade, townStateMachine:TownStateMachine)
      {
         super(dbFacade,townStateMachine,"MapTownSubState");
         mAssetLoadingComponent = new AssetLoadingComponent(dbFacade);
      }
      
      override protected function setupState() : void
      {
         super.setupState();
         mWorkComponent = new LogicalWorkComponent(mDBFacade,"MapTownSubState");
         mEventComponent = new EventComponent(mDBFacade);
         mWorldMap = new UIMapWorldMap(mDBFacade,mRootMovieClip,mTownStateMachine.townSwf,mTownStateMachine);
      }
      
      public function animateEntry() : void
      {
         if(mDBFacade.featureFlags.getFlagValue("want-town-animations"))
         {
            if(mTownStateMachine.townHeader.rootMovieClip != null)
            {
               mTownStateMachine.townHeader.rootMovieClip.visible = false;
               mWorkComponent.doLater(0.20833333333333334,function(param1:GameClock):void
               {
                  if(mTownStateMachine)
                  {
                     mTownStateMachine.townHeader.animateHeader();
                  }
               });
            }
         }
      }
      
      private function initMap() : void
      {
         var tavernCallback:Function = function():void
         {
            mTownStateMachine.enterTavernState(true);
         };
         var inventoryCallback:Function = function():void
         {
            mTownStateMachine.enterInventoryState(true,GMInventoryBase.POWERUP_CATEGORY);
         };
         var shopCallback:Function = function():void
         {
            mTownStateMachine.enterShopState(true,"STUFF");
         };
         mWorldMap.initialize(tavernCallback,inventoryCallback,shopCallback,mTownStateMachine.enterHomeState);
         mUILeaderboard = mDBFacade.mainStateMachine.leaderboard;
         mUILeaderboard.setRootMovieClip(mRootMovieClip);
         mUILeaderboard.currentStateName = "MapTownSubState";
         mUILeaderboard.hidePopup();
         animateEntry();
         mTownStateMachine.townHeader.showCloseButton(true);
         mTownStateMachine.townHeader.title = Locale.getString("WORLD_MAP_HEADER");
      }
      
      override public function enterState() : void
      {
         super.enterState();
         mEventComponent.addListener(FriendInfo.FRIEND_SCORES_PARSED,function(param1:Event):void
         {
            mWorldMap.deinit();
            initMap();
            mWorldMap.releaseUltimateRampagePopup();
         });
         if(!mWorkComponent)
         {
            mWorkComponent = new LogicalWorkComponent(mDBFacade,"MapTownSubState");
         }
         initMap();
         super.resetHeaderLinks();
         super.setupHeaderLinks();
         mDBFacade.menuNavigationController.pushNewLayer("MAP_MENU",mTownStateMachine.townHeader.determineCallback,mWorldMap.getCurrentNodeButton(),mWorldMap.getCurrentNodeButton(),mWorldMap.showPreviousLeague,mWorldMap.showNextLeague);
         mWorldMap.releaseUltimateRampagePopup();
      }
      
      override public function exitState() : void
      {
         super.exitState();
         mDBFacade.playerActivityCount.dropHeldAction();
         mWorldMap.deinit();
         mDBFacade.menuNavigationController.popLayer("MAP_MENU");
         if(mWorkComponent)
         {
            mWorkComponent.destroy();
            mWorkComponent = null;
         }
         if(mClipRenderController)
         {
            mClipRenderController.destroy();
            mClipRenderController = null;
         }
         if(mEventComponent)
         {
            mEventComponent.removeAllListeners();
         }
      }
      
      override public function destroy() : void
      {
         if(mEventComponent)
         {
            mEventComponent.destroy();
            mEventComponent = null;
         }
         if(mAssetLoadingComponent)
         {
            mAssetLoadingComponent.destroy();
            mAssetLoadingComponent = null;
         }
         super.destroy();
      }
   }
}

