package GameMasterDictionary
{
   import flash.Boot;
   
   public class GMSkin extends GMItem
   {
      
      public var specialFXName_Front:String;
      
      public var specialFXName_Back:String;
      
      public var specialFXAtlasPath_Front:String;
      
      public var specialFXAtlasPath_Back:String;
      
      public var mVisualOverrides:GMMap;
      
      public var UISwfFilepath:String;
      
      public var StoreDescription:String;
      
      public var SpriteWidth:uint;
      
      public var SpriteHeight:uint;
      
      public var Scale:Number;
      
      public var Saturation:Number;
      
      public var ProjEmitOffset:Number;
      
      public var PortraitName:String;
      
      public var PortraitClassName:String;
      
      public var NametagY:Number;
      
      public var IconSwfFilepath:String;
      
      public var IconName:String;
      
      public var Hue:Number;
      
      public var HitVol:Number;
      
      public var HitSound:String;
      
      public var HealthbarScale:Number;
      
      public var ForHero:String;
      
      public var Description:String;
      
      public var DeathVol:Number;
      
      public var DeathSound:String;
      
      public var CharUnlockLocation:String;
      
      public var CharNickname:String;
      
      public var CharLikes:String;
      
      public var CharDislikes:String;
      
      public var Brightness:Number;
      
      public var BackgroundClassName:String;
      
      public var AtlasPath:String;
      
      public var AssetType:String;
      
      public var AssetClassName:String;
      
      public function GMSkin(jsonAsset:Object = undefined)
      {
         if(!Boot.skip_constructor)
         {
            mVisualOverrides = new GMMap();
            super(jsonAsset);
            ForHero = jsonAsset.ForHero;
            AssetType = jsonAsset.AssetType;
            SpriteWidth = uint(jsonAsset.SpriteWidth);
            SpriteHeight = uint(jsonAsset.SpriteHeight);
            AssetClassName = jsonAsset.AssetClassName;
            PortraitName = jsonAsset.PortraitName;
            IconSwfFilepath = jsonAsset.IconSwfFilepath;
            IconName = jsonAsset.IconName;
            BackgroundClassName = jsonAsset.BackgroundClassName;
            PortraitClassName = jsonAsset.PortraitClassName;
            AtlasPath = jsonAsset.AtlasPath;
            UISwfFilepath = jsonAsset.UISwfFilepath;
            Scale = Number(jsonAsset.Scale);
            NametagY = Number(jsonAsset.NametagY);
            HealthbarScale = Number(jsonAsset.HealthbarScale);
            ProjEmitOffset = Number(jsonAsset.ProjEmitOffset);
            Hue = Number(jsonAsset.Hue);
            var _loc2_:Number = Number(jsonAsset.Saturation);
            Saturation = _loc2_ != 0 && _loc2_ == _loc2_ ? (100 + _loc2_) / 100 * 2 : 0;
            Brightness = Number(jsonAsset.Brightness);
            HitVol = Number(jsonAsset.HitVol);
            HitSound = jsonAsset.HitSound;
            DeathVol = Number(jsonAsset.DeathVol);
            DeathSound = jsonAsset.DeathSound;
            CharNickname = jsonAsset.CharNickname;
            CharLikes = jsonAsset.CharLikes;
            CharDislikes = jsonAsset.CharDislikes;
            CharUnlockLocation = jsonAsset.CharUnlockLocation;
            Description = jsonAsset.Description;
            StoreDescription = jsonAsset.StoreDescription;
            specialFXAtlasPath_Back = jsonAsset.SpecialFXAtlasPath_Back;
            specialFXName_Back = jsonAsset.SpecialFXName_Back;
            specialFXAtlasPath_Front = jsonAsset.SpecialFXAtlasPath_Front;
            specialFXName_Front = jsonAsset.SpecialFXName_Front;
         }
      }
      
      public function visualOverride(channel:String, name:String) : GMSkinVisualOverride
      {
         if(name == null)
         {
            return null;
         }
         var _loc3_:GMMap = mVisualOverrides.itemFor(channel);
         if(_loc3_ == null)
         {
            return null;
         }
         return _loc3_.itemFor(name);
      }
      
      public function doesSpecialFXFrontExist() : Boolean
      {
         if(specialFXAtlasPath_Front == null || specialFXAtlasPath_Front == "")
         {
            return false;
         }
         if(specialFXName_Front == null || specialFXName_Front == "")
         {
            return false;
         }
         return true;
      }
      
      public function doesSpecialFXBackExist() : Boolean
      {
         if(specialFXAtlasPath_Back == null || specialFXAtlasPath_Back == "")
         {
            return false;
         }
         if(specialFXName_Back == null || specialFXName_Back == "")
         {
            return false;
         }
         return true;
      }
      
      public function addVisualOverride(visualOverride:GMSkinVisualOverride) : Boolean
      {
         var _loc2_:GMMap = mVisualOverrides.itemFor(visualOverride.Channel);
         if(_loc2_ == null)
         {
            _loc2_ = new GMMap();
            mVisualOverrides.add(visualOverride.Channel,_loc2_);
         }
         return _loc2_.add(visualOverride.From,visualOverride);
      }
   }
}

