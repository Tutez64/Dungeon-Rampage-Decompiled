package UI.Inventory
{
   import Account.AvatarInfo;
   import Account.InventoryBaseInfo;
   import Account.ItemInfo;
   import Brain.AssetRepository.SwfAsset;
   import Brain.Logger.Logger;
   import Brain.UI.UIObject;
   import Brain.Utils.TextUtil;
   import Facade.DBFacade;
   import Facade.GameMasterLocale;
   import Facade.Locale;
   import GameMasterDictionary.GMModifier;
   import GameMasterDictionary.GMWeaponItem;
   import GameMasterDictionary.GMWeaponMastertype;
   import Input.MenuNavigationController;
   import UI.EquipPicker.HeroWithEquipPicker;
   import UI.Modifiers.UIModifier;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   
   internal class WeaponInfoCard extends TypedItemInfoCard
   {
      
      private static const ITEM_CARD_LEVEL_REQUIREMENT:String = "ITEM_CARD_LEVEL_REQUIREMENT";
      
      private static const VINTAGE_WEAPON_PREFIX:String = "HERO_LEGACY_";
      
      private var mHoldIcon:CardFocusIcon;
      
      private var mHoldTooltip:UITapHoldTooltip;
      
      private var mTapIcon:CardFocusIcon;
      
      private var mTapTooltip:UITapHoldTooltip;
      
      private var mPowerIcon:MovieClip;
      
      private var mPowerLabel:TextField;
      
      private var mLevelRequirement:TextField;
      
      private var mLevelRequirementNotMet:TextField;
      
      private var mWeaponTypeLabel:TextField;
      
      private var mWeaponTypeUnequippableLabel:TextField;
      
      private var mModifierTitle:TextField;
      
      private var mModifiersList:Vector.<UIModifier>;
      
      private var mModifierSlots:Vector.<ModifierSlotFocus>;
      
      private var mGreyNodes:Vector.<DisplayObject>;
      
      private var mWeaponDescTooltip:UIWeaponDescTooltip;
      
      private var mShownItem:ItemInfo;
      
      private var mAttackIconLoad:uint;
      
      public function WeaponInfoCard(card:ItemInfoCard, dbFacade:DBFacade, chargeTooltipClass:Class)
      {
         var root:MovieClip;
         var slot:int;
         mModifiersList = new Vector.<UIModifier>();
         mModifierSlots = new Vector.<ModifierSlotFocus>();
         super(card,dbFacade);
         root = card.root;
         Locale.setText(root.ability.label_charge,"HOLD");
         mHoldIcon = new CardFocusIcon(mDBFacade,root.ability.icon);
         root.ability.mana_icon_hold.visible = false;
         root.ability.mana_icon_tap.visible = false;
         mHoldTooltip = new UITapHoldTooltip(mDBFacade,chargeTooltipClass);
         mHoldIcon.tooltip = mHoldTooltip;
         mHoldIcon.tooltipPos = new Point(0,mHoldIcon.root.height * 0.5);
         mHoldTooltip.visible = false;
         Locale.setText(root.ability.label_tap,"TAP");
         mTapIcon = new CardFocusIcon(mDBFacade,root.ability.tap_icon);
         mTapTooltip = new UITapHoldTooltip(mDBFacade,chargeTooltipClass);
         mTapIcon.tooltip = mTapTooltip;
         mTapIcon.tooltipPos = new Point(0,mTapIcon.root.height * 0.5);
         mTapTooltip.visible = false;
         mWeaponTypeLabel = root.weapon_type_label;
         mWeaponTypeUnequippableLabel = root.weapon_type_label_unequippable;
         mPowerIcon = root.power;
         mPowerLabel = root.power.label;
         Locale.setText(root.power.attack_label,"POWER");
         mLevelRequirement = root.level_requirement;
         mLevelRequirementNotMet = root.level_requirement_not_met;
         mModifierTitle = root.ability.label_modifier;
         mGreyNodes = new <DisplayObject>[mHoldIcon.root,mTapIcon.root,mPowerIcon,root.unequippable,root.ability.modifier_icon_1,root.ability.modifier_icon_2,root.ability.modifier_icon_3];
         slot = 1;
         while(slot <= 3)
         {
            mModifierSlots.push(new ModifierSlotFocus(mDBFacade,root.ability["modifier_icon_" + slot]));
            slot = slot + 1;
         }
         card.assetLoader.getSwfAsset(DBFacade.buildFullDownloadPath("Resources/Art2D/UI/db_UI_town.swf"),function(param1:SwfAsset):void
         {
            if(mCard == null)
            {
               return;
            }
            mWeaponDescTooltip = new UIWeaponDescTooltip(mDBFacade,param1.getClass("weapon_desc_tooltip"));
            mWeaponDescTooltip.place(0,70);
            mCard.itemIcon.tooltip = mWeaponDescTooltip;
            updateDescTooltip();
         });
      }
      
      private static function linkRow(row:Array, returnObject:UIObject) : void
      {
         var _loc3_:int = 0;
         _loc3_ = 1;
         while(_loc3_ < row.length)
         {
            UIObject(row[_loc3_ - 1]).isToTheLeftOf(UIObject(row[_loc3_]));
            _loc3_++;
         }
         if(row.length > 0 && returnObject != null)
         {
            UIObject(row[row.length - 1]).rightNavigation = returnObject;
         }
      }
      
      override public function destroy() : void
      {
         mTapTooltip.destroy();
         mTapIcon.destroy();
         mHoldTooltip.destroy();
         mHoldIcon.destroy();
         mTapTooltip = null;
         mTapIcon = null;
         mHoldTooltip = null;
         mHoldIcon = null;
         if(mWeaponDescTooltip != null)
         {
            mWeaponDescTooltip.destroy();
            mWeaponDescTooltip = null;
         }
         clearModifiers();
         mModifiersList = null;
         for each(var _loc1_:ModifierSlotFocus in mModifierSlots)
         {
            _loc1_.destroy();
         }
         mModifierSlots = null;
         mShownItem = null;
         super.destroy();
      }
      
      override public function show(info:InventoryBaseInfo) : void
      {
         var _loc3_:ItemInfo = info as ItemInfo;
         var _loc2_:GMWeaponItem = _loc3_.gmWeaponItem;
         mShownItem = _loc3_;
         mCard.hideEquipButton();
         setupEquipButton(_loc3_);
         if(_loc2_.Constant.indexOf("HERO_LEGACY_") == 0)
         {
            mCard.hideSellButton();
         }
         else
         {
            mCard.showSellPrice(_loc3_.sellCoins);
         }
         TextUtil.setText(mCard.title,GameMasterLocale.getGameMasterSubString("WEAPON_AESTHETIC_NAME",_loc3_.weaponAestheticConstant).toUpperCase());
         clearModifiers();
         mCard.loadIcon();
         mCard.root.ability.visible = true;
         mCard.description.visible = false;
         updateDescTooltip();
         showAttackIcons(_loc2_);
         loadItemType(_loc2_);
         mPowerIcon.visible = true;
         mPowerLabel.visible = true;
         TextUtil.setText(mPowerLabel,_loc3_.power.toString());
         TextUtil.setText(mLevelRequirement,Locale.getString("ITEM_CARD_LEVEL_REQUIREMENT") + _loc3_.requiredLevel);
         TextUtil.setText(mLevelRequirementNotMet,Locale.getString("ITEM_CARD_LEVEL_REQUIREMENT") + _loc3_.requiredLevel);
         showEquippability(_loc3_);
         showModifiersAndName(_loc3_);
      }
      
      override public function hide() : void
      {
         mShownItem = null;
         mAttackIconLoad = mAttackIconLoad + 1;
         mCard.root.ability.visible = false;
         mCard.root.unequippable.visible = false;
         mPowerIcon.visible = false;
         mPowerLabel.visible = false;
         mLevelRequirement.visible = false;
         mLevelRequirementNotMet.visible = false;
         mWeaponTypeLabel.visible = false;
         mWeaponTypeUnequippableLabel.visible = false;
         mModifierTitle.visible = false;
         clearModifiers();
         if(mWeaponDescTooltip != null)
         {
            mWeaponDescTooltip.visible = false;
         }
         ItemInfoCard.setGreyscale(mGreyNodes,false);
         var _loc3_:Array = iconFocusables();
         var _loc1_:MenuNavigationController = mDBFacade.menuNavigationController;
         if(_loc1_ != null && _loc3_.indexOf(_loc1_.focusedUiObject) != -1)
         {
            mCard.moveFocusOffInfoCardBeforeEquip();
         }
         mTapTooltip.visible = false;
         mHoldTooltip.visible = false;
         for each(var _loc2_:UIObject in _loc3_)
         {
            _loc2_.clearNavigationAndInteractions();
         }
      }
      
      override public function get fallbackFocus() : UIObject
      {
         return mShownItem != null ? mCard.itemIcon : null;
      }
      
      override public function setupMenuNavigation(returnObject:UIObject) : void
      {
         var focusable:UIObject;
         var gmWeaponItem:GMWeaponItem;
         var icons:Array;
         var modifiers:Array;
         var modifierSlot:ModifierSlotFocus;
         var buttons:Array;
         var focusableButtons:Array;
         var aboveButtons:Array;
         for each(focusable in iconFocusables())
         {
            focusable.clearNavigationAndInteractions();
         }
         if(mShownItem == null)
         {
            return;
         }
         gmWeaponItem = mShownItem.gmWeaponItem;
         icons = [mCard.itemIcon];
         if(gmWeaponItem.TapIcon)
         {
            icons.push(mTapIcon);
         }
         if(gmWeaponItem.HoldIcon)
         {
            icons.push(mHoldIcon);
         }
         modifiers = [];
         for each(modifierSlot in mModifierSlots)
         {
            if(modifierSlot.canBeFocused())
            {
               modifiers.push(modifierSlot);
            }
         }
         buttons = [mCard.mSellButton,mCard.mEquipButton];
         focusableButtons = buttons.filter(function(param1:UIObject, param2:int, param3:Array):Boolean
         {
            return param1.canBeFocused();
         });
         linkRow(icons,returnObject);
         linkRow(modifiers,returnObject);
         aboveButtons = modifiers.length > 0 ? modifiers : icons;
         if(modifiers.length > 0)
         {
            linkDown(icons,modifiers);
            linkUp(modifiers,icons);
         }
         linkDown(aboveButtons,focusableButtons);
         linkUp(buttons,aboveButtons);
      }
      
      private function iconFocusables() : Array
      {
         var _loc2_:Array = [mCard.itemIcon,mTapIcon,mHoldIcon];
         for each(var _loc1_:ModifierSlotFocus in mModifierSlots)
         {
            _loc2_.push(_loc1_);
         }
         return _loc2_;
      }
      
      private function linkDown(upper:Array, lower:Array) : void
      {
         var _loc4_:UIObject = null;
         for each(var _loc3_:UIObject in upper)
         {
            _loc4_ = nearestByX(_loc3_,lower);
            if(_loc4_ != null)
            {
               _loc3_.downNavigation = _loc4_;
            }
         }
      }
      
      private function linkUp(lower:Array, upper:Array) : void
      {
         var _loc4_:UIObject = null;
         for each(var _loc3_:UIObject in lower)
         {
            _loc4_ = nearestByX(_loc3_,upper);
            if(_loc4_ != null)
            {
               _loc3_.upNavigation = _loc4_;
            }
         }
      }
      
      private function nearestByX(from:UIObject, candidates:Array) : UIObject
      {
         var _loc7_:UIObject = null;
         var _loc4_:Number = NaN;
         var _loc6_:Number = 1.7976931348623157e+308;
         var _loc5_:Number = centerX(from);
         for each(var _loc3_:UIObject in candidates)
         {
            _loc4_ = Math.abs(centerX(_loc3_) - _loc5_);
            if(_loc4_ < _loc6_)
            {
               _loc7_ = _loc3_;
               _loc6_ = _loc4_;
            }
         }
         return _loc7_;
      }
      
      private function centerX(uiObject:UIObject) : Number
      {
         var _loc3_:DisplayObject = uiObject == mCard.itemIcon ? mCard.root.icon_slot : uiObject.root;
         var _loc2_:Rectangle = _loc3_.getBounds(mCard.root);
         return _loc2_.x + _loc2_.width * 0.5;
      }
      
      private function setupEquipButton(itemInfo:ItemInfo) : void
      {
         if(itemInfo.avatarId == 0)
         {
            mCard.showEquipButton("ITEM_CARD_EQUIP",function():void
            {
               mCard.loadEquipOnAvatarPopup();
            });
         }
         else if(mDBFacade.dbAccountInfo.inventoryInfo.isThereEmptySpaceInWeaponStorage())
         {
            mCard.mEquipButton.enabled = true;
            mCard.showEquipButton("ITEM_CARD_UNEQUIP",function():void
            {
               mCard.moveFocusOffInfoCardBeforeEquip();
               mDBFacade.dbAccountInfo.inventoryInfo.unequipItemOffAvatar(itemInfo,mCard.refreshInventoryCallback);
            });
         }
      }
      
      private function updateDescTooltip() : void
      {
         if(mWeaponDescTooltip == null)
         {
            return;
         }
         if(mShownItem == null)
         {
            mWeaponDescTooltip.visible = false;
         }
         else
         {
            mWeaponDescTooltip.setWeaponItem(mShownItem.gmWeaponItem,mShownItem.requiredLevel,mShownItem.legendaryModifier > 0);
            mWeaponDescTooltip.visible = true;
         }
         mCard.itemIcon.refreshGlow();
      }
      
      private function showAttackIcons(gmWeaponItem:GMWeaponItem) : void
      {
         var _loc2_:String = null;
         mAttackIconLoad = mAttackIconLoad + 1;
         mTapIcon.visible = false;
         mTapTooltip.visible = false;
         while(mTapIcon.root.numChildren > 1)
         {
            mTapIcon.root.removeChildAt(1);
         }
         if(gmWeaponItem.TapIcon && gmWeaponItem.TapIcon != "")
         {
            loadAttackIcon(mTapIcon,mTapTooltip,gmWeaponItem.TapIcon,GameMasterLocale.getGameMasterSubString("WEAPON_ITEM_TAP_TITLE",gmWeaponItem.Constant),GameMasterLocale.getGameMasterSubString("WEAPON_ITEM_TAP_DESCRIPTION",gmWeaponItem.Constant));
         }
         while(mHoldIcon.root.numChildren > 1)
         {
            mHoldIcon.root.removeChildAt(1);
            mHoldTooltip.visible = false;
         }
         if(gmWeaponItem.HoldIcon && gmWeaponItem.HoldIcon != "")
         {
            _loc2_ = gmWeaponItem.WeaponController != null ? GameMasterLocale.getGameMasterSubString("WEAPON_ITEM_CONTROLLER",gmWeaponItem.WeaponController) : gmWeaponItem.HoldTitle;
            loadAttackIcon(mHoldIcon,mHoldTooltip,gmWeaponItem.HoldIcon,_loc2_,GameMasterLocale.getGameMasterSubString("WEAPON_ITEM_HOLD_DESCRIPTION",gmWeaponItem.Constant));
         }
      }
      
      private function loadAttackIcon(slot:CardFocusIcon, tooltip:UITapHoldTooltip, iconName:String, title:String, description:String) : void
      {
         var load:uint;
         slot.visible = true;
         load = mAttackIconLoad;
         mCard.assetLoader.getSwfAsset(DBFacade.buildFullDownloadPath("Resources/Art2D/Icons/weapon_ability/db_icons_weapon_ability.swf"),function(param1:SwfAsset):void
         {
            if(mCard == null || load != mAttackIconLoad)
            {
               return;
            }
            var _loc3_:Class = param1.getClass(iconName);
            if(_loc3_ == null)
            {
               return;
            }
            var _loc2_:MovieClip = new _loc3_();
            _loc2_.scaleX = _loc2_.scaleY = 0.5;
            slot.root.addChild(_loc2_);
            tooltip.setValues(title,description);
            tooltip.visible = true;
            slot.tooltipPos = new Point(0,slot.root.height * 0.5);
            slot.refreshGlow();
         });
      }
      
      private function loadItemType(gmWeaponItem:GMWeaponItem) : void
      {
         var _loc4_:String = null;
         var _loc3_:String = gmWeaponItem.MasterType;
         var _loc2_:GMWeaponMastertype = mDBFacade.gameMaster.weaponSubtypeByConstant.itemFor(_loc3_);
         if(_loc2_ != null)
         {
            mWeaponTypeLabel.visible = true;
            mWeaponTypeUnequippableLabel.visible = true;
            _loc4_ = GameMasterLocale.getGameMasterSubString("WEAPON_ITEM_NAME",gmWeaponItem.Constant).toUpperCase();
            TextUtil.setText(mWeaponTypeLabel,_loc4_);
            TextUtil.setText(mWeaponTypeUnequippableLabel,_loc4_);
         }
         else
         {
            mWeaponTypeLabel.visible = false;
            mWeaponTypeUnequippableLabel.visible = false;
            Logger.error("Weapon master type not found: " + _loc3_);
         }
      }
      
      private function showEquippability(itemInfo:ItemInfo) : void
      {
         var _loc4_:AvatarInfo = null;
         var _loc3_:HeroWithEquipPicker = mCard.heroEquipPicker;
         if(!_loc3_ || !_loc3_.currentlySelectedHero)
         {
            _loc4_ = mDBFacade.dbAccountInfo.activeAvatarInfo;
         }
         else
         {
            _loc4_ = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(_loc3_.currentlySelectedHero.Id);
         }
         var _loc2_:uint = 1;
         if(_loc4_ && _loc4_.levelForWeaponComparison >= itemInfo.requiredLevel)
         {
            mLevelRequirement.visible = true;
            mLevelRequirementNotMet.visible = false;
         }
         else
         {
            mLevelRequirement.visible = false;
            mLevelRequirementNotMet.visible = true;
            _loc2_ = 2;
         }
         if(_loc4_ && mDBFacade.dbAccountInfo.inventoryInfo.canAvatarEquipThisMasterType(_loc4_,itemInfo.gmWeaponItem.MasterType))
         {
            mWeaponTypeUnequippableLabel.visible = false;
            mWeaponTypeLabel.visible = true;
         }
         else
         {
            mWeaponTypeUnequippableLabel.visible = true;
            mWeaponTypeLabel.visible = false;
            _loc2_ = 3;
         }
         mCard.mEquipButton.enabled = itemInfo.avatarId != 0 || _loc2_ == 1;
         switch(int(_loc2_) - 1)
         {
            case 0:
               mCard.root.unequippable.visible = false;
               TextUtil.setText(mCard.description,itemInfo.Description);
               mCard.greyOut(false,mGreyNodes);
               break;
            case 1:
               mCard.root.unequippable.visible = true;
               Locale.setText(mCard.description,"ITEM_CARD_UNUSABLE_LEVEL");
               mCard.greyOut(true,mGreyNodes);
               break;
            case 2:
               mCard.root.unequippable.visible = true;
               Locale.setText(mCard.description,"ITEM_CARD_UNUSABLE_MASTERCLASS");
               mCard.greyOut(true,mGreyNodes);
         }
         mTapIcon.refreshGlow();
         mHoldIcon.refreshGlow();
      }
      
      private function showModifiersAndName(itemInfo:ItemInfo) : void
      {
         var _loc3_:UIModifier = null;
         var _loc4_:int = 0;
         var _loc5_:MovieClip = mCard.root.ability;
         mModifierTitle.visible = true;
         Locale.setText(mModifierTitle,"MODIFIERS");
         var _loc2_:String = "";
         var _loc8_:Vector.<GMModifier> = itemInfo.modifiers;
         _loc4_ = 0;
         while(_loc4_ < _loc8_.length)
         {
            _loc3_ = new UIModifier(mDBFacade,_loc5_.getChildByName("modifier_icon_" + (_loc4_ + 1).toString()) as MovieClip,_loc8_[_loc4_].Constant);
            mModifiersList.push(_loc3_);
            mModifierSlots[_loc4_].modifier = _loc3_;
            _loc2_ += GameMasterLocale.getGameMasterSubString("MODIFIER_NAME",_loc8_[_loc4_].Constant).toUpperCase() + " ";
            _loc4_++;
         }
         var _loc6_:String = _loc2_ + mCard.title.text;
         if(itemInfo.legendaryModifier > 0)
         {
            _loc3_ = new UIModifier(mDBFacade,_loc5_.getChildByName("modifier_icon_3") as MovieClip,"",0,true,itemInfo.legendaryModifier);
            mModifiersList.push(_loc3_);
            mModifierSlots[2].modifier = _loc3_;
            _loc6_ = GameMasterLocale.getGameMasterSubString("WEAPON_AESTHETIC_NAME",itemInfo.gmWeaponItem.getWeaponAesthetic(0,true).Constant);
         }
         var _loc7_:TextField = mCard.title;
         TextUtil.setText(_loc7_,_loc6_.toUpperCase());
         _loc7_.y = _loc7_.numLines == 1 ? mCard.titleY + _loc7_.height * 0.2 : mCard.titleY;
      }
      
      private function clearModifiers() : void
      {
         for each(var _loc2_:ModifierSlotFocus in mModifierSlots)
         {
            _loc2_.modifier = null;
         }
         for each(var _loc1_:UIModifier in mModifiersList)
         {
            _loc1_.destroy();
         }
         mModifiersList.length = 0;
      }
   }
}

