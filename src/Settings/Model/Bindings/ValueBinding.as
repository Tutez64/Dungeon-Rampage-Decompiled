package Settings.Model.Bindings
{
   public class ValueBinding implements ISettingBinding
   {
      
      private var mValue:*;
      
      public function ValueBinding(initial:*)
      {
         super();
         mValue = initial;
      }
      
      public function read() : *
      {
         return mValue;
      }
      
      public function write(value:*) : void
      {
         mValue = value;
      }
      
      public function writeInitial(value:*) : void
      {
         mValue = value;
      }
      
      public function destroy() : void
      {
      }
   }
}

