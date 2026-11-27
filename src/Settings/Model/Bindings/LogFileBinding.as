package Settings.Model.Bindings
{
   import Settings.Model.GameLogFile;
   
   public class LogFileBinding implements ISettingBinding
   {
      
      public function LogFileBinding()
      {
         super();
      }
      
      public function read() : *
      {
         return GameLogFile.enabled;
      }
      
      public function write(value:*) : void
      {
         GameLogFile.enabled = value;
      }
      
      public function writeInitial(value:*) : void
      {
         write(value);
      }
      
      public function destroy() : void
      {
         GameLogFile.enabled = false;
      }
   }
}

