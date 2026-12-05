package UI.Inventory
{
   import Account.AvatarInfo;
   import Account.InventoryBaseInfo;
   import Account.ItemInfo;
   import Account.PetInfo;
   import Account.StackableInfo;
   import Brain.AssetRepository.AssetLoadingComponent;
   import Brain.AssetRepository.SwfAsset;
   import Brain.Logger.Logger;
   import Brain.SceneGraph.SceneGraphManager;
   import Brain.UI.UIButton;
   import Brain.UI.UIObject;
   import Brain.Utils.MemoryTracker;
   import Brain.Utils.TextUtil;
   import DBGlobals.DBGlobal;
   import Facade.DBFacade;
   import Facade.Locale;
   import UI.EquipPicker.HeroWithEquipPicker;
   import UI.EquipPicker.PetsWithEquipPicker;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   import flash.text.TextField;
   
   public class ItemInfoCard extends UIObject
   {
      
      private static const ITEM_ICON_GLOW:GlowFilter = new GlowFilter(16633879,1,18,18,3);
      
      private var mDBFacade:DBFacade;
      
      private var mInfo:InventoryBaseInfo;
      
      private var mAssetLoadingComponent:AssetLoadingComponent;
      
      private var mDescription:TextField;
      
      private var mItemParent:CardFocusIcon;
      
      private var mIconLoad:uint;
      
      private var mLabel:TextField;
      
      private var mTitleY:Number;
      
      private var mOriginalXValueForIcon:Number;
      
      private var mSellPriceLabel:TextField;
      
      internal var mSellButton:UIButton;
      
      internal var mEquipButton:UIButton;
      
      private var mOriginalPosForEquipButton:Point;
      
      private var mCloseButton:UIButton;
      
      private var mEquipPopup:EquipItemToSlotPopup;
      
      private var mSellItemCallback:Function;
      
      private var mHeroEquipPicker:HeroWithEquipPicker;
      
      private var mRefreshInventoryCallback:Function;
      
      private var mWeaponCard:WeaponInfoCard;
      
      private var mPetCard:PetInfoCard;
      
      private var mStackableCard:StackableInfoCard;
      
      private var mActiveCard:TypedItemInfoCard;
      
      public function ItemInfoCard(dbFacade:DBFacade, root:MovieClip, chargeTooltipClass:Class, heroEquipPicker:HeroWithEquipPicker, petEquipPicker:PetsWithEquipPicker, refreshInventoryCallback:Function, allowCloseButton:Boolean = true, sellItemCallback:Function = null, closeButtonCallback:Function = null)
      {
         super(dbFacade,root);
         mDBFacade = dbFacade;
         mHeroEquipPicker = heroEquipPicker;
         mRefreshInventoryCallback = refreshInventoryCallback;
         mAssetLoadingComponent = new AssetLoadingComponent(mDBFacade);
         mDescription = mRoot.description;
         mItemParent = new CardFocusIcon(mDBFacade,mRoot.item_icon,false,ITEM_ICON_GLOW);
         mOriginalXValueForIcon = mRoot.item_icon.x;
         mLabel = mRoot.label;
         mTitleY = mLabel.y;
         mSellButton = new UIButton(mDBFacade,mRoot.sell);
         mSellButton.rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
         Locale.setText(mSellButton.label,"ITEM_CARD_SELL");
         mSellPriceLabel = mRoot.sell.sell_text as TextField;
         mSellPriceLabel.text = "";
         mSellButton.enabled = false;
         mSellItemCallback = sellItemCallback;
         mSellButton.releaseCallback = function():void
         {
            mSellItemCallback(mInfo);
         };
         mEquipButton = new UIButton(mDBFacade,mRoot.equip);
         mEquipButton.rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
         mOriginalPosForEquipButton = new Point(mEquipButton.root.x,mEquipButton.root.y);
         mCloseButton = new UIButton(mDBFacade,mRoot.close);
         mCloseButton.rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
         mCloseButton.releaseCallback = closeButtonCallback;
         mCloseButton.visible = allowCloseButton;
         mWeaponCard = new WeaponInfoCard(this,mDBFacade,chargeTooltipClass);
         mPetCard = new PetInfoCard(this,mDBFacade,petEquipPicker);
         mStackableCard = new StackableInfoCard(this,mDBFacade);
         mWeaponCard.hide();
         mPetCard.hide();
         mStackableCard.hide();
         this.visible = false;
      }
      
      internal static function setGreyscale(nodes:Vector.<DisplayObject>, value:Boolean) : void
      {
         var _loc3_:ColorMatrixFilter = SceneGraphManager.getGrayScaleSaturationFilter(5);
         for each(var _loc4_:DisplayObject in nodes)
         {
            if(_loc4_)
            {
               _loc4_.filters = value ? [_loc3_] : [];
            }
         }
      }
      
      override public function destroy() : void
      {
         mItemParent.destroy();
         mItemParent = null;
         mWeaponCard.destroy();
         mPetCard.destroy();
         mStackableCard.destroy();
         mWeaponCard = null;
         mPetCard = null;
         mStackableCard = null;
         mActiveCard = null;
         mDBFacade = null;
         mAssetLoadingComponent.destroy();
         mSellButton.destroy();
         mEquipButton.destroy();
         mCloseButton.destroy();
         super.destroy();
      }
      
      public function set info(info:InventoryBaseInfo) : void
      {
         closeEquipCallback();
         mInfo = info;
         var _loc2_:TypedItemInfoCard = cardFor(info);
         if(mActiveCard != null && mActiveCard != _loc2_)
         {
            mActiveCard.hide();
         }
         mActiveCard = _loc2_;
         if(_loc2_ == null)
         {
            mRoot.visible = false;
            return;
         }
         resetSharedWidgets();
         _loc2_.show(info);
         mRoot.visible = true;
      }
      
      public function clear() : void
      {
         this.info = null;
      }
      
      private function cardFor(info:InventoryBaseInfo) : TypedItemInfoCard
      {
         if(info is ItemInfo)
         {
            return mWeaponCard;
         }
         if(info is StackableInfo)
         {
            return mStackableCard;
         }
         if(info is PetInfo)
         {
            return mPetCard;
         }
         return null;
      }
      
      private function resetSharedWidgets() : void
      {
         mEquipButton.root.x = mOriginalPosForEquipButton.x;
         mEquipButton.root.y = mOriginalPosForEquipButton.y;
         mLabel.y = mTitleY;
         mDescription.visible = true;
         setIconOffset(0);
      }
      
      internal function get title() : TextField
      {
         return mLabel;
      }
      
      internal function get titleY() : Number
      {
         return mTitleY;
      }
      
      internal function get description() : TextField
      {
         return mDescription;
      }
      
      internal function get itemIcon() : CardFocusIcon
      {
         return mItemParent;
      }
      
      internal function get assetLoader() : AssetLoadingComponent
      {
         return mAssetLoadingComponent;
      }
      
      internal function get heroEquipPicker() : HeroWithEquipPicker
      {
         return mHeroEquipPicker;
      }
      
      internal function get refreshInventoryCallback() : Function
      {
         return mRefreshInventoryCallback;
      }
      
      internal function setIconOffset(offsetX:Number) : void
      {
         mRoot.icon_slot.x = mOriginalXValueForIcon + offsetX;
         mItemParent.root.x = mOriginalXValueForIcon + offsetX;
      }
      
      internal function showSellPrice(price:uint) : void
      {
         mSellButton.enabled = true;
         mSellButton.visible = true;
         TextUtil.setText(mSellPriceLabel,price.toString());
         mSellPriceLabel.visible = true;
      }
      
      internal function hideSellButton() : void
      {
         mSellButton.visible = false;
         mSellButton.enabled = false;
         mSellPriceLabel.visible = false;
         mEquipButton.root.x = mOriginalPosForEquipButton.x - 60;
         mEquipButton.root.y = mOriginalPosForEquipButton.y - 10;
      }
      
      internal function hideEquipButton() : void
      {
         mEquipButton.enabled = false;
         mEquipButton.visible = false;
      }
      
      internal function showEquipButton(labelKey:String, releaseCallback:Function) : void
      {
         mEquipButton.visible = true;
         mEquipButton.releaseCallback = releaseCallback;
         Locale.setText(mEquipButton.label,labelKey);
      }
      
      internal function greyOut(value:Boolean, typeNodes:Vector.<DisplayObject> = null) : void
      {
         setGreyscale(new <DisplayObject>[mRoot.bg,mRoot.icon_slot,mRoot.ribbon,mItemParent.root],value);
         if(typeNodes != null)
         {
            setGreyscale(typeNodes,value);
         }
         mItemParent.refreshGlow();
         mLabel.textColor = value ? 8947848 : mInfo.getTextColor();
      }
      
      internal function loadIcon() : void
      {
         var info:InventoryBaseInfo = mInfo;
         var load:uint = ++mIconLoad;
         while(mItemParent.root.numChildren > 0)
         {
            mItemParent.root.removeChildAt(0);
         }
         ItemInfo.loadItemIcon(info.uiSwfFilepath,info.iconName,mItemParent.root,mDBFacade,70,info.iconScale,mAssetLoadingComponent,function():void
         {
            var bgColoredExists:Boolean;
            var bgSwfPath:String;
            var bgIconName:String;
            var bgIconBorderName:String;
            if(load != mIconLoad)
            {
               mItemParent.root.removeChildAt(mItemParent.root.numChildren - 1);
               return;
            }
            bgColoredExists = info.hasColoredBackground;
            bgSwfPath = info.backgroundSwfPath;
            bgIconName = info.backgroundIconName;
            bgIconBorderName = info.backgroundIconBorderName;
            if(bgColoredExists)
            {
               mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath(bgSwfPath),function(param1:SwfAsset):void
               {
                  var _loc2_:MovieClip = null;
                  var _loc4_:MovieClip = null;
                  if(load != mIconLoad)
                  {
                     return;
                  }
                  var _loc5_:Class = param1.getClass(bgIconBorderName);
                  if(_loc5_)
                  {
                     _loc2_ = new _loc5_() as MovieClip;
                     mItemParent.root.addChildAt(_loc2_,0);
                  }
                  var _loc3_:Class = param1.getClass(bgIconName);
                  if(_loc3_)
                  {
                     _loc4_ = new _loc3_() as MovieClip;
                     mItemParent.root.addChildAt(_loc4_,1);
                  }
               });
            }
         });
      }
      
      public function loadEquipOnAvatarPopup(isConsumable:Boolean = false) : void
      {
         closeEquipCallback();
         var _loc4_:AvatarInfo = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(mHeroEquipPicker.currentlySelectedHero.Id);
         if(_loc4_ == null)
         {
            Logger.error("No avatar info found for currently selected hero type: " + mHeroEquipPicker.currentlySelectedHero.Id);
            return;
         }
         var _loc2_:ItemInfo = mInfo as ItemInfo;
         var _loc3_:StackableInfo = mInfo as StackableInfo;
         if(_loc2_ == null && _loc3_ == null)
         {
            Logger.error("Current info on ItemInfoCard is neither an ItemInfo nor a StackableInfo.  info databaseId: " + (mInfo ? mInfo.databaseId : "none"));
            return;
         }
         moveFocusOffInfoCardBeforeEquip();
         mEquipPopup = new EquipItemToSlotPopup(mDBFacade,_loc4_.id,closeEquipCallback,isConsumable ? _loc3_ : _loc2_,null,isConsumable);
         MemoryTracker.track(mEquipPopup,"EquipItemToSlotPopup - created in ItemInfoCard.loadEquipOnAvatarPopup()");
      }
      
      internal function moveFocusOffInfoCardBeforeEquip() : void
      {
         var _loc1_:UIObject = mEquipButton.rightNavigation;
         if(_loc1_ == null || !_loc1_.canBeFocused())
         {
            _loc1_ = mEquipButton.downNavigation;
         }
         if(_loc1_ != null && _loc1_.canBeFocused())
         {
            mDBFacade.menuNavigationController.setFocusedUiObject(_loc1_);
         }
      }
      
      private function closeEquipCallback() : void
      {
         if(mEquipPopup)
         {
            mEquipPopup.destroy();
            mEquipPopup = null;
         }
      }
      
      internal function setupMenuNavigation(returnObject:UIObject = null) : void
      {
         mSellButton.clearNavigationAndInteractions();
         mEquipButton.clearNavigationAndInteractions();
         mSellButton.isToTheLeftOf(mEquipButton);
         if(mActiveCard != null)
         {
            mActiveCard.setupMenuNavigation(returnObject);
         }
      }
      
      internal function get menuEntry() : UIObject
      {
         if(mEquipButton.canBeFocused())
         {
            return mEquipButton;
         }
         return mActiveCard != null ? mActiveCard.fallbackFocus : null;
      }
   }
}

