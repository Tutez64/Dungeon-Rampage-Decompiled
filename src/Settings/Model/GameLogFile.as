package Settings.Model
{
   import Brain.Logger.Logger;
   import flash.filesystem.File;
   import flash.filesystem.FileStream;
   
   public class GameLogFile
   {
      
      private static var stream:FileStream;
      
      private static var started:Boolean = false;
      
      public static var failureCallback:Function;
      
      public function GameLogFile()
      {
         super();
      }
      
      public static function get enabled() : Boolean
      {
         return stream != null;
      }
      
      private static function get folder() : File
      {
         return File.applicationStorageDirectory.resolvePath("logs");
      }
      
      public static function set enabled(value:Boolean) : void
      {
         var _loc3_:File = null;
         if(value == enabled)
         {
            return;
         }
         if(!value)
         {
            close();
            return;
         }
         var _loc2_:FileStream = new FileStream();
         try
         {
            folder.createDirectory();
            _loc3_ = folder.resolvePath("game.log");
            if(!started && Boolean(_loc3_.exists))
            {
               _loc3_.moveTo(folder.resolvePath("game.previous.log"),true);
            }
            _loc2_.open(_loc3_,started ? "append" : "write");
            stream = _loc2_;
            started = true;
            Logger.outputCallback = append;
         }
         catch(error:Error)
         {
            try
            {
               _loc2_.close();
            }
            catch(ignored:Error)
            {
            }
            if(failureCallback != null)
            {
               failureCallback();
            }
            Logger.warn("Could not save game logs: " + error.message);
         }
      }
      
      private static function append(message:String) : void
      {
         try
         {
            stream.writeUTFBytes(message + "\n");
         }
         catch(error:Error)
         {
            close();
            if(failureCallback != null)
            {
               failureCallback();
            }
         }
      }
      
      private static function close() : void
      {
         Logger.outputCallback = null;
         var _loc1_:FileStream = stream;
         stream = null;
         if(_loc1_ != null)
         {
            try
            {
               _loc1_.close();
            }
            catch(error:Error)
            {
            }
         }
      }
      
      public static function openFolder() : void
      {
         try
         {
            folder.createDirectory();
            folder.openWithDefaultApplication();
         }
         catch(error:Error)
         {
            Logger.warn("Could not open logs folder: " + error.message);
         }
      }
   }
}

