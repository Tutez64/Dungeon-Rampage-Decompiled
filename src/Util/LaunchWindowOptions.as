package Util
{
   import Brain.Logger.Logger;
   import Brain.Utils.FeatureFlags;
   import flash.display.NativeWindow;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   
   public class LaunchWindowOptions
   {
      
      public function LaunchWindowOptions()
      {
         super();
      }
      
      public static function showWhenReady(stage:Stage, flags:FeatureFlags, ready:Function) : void
      {
         var state:String;
         var window:NativeWindow = stage.nativeWindow;
         var timer:Timer = new Timer(25);
         var stable:int = 0;
         var width:int = -1;
         var height:int = -1;
         var reset:Function = function(param1:Event):void
         {
            stable = 0;
         };
         var cancel:Function = function(param1:Event = null):void
         {
            timer.stop();
            timer.removeEventListener("timer",poll);
            stage.removeEventListener("resize",reset);
            stage.removeEventListener("fullScreen",reset);
            window.removeEventListener("close",cancel);
         };
         var poll:Function = function(param1:TimerEvent):void
         {
            if(width != stage.stageWidth || height != stage.stageHeight || state != stage.displayState)
            {
               width = stage.stageWidth;
               height = stage.stageHeight;
               state = stage.displayState;
               stable = 0;
            }
            if(width > 0 && height > 0 && ++stable >= 2)
            {
               cancel();
               ready();
            }
         };
         stage.addEventListener("resize",reset);
         stage.addEventListener("fullScreen",reset);
         window.addEventListener("close",cancel);
         timer.addEventListener("timer",poll);
         try
         {
            stage.displayState = flags.getFlagValue("start-windowed") ? "normal" : "fullScreenInteractive";
         }
         catch(error:Error)
         {
            Logger.warn("Could not apply startup display mode: " + error.message);
         }
         window.activate();
         timer.start();
      }
      
      public static function apply(stage:Stage, flags:FeatureFlags, arguments:Array) : void
      {
         var _loc5_:Array = null;
         var _loc6_:NativeWindow = null;
         for each(var _loc4_:String in arguments)
         {
            if(!(_loc4_ != "--windowed" && _loc4_.indexOf("--windowed=") != 0))
            {
               _loc5_ = _loc4_ == "--windowed" ? null : /^(\d{1,4})x(\d{1,4})$/i.exec(_loc4_.substr(11));
               if(_loc4_ != "--windowed" && (!_loc5_ || int(_loc5_[1]) < 1 || int(_loc5_[2]) < 1 || int(_loc5_[1]) > 8192 || int(_loc5_[2]) > 8192))
               {
                  Logger.warn("Expected --windowed or --windowed=WIDTHxHEIGHT (each dimension 1..8192)");
                  return;
               }
               flags.setFlagCliValue("start-windowed",true);
               stage.displayState = "normal";
               _loc6_ = stage.nativeWindow;
               _loc6_.restore();
               if(!_loc5_)
               {
                  return;
               }
               _loc6_.width += int(_loc5_[1]) - stage.stageWidth;
               _loc6_.height += int(_loc5_[2]) - stage.stageHeight;
               Logger.info("Windowed game size requested: " + _loc5_[1] + "x" + _loc5_[2]);
               return;
            }
         }
      }
   }
}

