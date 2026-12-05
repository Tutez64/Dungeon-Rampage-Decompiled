package SteamInput
{
   public class BusterChatScrollGate
   {
      
      private var mWasDown:Boolean = false;
      
      private var mPressGoesToChat:Boolean = false;
      
      public function BusterChatScrollGate()
      {
         super();
      }
      
      public function isPressStart(isDown:Boolean) : Boolean
      {
         return isDown && !mWasDown;
      }
      
      public function filter(isDown:Boolean, chatTakesPress:Boolean) : Boolean
      {
         if(isDown && !mWasDown)
         {
            mPressGoesToChat = chatTakesPress;
         }
         mWasDown = isDown;
         if(!isDown)
         {
            mPressGoesToChat = false;
         }
         return isDown && !mPressGoesToChat;
      }
      
      public function reset() : void
      {
         mWasDown = false;
         mPressGoesToChat = false;
      }
   }
}

