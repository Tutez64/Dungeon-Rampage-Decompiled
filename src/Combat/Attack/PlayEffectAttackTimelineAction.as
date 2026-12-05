package Combat.Attack
{
   import Actor.ActorGameObject;
   import Actor.ActorView;
   import Combat.Weapon.WeaponGameObject;
   import DistributedObjects.DistributedDungeonFloor;
   import Effects.EffectIconInsert;
   import Facade.DBFacade;
   import GameMasterDictionary.GMSkinVisualOverride;
   import GameMasterDictionary.GMWeaponAesthetic;
   import flash.geom.Vector3D;
   
   public class PlayEffectAttackTimelineAction extends PlayEffectTimelineAction
   {
      
      public static const TYPE:String = "attackEffect";
      
      public static const SWING_RIGHT:String = "attack_swingRight";
      
      public static const SWING_LEFT:String = "attack_swingLeft";
      
      public static const SWORD_TRAIL_DEFAULT_PREFIX:String = "db_fx_attack";
      
      protected var mActorPos:Vector3D;
      
      protected var mChargeTime:Number;
      
      protected var mWeapon:WeaponGameObject;
      
      public function PlayEffectAttackTimelineAction(actorGameObject:ActorGameObject, actorView:ActorView, dbFacade:DBFacade, distributedDungeonFloor:DistributedDungeonFloor, weapon:WeaponGameObject, effectName:String, effectPath:String, xOffset:Number = 0, yOffset:Number = 0, headingOffset:Number = 0, headingOffsetAngle:Number = 0, playAtTarget:Boolean = false, parentToActor:Boolean = false, behindAvatar:Boolean = false, scale:Number = 1, autoAdjustHeading:Boolean = false, loop:Boolean = false, layer:String = "sorted", managed:Boolean = false, useTimelineSpeed:Boolean = false, invertAngles:Boolean = false, insertParentName:String = "", insertIconPath:String = "", insertIconName:String = "")
      {
         super(actorGameObject,actorView,dbFacade,effectName,effectPath,xOffset,yOffset,headingOffset,headingOffsetAngle,playAtTarget,parentToActor,behindAvatar,scale,autoAdjustHeading,loop,layer,managed,useTimelineSpeed,invertAngles,insertParentName,insertIconPath,insertIconName);
         mDistributedDungeonFloor = distributedDungeonFloor;
         mWeapon = weapon;
         var _loc25_:Number = mWeapon != null ? mWeapon.collisionScale() : 1;
         mScale *= _loc25_;
         mXOffset *= _loc25_;
         mYOffset *= _loc25_;
      }
      
      public static function buildFromJson(actorGameObject:ActorGameObject, actorView:ActorView, dbFacade:DBFacade, distributedDungeonFloor:DistributedDungeonFloor, actionObj:Object, weapon:WeaponGameObject) : PlayEffectAttackTimelineAction
      {
         return new PlayEffectAttackTimelineAction(actorGameObject,actorView,dbFacade,distributedDungeonFloor,weapon,actionObj.name,actionObj.path,actionObj.xOffset,actionObj.yOffset,actionObj.headingOffset,actionObj.headingOffsetAngle,actionObj.playAtTarget,actionObj.parentToActor,actionObj.behindAvatar,actionObj.scale,actionObj.autoAdjustHeading,actionObj.loop,actionObj.layer,actionObj.managed,actionObj.useTimelineSpeed,actionObj.invertAngles,actionObj.insertParentName,actionObj.insertIconPath,actionObj.insertIconName);
      }
      
      override public function execute(timeline:ScriptTimeline) : void
      {
         var _loc5_:GMWeaponAesthetic = null;
         var _loc11_:uint = 0;
         if(mPlayAtTarget && timeline.targetActor == null)
         {
            return;
         }
         if(useTimelineSpeed)
         {
            mPlayRate = timeline.playSpeed;
         }
         var _loc4_:ActorGameObject = null;
         if(mParentToActor)
         {
            _loc4_ = mActorGameObject;
         }
         var _loc8_:Vector3D = calculatePositionBasedOnOffsets(timeline.targetActor);
         var _loc13_:String = mEffectName.substring();
         var _loc10_:Number = mActorGameObject.heading;
         var _loc2_:Number = 0;
         var _loc12_:Number = 0;
         if(mAutoAdjustHeading)
         {
            _loc2_ = _loc10_;
         }
         var _loc6_:Object = {};
         if(mInvertAngles)
         {
            _loc10_ += 180;
         }
         if(mEffectName.indexOf("_angle") >= 0)
         {
            if(mActorGameObject.currentWeapon)
            {
               _loc5_ = mActorGameObject.currentWeapon.weaponAesthetic;
            }
            if(_loc5_ && _loc5_.SwordTrailOverride)
            {
               _loc13_ = _loc13_.replace("db_fx_attack",_loc5_.SwordTrailOverride);
            }
            _loc6_ = convertAngleForEffectName(_loc10_);
            _loc13_ += _loc6_.string;
            if(_loc13_.indexOf("swing_angle") >= 0)
            {
               if(mActorGameObject.actorView.currentAnim == "attack_swingRight")
               {
                  _loc13_ += "_right";
               }
               else
               {
                  _loc13_ += "_left";
               }
            }
         }
         if(_loc6_.flip)
         {
            _loc12_ = 180;
         }
         var _loc9_:String = mEffectPath;
         var _loc3_:GMSkinVisualOverride = mActorGameObject.gmSkin ? mActorGameObject.gmSkin.visualOverride(GMSkinVisualOverride.CHANNEL_EFFECT,_loc13_) : null;
         if(_loc3_)
         {
            _loc13_ = _loc3_.To;
            if(_loc3_.hasAtlasPath())
            {
               _loc9_ = _loc3_.ToAtlasPath;
            }
         }
         var _loc7_:EffectIconInsert = mDoIconInsert ? new EffectIconInsert(mInsertIconPath,mInsertIconName,mInsertParentName) : null;
         _loc11_ = mActorGameObject.distributedDungeonFloor.effectManager.playEffect(DBFacade.buildFullDownloadPath(_loc9_),_loc13_,_loc8_,_loc4_,mBehindAvatar,mScale,0,0,_loc12_,_loc2_,mLoop,mLayer,mManaged,mPlayRate,_loc7_);
         if(mManaged)
         {
            timeline.mManagedEffects.add(_loc11_);
         }
      }
      
      public function convertAngleForEffectName(angle:int) : Object
      {
         var _loc3_:Object = {
            "string":"",
            "flip":true
         };
         if(angle < 0)
         {
            angle = 360 + angle;
         }
         var _loc2_:int = angle % 45;
         if(_loc2_ > 22)
         {
            angle += 45 - _loc2_;
         }
         else
         {
            angle -= _loc2_;
         }
         if(angle == 0 || angle == 360)
         {
            _loc3_.string = "180";
         }
         else if(angle == 45)
         {
            _loc3_.string = "135";
         }
         else if(angle == 315)
         {
            _loc3_.string = "225";
         }
         else
         {
            _loc3_.flip = false;
            _loc3_.string = angle.toString();
         }
         return _loc3_;
      }
      
      override public function destroy() : void
      {
         mWeapon = null;
         super.destroy();
      }
   }
}

