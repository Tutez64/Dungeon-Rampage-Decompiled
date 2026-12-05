package Settings.Model
{
   public class DamageNumbers
   {
      
      public static const NONE:String = "none";
      
      public static const MINE:String = "mine";
      
      public static const ALL:String = "all";
      
      public static const DEFAULT:String = "all";
      
      public function DamageNumbers()
      {
         super();
      }
      
      public static function coerce(raw:*) : String
      {
         var _loc2_:String = String(raw);
         if(_loc2_ == "none" || _loc2_ == "mine" || _loc2_ == "all")
         {
            return _loc2_;
         }
         return _loc2_ == "false" ? "none" : "all";
      }
   }
}

