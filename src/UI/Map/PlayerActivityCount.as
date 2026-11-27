package UI.Map
{
   import Brain.AssetRepository.AssetLoaderInfo;
   import Brain.AssetRepository.AssetRepository;
   import Brain.AssetRepository.JsonAsset;
   import Brain.Clock.GameClock;
   import Brain.Logger.Logger;
   import Brain.WorkLoop.DoLater;
   import Config.ServiceDiscoveryLoader;
   import Facade.DBFacade;
   import Facade.Locale;
   import flash.filters.GlowFilter;
   import flash.utils.getTimer;
   
   public class PlayerActivityCount
   {
      
      private static const PLAYER_ACTIVITY_LOCALE_PREFIX:String = "PLAYER_ACTIVITY_";
      
      private static const CHECK_FRESH_MS:int = 60000;
      
      private static const HOLD_MS:int = 3000;
      
      public static const UI_POPULATION_ACTIVE_FILTER:GlowFilter = new GlowFilter(3457628,1,6,6,12);
      
      public static const UI_POPULATION_POPULAR_FILTER:GlowFilter = new GlowFilter(9909442,1,6,6,12);
      
      public static const UI_POPULATION_BUSTLING_FILTER:GlowFilter = new GlowFilter(12727407,1,6,6,12);
      
      public static const UI_POPULATION_RAMPAGING_FILTER:GlowFilter = new GlowFilter(12727348,1,6,6,12);
      
      public var publicDungeonActivityLevel:Object = {};
      
      private var mDBFacade:DBFacade;
      
      private var mAssetRepository:AssetRepository;
      
      private var mStatusURL:String;
      
      private var mChecksInFlight:int;
      
      private var mLastCheckStartMs:int = -60000;
      
      private var mHeldAction:Function;
      
      private var mHoldTimeout:DoLater;
      
      public function PlayerActivityCount(dbFacade:DBFacade)
      {
         super();
         mDBFacade = dbFacade;
         mAssetRepository = dbFacade.assetRepository;
         mStatusURL = dbFacade.webServicesUrl + "/game-status";
         fetch(false);
      }
      
      public function getPopulationGlow(activityLevel:String) : GlowFilter
      {
         if(activityLevel)
         {
            activityLevel = activityLevel.toUpperCase();
            if(activityLevel == "QUIET")
            {
               return null;
            }
            if(activityLevel == "ACTIVE")
            {
               return UI_POPULATION_ACTIVE_FILTER;
            }
            if(activityLevel == "POPULAR")
            {
               return UI_POPULATION_POPULAR_FILTER;
            }
            if(activityLevel == "BUSTLING")
            {
               return UI_POPULATION_BUSTLING_FILTER;
            }
            if(activityLevel == "RAMPAGING!")
            {
               return UI_POPULATION_RAMPAGING_FILTER;
            }
         }
         return null;
      }
      
      public function fetchPublicDungeonActivityLevel(gameClock:GameClock = null) : void
      {
         fetch(true);
      }
      
      public function afterMaintenanceCheck(action:Function) : void
      {
         if(mHeldAction == null)
         {
            if(mChecksInFlight == 0 && getTimer() - mLastCheckStartMs >= 60000)
            {
               fetch(true);
            }
            if(mChecksInFlight == 0 || getTimer() - mLastCheckStartMs >= 3000)
            {
               action();
               return;
            }
         }
         mHeldAction = action;
         if(mHoldTimeout == null)
         {
            mHoldTimeout = mDBFacade.realClockWorkManager.doLater(3000 / 1000,function(param1:GameClock = null):void
            {
               mHoldTimeout = null;
               Logger.warn("game-status maintenance check took over 3000ms; going ahead without it");
               releaseHeldAction();
            },false,"PlayerActivityCount.hold");
         }
      }
      
      public function dropHeldAction() : void
      {
         mHeldAction = null;
         if(mHoldTimeout != null)
         {
            mDBFacade.realClockWorkManager.removeDoLater(mHoldTimeout);
            mHoldTimeout = null;
         }
      }
      
      private function releaseHeldAction() : void
      {
         var _loc1_:Function = mHeldAction;
         dropHeldAction();
         if(_loc1_ != null && mDBFacade.mainStateMachine.currentStateName == "TownState")
         {
            _loc1_();
         }
      }
      
      private function fetch(obeyMaintenance:Boolean) : void
      {
         var info:AssetLoaderInfo;
         if(obeyMaintenance)
         {
            mChecksInFlight = mChecksInFlight + 1;
            mLastCheckStartMs = getTimer();
         }
         info = new AssetLoaderInfo(mStatusURL,false);
         mAssetRepository.getJsonAsset(info,function(param1:JsonAsset):void
         {
            if(param1.json && param1.json.publicDungeonActivityLevel)
            {
               publicDungeonActivityLevel = param1.json.publicDungeonActivityLevel;
            }
            if(obeyMaintenance)
            {
               checkFinished(ServiceDiscoveryLoader.maintenanceMessage(param1.json));
            }
         },function():void
         {
            Logger.warn("game-status request failed: " + mStatusURL);
            if(obeyMaintenance)
            {
               checkFinished(null);
            }
         });
      }
      
      private function checkFinished(message:String) : void
      {
         mChecksInFlight = mChecksInFlight - 1;
         if(message != null)
         {
            dropHeldAction();
            enterMaintenance(message);
         }
         else
         {
            releaseHeldAction();
         }
      }
      
      private function enterMaintenance(message:String) : void
      {
         if(mDBFacade.mainStateMachine.currentStateName != "TownState")
         {
            return;
         }
         Logger.info("game-status carried a maintenance message; showing the exit-only popup");
         mDBFacade.mDistributedObjectManager.enterSocketErrorState(1504,message);
      }
      
      public function getActivityString(id:int) : String
      {
         var _loc2_:String = null;
         if(publicDungeonActivityLevel)
         {
            _loc2_ = publicDungeonActivityLevel[id] as String;
            if(_loc2_)
            {
               return getLocalizedActivityString(_loc2_.toUpperCase());
            }
         }
         return getLocalizedActivityString("UNKNOWN");
      }
      
      private function getLocalizedActivityString(activityString:String) : String
      {
         return Locale.getString("PLAYER_ACTIVITY_" + activityString);
      }
   }
}

