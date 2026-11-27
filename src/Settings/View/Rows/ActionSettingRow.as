package Settings.View.Rows
{
   import Brain.AssetRepository.SwfAsset;
   import Brain.UI.UIButton;
   import Facade.DBFacade;
   import Facade.Locale;
   import Settings.Model.SettingDefinition;
   import Settings.Model.SettingsModel;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class ActionSettingRow extends SettingRow
   {
      
      public static const LINKAGE_NAME:String = "boolean_option";
      
      private static const BUTTON_INSTANCE_NAME:String = "boolean_button";
      
      private static const BUTTON_WIDTH_MULTIPLIER:Number = 1.2;
      
      private static const BUTTON_HEIGHT_MULTIPLIER:Number = 1.7;
      
      private static const BUTTON_FONT_SIZE:int = 30;
      
      private var mStateButton:UIButton;
      
      private var mSwfAsset:SwfAsset;
      
      private var mButtonClip:MovieClip;
      
      public function ActionSettingRow(dbFacade:DBFacade, swfAsset:SwfAsset, definition:SettingDefinition, model:SettingsModel, rowIndex:int)
      {
         super(dbFacade,swfAsset,"boolean_option",definition,model,rowIndex);
         mSwfAsset = swfAsset;
      }
      
      private static function swallowButtonClick(event:MouseEvent) : void
      {
         event.stopPropagation();
      }
      
      override protected function bindControls() : void
      {
         var _loc14_:MovieClip = null;
         var _loc2_:TextFormat = null;
         mButtonClip = clipNamed("boolean_button");
         if(mButtonClip == null)
         {
            return;
         }
         var _loc10_:Rectangle = mButtonClip.getBounds(mRoot);
         var _loc3_:MovieClip = mButtonClip.getChildByName("up") as MovieClip;
         var _loc8_:Rectangle = _loc3_ != null ? _loc3_.getBounds(mRoot) : _loc10_;
         var _loc12_:Rectangle = mRoot.getBounds(mRoot);
         mButtonClip.visible = false;
         var _loc7_:Class = mSwfAsset.getClass("multiple_input_option");
         if(_loc7_ == null)
         {
            return;
         }
         var _loc4_:MovieClip = new _loc7_() as MovieClip;
         _loc4_.stop();
         mButtonClip = _loc4_.getChildByName("primary_button") as MovieClip;
         if(mButtonClip == null)
         {
            return;
         }
         _loc4_.removeChild(mButtonClip);
         mRoot.addChild(mButtonClip);
         mButtonClip.scaleX = mButtonClip.scaleY = 1;
         var _loc1_:Rectangle = mButtonClip.getBounds(mButtonClip);
         var _loc13_:Number = _loc1_.x + _loc1_.width / 2;
         var _loc11_:Number = _loc1_.y + _loc1_.height / 2;
         var _loc15_:Number = _loc10_.width * 1.2;
         var _loc6_:Number = _loc15_ / _loc1_.width;
         for each(var _loc9_:String in ["up","over","down","disabled","selected","hit"])
         {
            _loc14_ = mButtonClip.getChildByName(_loc9_) as MovieClip;
            if(_loc14_ != null)
            {
               _loc14_.x = _loc13_ + (_loc14_.x - _loc13_) * _loc6_;
               _loc14_.y = _loc11_ + (_loc14_.y - _loc11_) * 1.7;
               _loc14_.scaleX *= _loc6_;
               _loc14_.scaleY *= 1.7;
            }
         }
         var _loc5_:TextField = mButtonClip.getChildByName("label") as TextField;
         if(_loc5_ != null)
         {
            _loc5_.width = Math.max(1,_loc15_ - 8);
            _loc5_.x = _loc13_ - _loc5_.width / 2;
            _loc2_ = _loc5_.defaultTextFormat;
            _loc2_.align = "center";
            _loc2_.size = 30;
            _loc5_.defaultTextFormat = _loc2_;
            _loc5_.text = Locale.getString("SETTINGS_ACTION_OPEN");
            _loc5_.setTextFormat(_loc2_);
            _loc5_.height = _loc5_.textHeight + 8;
            _loc5_.y = _loc11_ - _loc5_.height / 2;
         }
         mButtonClip.x = _loc8_.x + _loc8_.width / 2 - _loc13_;
         mButtonClip.y = _loc12_.y + _loc12_.height / 2 - _loc11_;
         mStateButton = new UIButton(mDBFacade,mButtonClip);
         mStateButton.releaseCallback = toggle;
         mButtonClip.addEventListener("click",swallowButtonClick);
      }
      
      override public function refreshFromModel() : void
      {
         super.refreshFromModel();
         if(mValueLabel != null)
         {
            mValueLabel.text = stateWord();
         }
         if(mStateButton != null)
         {
            mStateButton.selected = false;
            if(mStateButton.label != null)
            {
               mStateButton.label.text = Locale.getString("SETTINGS_ACTION_OPEN");
            }
         }
      }
      
      override protected function get isActivatable() : Boolean
      {
         return true;
      }
      
      override protected function onRowActivated() : void
      {
         toggle();
      }
      
      override public function nudgeDown() : void
      {
      }
      
      override public function nudgeUp() : void
      {
      }
      
      override public function destroy() : void
      {
         if(mButtonClip)
         {
            mButtonClip.removeEventListener("click",swallowButtonClick);
            mButtonClip = null;
         }
         if(mStateButton)
         {
            mStateButton.destroy();
            mStateButton = null;
         }
         mSwfAsset = null;
         super.destroy();
      }
      
      private function toggle() : void
      {
         if(mDefinition.action != null)
         {
            mDefinition.action();
         }
      }
      
      private function stateWord() : String
      {
         return Locale.getString("SETTINGS_ACTION_OPEN");
      }
   }
}

