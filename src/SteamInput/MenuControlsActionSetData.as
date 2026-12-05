package SteamInput
{
   public class MenuControlsActionSetData
   {
      
      public static const actionSetName:String = "MenuControls";
      
      public static const movementActionName:String = "menu_movement";
      
      public static const upActionName:String = "menu_up";
      
      public static const downUpActionName:String = "menu_down";
      
      public static const leftUpActionName:String = "menu_left";
      
      public static const rightUpActionName:String = "menu_right";
      
      public static const selectActionName:String = "menu_select";
      
      public static const cancelActionName:String = "menu_cancel";
      
      public static const returnActionName:String = "menu_return";
      
      public static const previousCategoryActionName:String = "menu_previous_category";
      
      public static const nextCategoryActionName:String = "menu_next_category";
      
      public static const optionsMenuActionName:String = "menu_options";
      
      public static const chatScrollUpActionName:String = "menu_chat_scroll_up";
      
      public static const chatScrollDownActionName:String = "menu_chat_scroll_down";
      
      public function MenuControlsActionSetData()
      {
         super();
      }
      
      public static function gatherAnalogActionNames() : Vector.<String>
      {
         var _loc1_:Vector.<String> = new Vector.<String>();
         _loc1_.push("menu_movement");
         return _loc1_;
      }
      
      public static function gatherDigitalActionNames() : Vector.<String>
      {
         var _loc1_:Vector.<String> = new Vector.<String>();
         _loc1_.push("menu_up");
         _loc1_.push("menu_down");
         _loc1_.push("menu_left");
         _loc1_.push("menu_right");
         _loc1_.push("menu_select");
         _loc1_.push("menu_cancel");
         _loc1_.push("menu_return");
         _loc1_.push("menu_previous_category");
         _loc1_.push("menu_next_category");
         _loc1_.push("menu_options");
         return _loc1_;
      }
      
      public static function gatherOptionalDigitalActionNames() : Vector.<String>
      {
         var _loc1_:Vector.<String> = new Vector.<String>();
         _loc1_.push("menu_chat_scroll_up");
         _loc1_.push("menu_chat_scroll_down");
         return _loc1_;
      }
   }
}

