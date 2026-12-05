package SteamInput
{
   public class ChatScrollRepeater
   {
      
      public static const REPEAT_DELAY_MS:int = 300;
      
      public static const REPEAT_INTERVAL_MS:int = 100;
      
      private var mDirection:int = 0;
      
      private var mNextRepeatAt:int = 0;
      
      private var mUpWasHeld:Boolean = false;
      
      private var mDownWasHeld:Boolean = false;
      
      public function ChatScrollRepeater()
      {
         super();
      }
      
      public function update(upHeld:Boolean, downHeld:Boolean, chatOpen:Boolean, now:int) : int
      {
         var _loc5_:int = upHeld && !mUpWasHeld ? -1 : (downHeld && !mDownWasHeld ? 1 : 0);
         mUpWasHeld = upHeld;
         mDownWasHeld = downHeld;
         if(_loc5_ != 0)
         {
            mDirection = chatOpen ? _loc5_ : 0;
            mNextRepeatAt = now + 300;
            return mDirection;
         }
         if(mDirection == 0)
         {
            return 0;
         }
         if(!(mDirection < 0 ? upHeld : downHeld) || !chatOpen)
         {
            mDirection = 0;
            return 0;
         }
         if(now < mNextRepeatAt)
         {
            return 0;
         }
         mNextRepeatAt = now + 100;
         return mDirection;
      }
   }
}

