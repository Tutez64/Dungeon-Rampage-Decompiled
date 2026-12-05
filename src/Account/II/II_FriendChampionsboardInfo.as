package Account.II
{
   import Collections.Map;
   import Json.JsonCodec;
   
   public class II_FriendChampionsboardInfo
   {
      
      public var nodeIdToScore:Map;
      
      public var nodeIdToActiveSkin:Map;
      
      private var mNodeIdToFriendInfoJson:Map;
      
      public function II_FriendChampionsboardInfo(friendLeaderboardJson:Object)
      {
         super();
         nodeIdToScore = new Map();
         nodeIdToActiveSkin = new Map();
         mNodeIdToFriendInfoJson = new Map();
         updateMapNodeScore(friendLeaderboardJson);
      }
      
      public function updateMapNodeScore(friendLeaderboardJson:Object) : void
      {
         nodeIdToScore.add(friendLeaderboardJson.mapnode_id,friendLeaderboardJson.score);
         nodeIdToActiveSkin.add(friendLeaderboardJson.mapnode_id,friendLeaderboardJson.active_skin);
         mNodeIdToFriendInfoJson.add(friendLeaderboardJson.mapnode_id,friendLeaderboardJson);
      }
      
      public function getWeaponsForNodeId(nodeId:uint) : Vector.<Object>
      {
         var _loc3_:Object = null;
         var _loc2_:Vector.<Object> = new Vector.<Object>();
         if(mNodeIdToFriendInfoJson.hasKey(nodeId))
         {
            _loc3_ = mNodeIdToFriendInfoJson.itemFor(nodeId);
            _loc2_.push(_loc3_.weapon1 != null ? JsonCodec.decode(_loc3_.weapon1) : null);
            _loc2_.push(_loc3_.weapon2 != null ? JsonCodec.decode(_loc3_.weapon2) : null);
            _loc2_.push(_loc3_.weapon3 != null ? JsonCodec.decode(_loc3_.weapon3) : null);
         }
         return _loc2_;
      }
   }
}

