package SteamInput
{
   public interface IChatScrollTarget
   {
      
      function get canScroll() : Boolean;
      
      function scrollLines(lines:int) : void;
      
      function refreshScrollGlyphs() : void;
   }
}

