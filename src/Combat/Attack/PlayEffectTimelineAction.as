package Combat.Attack
{
   import Actor.ActorGameObject;
   import Actor.ActorView;
   import DistributedObjects.DistributedDungeonFloor;
   import Effects.EffectIconInsert;
   import Facade.DBFacade;
   import flash.geom.Vector3D;
   
   public class PlayEffectTimelineAction extends AttackTimelineAction
   {
      
      public static const TYPE:String = "effect";
      
      protected var mDistributedDungeonFloor:DistributedDungeonFloor;
      
      protected var mEffectName:String;
      
      protected var mEffectPath:String;
      
      protected var mXOffset:Number;
      
      protected var mYOffset:Number;
      
      protected var mHeadingOffset:Number;
      
      protected var mHeadingOffsetAngle:Number;
      
      protected var mParentToActor:Boolean;
      
      protected var mPlayAtTarget:Boolean;
      
      protected var mBehindAvatar:Boolean;
      
      protected var mScale:Number;
      
      protected var mAutoAdjustHeading:Boolean;
      
      protected var mLoop:Boolean;
      
      protected var mLayer:String;
      
      protected var mPlayRate:Number;
      
      protected var mUseTimelineSpeed:Boolean;
      
      protected var mInsertParentName:String;
      
      protected var mInsertIconPath:String;
      
      protected var mInsertIconName:String;
      
      protected var mDoIconInsert:Boolean;
      
      public var mManaged:Boolean;
      
      protected var mInvertAngles:Boolean = false;
      
      public function PlayEffectTimelineAction(actorGameObject:ActorGameObject, actorView:ActorView, dbFacade:DBFacade, effectName:String, effectPath:String, xOffset:Number = 0, yOffset:Number = 0, headingOffset:Number = 0, headingOffsetAngle:Number = 0, playAtTarget:Boolean = false, parentToActor:Boolean = false, behindAvatar:Boolean = false, scale:Number = 1, autoAdjustHeading:Boolean = false, loop:Boolean = false, layer:String = "sorted", managed:Boolean = false, useTimelineSpeed:Boolean = false, invertAngles:Boolean = false, insertParentName:String = "", insertIconPath:String = "", insertIconName:String = "")
      {
         super(actorGameObject,actorView,dbFacade);
         mEffectName = effectName;
         mEffectPath = effectPath;
         mXOffset = xOffset;
         mYOffset = yOffset;
         mHeadingOffset = headingOffset;
         mHeadingOffsetAngle = headingOffsetAngle;
         mPlayAtTarget = playAtTarget;
         mParentToActor = parentToActor;
         mBehindAvatar = behindAvatar;
         mScale = scale;
         mAutoAdjustHeading = autoAdjustHeading;
         mLoop = loop;
         mLayer = layer ?? "sorted";
         mManaged = managed;
         if(!mScale)
         {
            mScale = 1;
         }
         mPlayRate = 1;
         mUseTimelineSpeed = useTimelineSpeed;
         mInvertAngles = invertAngles;
         mInsertParentName = insertParentName;
         mInsertIconPath = insertIconPath;
         mInsertIconName = insertIconName;
         mDoIconInsert = mInsertParentName != null && mInsertIconPath != null && mInsertIconName != null;
      }
      
      public static function buildFromJson(actorGameObject:ActorGameObject, actorView:ActorView, dbFacade:DBFacade, actionObj:Object) : PlayEffectTimelineAction
      {
         return new PlayEffectTimelineAction(actorGameObject,actorView,dbFacade,actionObj.name,actionObj.path,actionObj.xOffset,actionObj.yOffset,actionObj.headingOffset,actionObj.headingOffsetAngle,actionObj.playAtTarget,actionObj.parentToActor,actionObj.behindAvatar,actionObj.scale,actionObj.autoAdjustHeading,actionObj.loop,actionObj.layer,actionObj.managed,actionObj.useTimelineSpeed,actionObj.invertAngles,actionObj.insertParentName,actionObj.insertIconPath,actionObj.insertIconName);
      }
      
      override public function destroy() : void
      {
         mDistributedDungeonFloor = null;
         mInsertParentName = "";
         mInsertIconName = "";
         super.destroy();
      }
      
      public function calculateHeadingOffset(offset:Number, heading:Number, actorPosition:Vector3D, angleAddition:Number = 0) : Vector3D
      {
         heading += angleAddition;
         if(heading < 0)
         {
            heading = 360 + heading;
         }
         heading = convertToRadians(heading);
         var _loc5_:Vector3D = new Vector3D(0,0,0);
         _loc5_.x = actorPosition.x + offset * Math.cos(heading);
         _loc5_.y = actorPosition.y + offset * Math.sin(heading);
         return _loc5_;
      }
      
      private function convertToRadians(angle:Number) : Number
      {
         return angle * 3.141592653589793 / 180;
      }
      
      public function get useTimelineSpeed() : Boolean
      {
         return mUseTimelineSpeed;
      }
      
      public function calculatePositionBasedOnOffsets(targetActor:ActorGameObject) : Vector3D
      {
         var _loc3_:Vector3D = null;
         var _loc2_:Vector3D = new Vector3D(0,0,0);
         if(mPlayAtTarget)
         {
            _loc2_ = targetActor.position;
         }
         else
         {
            _loc3_ = new Vector3D(0,0,0);
            if(!mParentToActor)
            {
               if(mHeadingOffset)
               {
                  _loc3_ = mActorGameObject.position;
               }
               else
               {
                  _loc2_ = mActorGameObject.position;
               }
            }
            if(!mHeadingOffsetAngle)
            {
               mHeadingOffsetAngle = 0;
            }
            if(mHeadingOffset)
            {
               _loc2_ = calculateHeadingOffset(mHeadingOffset,mActorGameObject.heading,_loc3_,mHeadingOffsetAngle);
            }
         }
         if(!mYOffset)
         {
            mYOffset = 0;
         }
         if(!mXOffset)
         {
            mXOffset = 0;
         }
         _loc2_.y += mYOffset;
         _loc2_.x += mXOffset;
         return _loc2_;
      }
      
      override public function execute(timeline:ScriptTimeline) : void
      {
         super.execute(timeline);
         if(mPlayAtTarget && timeline.targetActor == null)
         {
            return;
         }
         mPlayRate = timeline.playSpeed;
         var _loc2_:ActorGameObject = null;
         if(mParentToActor)
         {
            _loc2_ = mActorGameObject;
         }
         var _loc3_:Vector3D = calculatePositionBasedOnOffsets(timeline.targetActor);
         var _loc4_:EffectIconInsert = mDoIconInsert ? new EffectIconInsert(mInsertIconPath,mInsertIconName,mInsertParentName) : null;
         var _loc5_:uint = mActorGameObject.distributedDungeonFloor.effectManager.playEffect(DBFacade.buildFullDownloadPath(mEffectPath),mEffectName,_loc3_,_loc2_,mBehindAvatar,mScale,0,0,0,0,false,mLayer,mManaged,mPlayRate,_loc4_);
         if(mManaged)
         {
            timeline.mManagedEffects.add(_loc5_);
         }
      }
   }
}

