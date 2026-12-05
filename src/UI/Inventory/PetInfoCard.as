package UI.Inventory
{
   import Account.InventoryBaseInfo;
   import Account.PetInfo;
   import Brain.Utils.TextUtil;
   import Facade.DBFacade;
   import Facade.GameMasterLocale;
   import Facade.Locale;
   import UI.EquipPicker.PetsWithEquipPicker;
   import flash.display.MovieClip;
   
   internal class PetInfoCard extends TypedItemInfoCard
   {
      
      private static const MAX_STARS:uint = 5;
      
      private var mPetEquipPicker:PetsWithEquipPicker;
      
      public function PetInfoCard(card:ItemInfoCard, dbFacade:DBFacade, petEquipPicker:PetsWithEquipPicker)
      {
         super(card,dbFacade);
         mPetEquipPicker = petEquipPicker;
      }
      
      private static function showStars(statClip:MovieClip, rating:uint) : void
      {
         var _loc3_:uint = 0;
         _loc3_ = 1;
         while(_loc3_ <= 5)
         {
            statClip["star" + _loc3_].visible = rating >= _loc3_;
            _loc3_++;
         }
      }
      
      override public function destroy() : void
      {
         mPetEquipPicker = null;
         super.destroy();
      }
      
      override public function show(info:InventoryBaseInfo) : void
      {
         var sellBackPrice:uint;
         var petInfo:PetInfo = info as PetInfo;
         var petStats:MovieClip = mCard.root.pet_stats;
         Locale.setText(petStats.pet_stats_power.label,"TAVERN_ATTACK_LABEL");
         Locale.setText(petStats.pet_stats_speed.label,"TAVERN_SPEED_LABEL");
         Locale.setText(petStats.pet_stats_defense.label,"TAVERN_DEFENSE_LABEL");
         petStats.petname_label.visible = false;
         petStats.visible = true;
         showStars(petStats.pet_stats_power,petInfo.attackRating);
         showStars(petStats.pet_stats_defense,petInfo.defenseRating);
         showStars(petStats.pet_stats_speed,petInfo.speedRating);
         sellBackPrice = uint(petInfo.gmNpc.SellCoins);
         mCard.showSellPrice(sellBackPrice);
         TextUtil.setText(mCard.title,GameMasterLocale.getGameMasterSubString("PET_NAME",petInfo.gmNpc.Constant).toUpperCase());
         TextUtil.setText(mCard.description,GameMasterLocale.getGameMasterSubString("PET_DESCRIPTION",petInfo.gmNpc.Constant));
         mCard.loadIcon();
         mCard.mEquipButton.enabled = true;
         if(petInfo.EquippedHero == 0)
         {
            mCard.showEquipButton("ITEM_CARD_EQUIP",function():void
            {
               mCard.moveFocusOffInfoCardBeforeEquip();
               mPetEquipPicker.handleItemDrop(null,petInfo,1);
            });
         }
         else
         {
            mCard.showEquipButton("ITEM_CARD_UNEQUIP",function():void
            {
               mCard.moveFocusOffInfoCardBeforeEquip();
               mPetEquipPicker.unequipPet(petInfo);
            });
         }
         mCard.greyOut(false);
         if(sellBackPrice == 0)
         {
            mCard.hideSellButton();
         }
      }
      
      override public function hide() : void
      {
         mCard.root.pet_stats.visible = false;
      }
   }
}

