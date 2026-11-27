package NetworkCode.Transport
{
   public class GameEndpoints
   {
      
      public var address:String;
      
      public var port:int;
      
      public var wssPath:String;
      
      public var enforceServerCertificate:Boolean;
      
      public var tlsOffered:Boolean;
      
      public var fallbackPort:int;
      
      public function GameEndpoints(address:String, port:int, wssPath:String = "", enforceServerCertificate:Boolean = true, tlsOffered:Boolean = true, fallbackPort:int = 0)
      {
         super();
         this.address = address;
         this.port = port;
         this.wssPath = normalizePath(wssPath);
         this.enforceServerCertificate = enforceServerCertificate;
         this.tlsOffered = tlsOffered;
         this.fallbackPort = fallbackPort;
      }
      
      private static function describePath(path:String) : String
      {
         return path == "" ? "(not offered)" : path;
      }
      
      private static function normalizePath(path:String) : String
      {
         if(path == null || path == "")
         {
            return "";
         }
         return path.charAt(0) == "/" ? path : "/" + path;
      }
      
      public function get wssUrl() : String
      {
         return wssUrlForPort(port);
      }
      
      public function wssUrlForPort(port:int) : String
      {
         var _loc2_:String = port == 443 ? address : address + ":" + port;
         return wssPath == "" ? "" : "wss://" + _loc2_ + wssPath;
      }
      
      public function get authority() : String
      {
         return port == 443 ? address : address + ":" + port;
      }
      
      public function toString() : String
      {
         return "GameEndpoints(" + address + ":" + port + " tlsSocket=" + (tlsOffered ? "offered" : "not offered") + " fallbackPort=" + fallbackPort + " wssPath=" + describePath(wssPath) + " enforceCert=" + enforceServerCertificate + ")";
      }
   }
}

