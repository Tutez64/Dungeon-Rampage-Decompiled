package GameMasterDictionary
{
   import flash.Boot;
   
   public class GMSkinVisualOverride
   {
      
      public static var CHANNEL_EFFECT:String = "EFFECT";
      
      public static var CHANNEL_BUFF_VFX:String = "BUFF_VFX";
      
      public static var CHANNEL_PROJECTILE:String = "PROJECTILE";
      
      public var ToAtlasPath:String;
      
      public var To:String;
      
      public var Skin:String;
      
      public var Id:uint;
      
      public var From:String;
      
      public var Channel:String;
      
      public function GMSkinVisualOverride(jsonAsset:Object = undefined)
      {
         if(Boot.skip_constructor)
         {
            return;
         }
         Id = uint(jsonAsset.Id);
         Skin = jsonAsset.Skin;
         Channel = jsonAsset.Channel;
         From = jsonAsset.From;
         To = jsonAsset.To;
         ToAtlasPath = jsonAsset.ToAtlasPath;
      }
      
      public static function isChannel(channel:String) : Boolean
      {
         if(!(channel == GMSkinVisualOverride.CHANNEL_EFFECT || channel == GMSkinVisualOverride.CHANNEL_BUFF_VFX))
         {
            return channel == GMSkinVisualOverride.CHANNEL_PROJECTILE;
         }
         return true;
      }
      
      public function hasAtlasPath() : Boolean
      {
         if(ToAtlasPath != null)
         {
            return ToAtlasPath != "";
         }
         return false;
      }
   }
}

