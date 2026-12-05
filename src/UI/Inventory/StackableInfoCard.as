package UI.Inventory
{
   import Account.AvatarInfo;
   import Account.InventoryBaseInfo;
   import Account.StackableInfo;
   import Account.StoreServicesController;
   import Brain.Logger.Logger;
   import Brain.Utils.TextUtil;
   import DBGlobals.DBGlobal;
   import Facade.DBFacade;
   import Facade.GameMasterLocale;
   import Facade.Locale;
   import flash.text.TextField;
   
   internal class StackableInfoCard extends TypedItemInfoCard
   {
      
      private static const ICON_OFFSET_X:Number = 55;
      
      private var mEquipLimitTF:TextField;
      
      public function StackableInfoCard(card:ItemInfoCard, dbFacade:DBFacade)
      {
         super(card,dbFacade);
         mEquipLimitTF = card.root.equipLimit;
      }
      
      override public function show(info:InventoryBaseInfo) : void
      {
         var _loc2_:StackableInfo = info as StackableInfo;
         mCard.hideEquipButton();
         setupEquipButton(_loc2_);
         TextUtil.setText(mCard.title,GameMasterLocale.getGameMasterSubString("STACKABLE_NAME",_loc2_.gmInventoryBase.Constant).toUpperCase());
         TextUtil.setText(mCard.description,GameMasterLocale.getGameMasterSubString("STACKABLE_DESCRIPTION",_loc2_.gmInventoryBase.Constant));
         mCard.loadIcon();
         mCard.setIconOffset(55);
         mCard.hideSellButton();
         mCard.mEquipButton.enabled = true;
         if(mCard.mEquipButton.visible)
         {
            mEquipLimitTF.visible = true;
            mEquipLimitTF.y = 115;
            TextUtil.setText(mEquipLimitTF,Locale.getString("EQUIP_LIMIT") + _loc2_.gmStackable.EquipLimit.toString());
         }
         else
         {
            mEquipLimitTF.visible = false;
         }
         mCard.greyOut(false);
      }
      
      override public function hide() : void
      {
         mEquipLimitTF.visible = false;
      }
      
      override public function destroy() : void
      {
         mEquipLimitTF = null;
         super.destroy();
      }
      
      private function setupEquipButton(stackableInfo:StackableInfo) : void
      {
         if(stackableInfo.gmId == DBGlobal.RESSURECTION_POTION_STACK_ID || stackableInfo.gmId == DBGlobal.PARTYBOMB_POTION_STACK_ID)
         {
            return;
         }
         if(stackableInfo.gmStackable.AccountBooster)
         {
            mCard.showEquipButton("ITEM_CARD_USE",function():void
            {
               StoreServicesController.useAccountBooster(mDBFacade,stackableInfo);
            });
         }
         else if(!stackableInfo.isEquipped)
         {
            mCard.showEquipButton("ITEM_CARD_EQUIP",function():void
            {
               mCard.loadEquipOnAvatarPopup(true);
            });
         }
         else
         {
            mCard.mEquipButton.enabled = true;
            mCard.showEquipButton("ITEM_CARD_UNEQUIP",function():void
            {
               mCard.moveFocusOffInfoCardBeforeEquip();
               unEquipConsumable(stackableInfo,mCard.refreshInventoryCallback);
            });
         }
      }
      
      private function unEquipConsumable(stackableInfo:StackableInfo, successCallback:Function) : void
      {
         var _loc3_:AvatarInfo = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(mCard.heroEquipPicker.currentlySelectedHero.Id);
         if(_loc3_ == null)
         {
            Logger.error("No avatar info found for currently selected hero type: " + mCard.heroEquipPicker.currentlySelectedHero.Id);
            return;
         }
         mDBFacade.dbAccountInfo.inventoryInfo.unequipConsumableOffAvatar(_loc3_.id,stackableInfo.gmStackable.Id,stackableInfo.equipSlot,successCallback);
      }
   }
}

