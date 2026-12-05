package UI.Popup
{
   import Brain.AssetRepository.SwfAsset;
   import Brain.Logger.Logger;
   import Facade.DBFacade;
   import Facade.Locale;
   import GameMasterDictionary.GMOffer;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.text.TextFormat;
   
   public class UIFlaggedPopup extends DBUITwoButtonPopup
   {
      
      public static const ACKNOWLEDGED_ATTRIBUTE:String = "seenFlaggedPopup";
      
      private var mRestrictionSignature:String;
      
      public function UIFlaggedPopup(dbFacade:DBFacade, isFlaggedDueToFamilySharingOwnerIsFlag:Boolean, isFlaggedDueToFamilySharingOwnerName:String, isFlaggedUntilAfterDate:String)
      {
         var _loc7_:String = null;
         var _loc9_:String = null;
         var _loc5_:String = null;
         var _loc8_:Function = null;
         var _loc10_:String = null;
         var _loc6_:Function = null;
         mRestrictionSignature = restrictionSignature(true,isFlaggedDueToFamilySharingOwnerIsFlag,isFlaggedUntilAfterDate);
         if(isFlaggedDueToFamilySharingOwnerIsFlag)
         {
            _loc7_ = Locale.getString("FLAGGED_POPUP_TITLE");
            _loc9_ = Locale.getString("FLAGGED_POPUP_MESSAGE_FAMILY_SHARING_OWNER") + "" + isFlaggedDueToFamilySharingOwnerName;
            _loc5_ = Locale.getString("OK");
            _loc8_ = closePopupAction;
            _loc10_ = Locale.getString("FLAGGED_READ_RULES");
            _loc6_ = readGameRules;
         }
         else if(isFlaggedUntilAfterDate != "" && isFlaggedUntilAfterDate != null)
         {
            _loc7_ = Locale.getString("FLAGGED_POPUP_TITLE");
            _loc9_ = Locale.getString("FLAGGED_POPUP_MESSAGE_UNTIL_DATE") + "\n" + isFlaggedUntilAfterDate;
            _loc5_ = Locale.getString("OK");
            _loc8_ = closePopupAction;
            _loc10_ = Locale.getString("FLAGGED_READ_RULES");
            _loc6_ = readGameRules;
         }
         else
         {
            _loc7_ = Locale.getString("FLAGGED_POPUP_TITLE");
            _loc9_ = Locale.getString("FLAGGED_POPUP_MESSAGE_NORMAL");
            _loc5_ = Locale.getString("OK");
            _loc8_ = closePopupAction;
            _loc10_ = Locale.getString("FLAGGED_READ_RULES");
            _loc6_ = readGameRules;
         }
         super(dbFacade,"ACCOUNT_FLAGGED_POPUP",_loc7_,_loc9_,_loc5_,_loc8_,_loc10_,_loc6_);
      }
      
      public static function restrictionSignature(isFlagged:Boolean, isFlaggedDueToFamilySharingOwnerIsFlag:Boolean, isFlaggedUntilAfterDate:String) : String
      {
         if(!isFlagged)
         {
            return "";
         }
         if(isFlaggedDueToFamilySharingOwnerIsFlag)
         {
            return "owner";
         }
         if(isFlaggedUntilAfterDate != "" && isFlaggedUntilAfterDate != null)
         {
            return "until:" + isFlaggedUntilAfterDate;
         }
         return "indefinite";
      }
      
      public static function shouldShow(currentSignature:String, acknowledgedSignature:String) : Boolean
      {
         return currentSignature != "" && currentSignature != acknowledgedSignature;
      }
      
      public static function shouldClearAcknowledgement(currentSignature:String, acknowledgedSignature:String) : Boolean
      {
         return currentSignature == "" && acknowledgedSignature != null && acknowledgedSignature != "";
      }
      
      private function readGameRules() : void
      {
         var _loc2_:URLRequest = null;
         var _loc1_:Boolean = Boolean(mDBFacade.mSteamworks.isOverlayEnabled());
         var _loc3_:Boolean = mDBFacade.stageRef.displayState == "fullScreenInteractive";
         if(_loc1_ && _loc3_)
         {
            Logger.debug("Using activateGameOverlayToStore to open steam page");
            mDBFacade.mSteamworks.activateGameOverlayToWebPage("https://steamcommunity.com/app/3053950/discussions/0/792200576013303398/");
         }
         else
         {
            Logger.debug("Using navigateToURL to open steam page because isOverlayEnabled:" + _loc1_ + " isFullscreen:" + _loc3_);
            _loc2_ = new URLRequest("https://steamcommunity.com/app/3053950/discussions/0/792200576013303398/");
            navigateToURL(_loc2_,"_blank");
         }
      }
      
      private function closePopupAction() : void
      {
         this.destroy();
      }
      
      override protected function close(callback:Function, offer:GMOffer = null) : void
      {
         if(mDBFacade && mDBFacade.dbAccountInfo && mDBFacade.dbAccountInfo.getAttribute("seenFlaggedPopup") != mRestrictionSignature)
         {
            mDBFacade.dbAccountInfo.alterAttribute("seenFlaggedPopup",mRestrictionSignature);
         }
         super.close(callback,offer);
      }
      
      override protected function setupUI(swfAsset:SwfAsset, titleText:String, content:*, allowClose:Boolean, closeCallback:Function) : void
      {
         var _loc6_:TextFormat = null;
         super.setupUI(swfAsset,titleText,content,allowClose,closeCallback);
         if(mMessage)
         {
            _loc6_ = mMessage.getTextFormat();
            _loc6_.size = int(_loc6_.size) - 2;
            mMessage.setTextFormat(_loc6_);
         }
      }
   }
}

