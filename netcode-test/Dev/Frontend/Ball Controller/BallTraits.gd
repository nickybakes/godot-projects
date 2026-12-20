extends MCCTraits
class_name BallTraits

@export var gravity : float = 10;
@export var gravityFallMultiplier : float = 1.5;
@export_range(0.0, 1.0, .01) var floorMinNormalY : float = .2;
@export var moveSpeed : float = 5;
@export var moveControl : float = 5;
@export_range(0.0, 1.0, .01) var moveControlSteepnessFactor : float = 1.0;
@export var deceleration : float = 3;
@export var overSpeedThreshold : float = 5;
@export var overSpeedLimitDirectionalControl : float = .5;
@export var overSpeedMoveControl : float = 5;
@export var overSpeedDeceleration : float = 1.0;
@export_range(0.0, 1.0, .01) var wallMaxDotProduct : float = .3;
@export var wallMaxRequiredSpeed : float = 20.0;
@export var basicBounceMoveControlCooldown : Curve

@export_category("Auto Aim")
@export var autoAimPowerBySpeedCurve : Curve;
@export var autoAimCooldown : Curve;

@export_category("Electric")
@export var electricBuildUpBySpeed : Curve

@export_category("Jump")
@export var jumpForce : float = 3;
@export var jumpHover : float = 3;
@export var jumpInitialStaminaCost : float = 1;
@export var jumpHoverStaminaCost : float = 1;
@export var maxJumpTime : float = 1;
@export var jukeInvulnTime : float = .5;
@export var jukeBounceTraits : BallBounceTraits;
@export var jumpStaminaCooldownThreshold = .1;
@export var jumpStaminaCooldownMultiplier = 2.0;

@export_category("Bounce")
@export_range(0.0, 1.0, .01) var basicBounceMinDotProduct : float = .8;
@export var basicBounceRequiredMinSpeed : float = 4;
@export var stickyBounceRequiredMinSpeed : float = 10;
@export var basicBounceStickTimeForSpeed : Curve;
@export var basicBounceTraits : BallBounceTraits;

@export_category("Slam")
@export_range(0.0, 1.0, .01) var slamMinDotProduct : float = .8;
@export var slamRequiredMinSpeed : float = 4;
@export var slamTime : float = .75;
@export var slamCheckDelay : float = .1;
@export var slamCheckDuration : float = .1;
@export var maxNumOfSlammedBalls : int = 8;
@export var slamBounceTraits : BallBounceTraits;

@export_group("Damage Calculation")
@export var baseSlamDamage : float = 4;
@export var slamDamageSpeedScalar : float = 10;
@export var slamDamageElectricMultScalar : float = 1;
@export var maxSlamDamage : float = 20;

@export_group("Slam Bounce")
@export var slamVictimBounceTraits : BallBounceTraits;
@export var slamBlockerBounceTraits : BallBounceTraits;

@export_category("Charge")
@export var timeTilMaxCharge : float = .5;
@export var minChargeTime : float = .1;
@export var chargeDeceleration : float = 7;
@export_range(-1, 1, .01) var chargeDirectionMaxY : float = 0;
@export var chargeStaminaCost : float = 1;
@export var chargeMinStaminaCost : float = .3;

@export_category("Launch")
@export var minLaunchSpeed : float = 20;
@export var maxLaunchSpeed : float = 40;

@export_category("Block")
@export var blockDecelMin : float = 10;
@export var blockDecelMax : float = 30;
@export var blockDecelMaxSpeed : float = 40;
@export var blockMoveSpeed : float = 3;
@export var blockStaminaSpeedBoost : float = 0.5;
@export var basicBounceWhileBlockingTraits : BallBounceTraits;
@export var blockBuffer : float = 0.3;

@export_range(0.0, 1.0, .01) var blockVerticalBounceDamp : float = 0.5;

@export_category("Deflect")
@export var deflectBounceTraits : BallBounceTraits;

@export_category("Strike")
@export var maxNumOfStrikedBalls : int = 1;
@export var minRequiredStrikeSpeed : float = 10;

@export_group("Damage Calculation")
@export var baseStrikeDamage : float = 4;
@export var strikeDamageSpeedScalar : float = 10;
@export var strikeDamageElectricMultScalar : float = 1;
@export var maxStrikeDamage : float = 20;

@export_group("Recovery")
@export var strikeActivatorRecoveryTime : float = .5;
@export var strikeVictimRecoveryTime : float = .5;

@export var strikeActivatorDeceleration : float = 1;
@export var strikeVictimDeceleration : float = .5;

@export_group("Strike Bounce")
@export var strikeSuccessBounceTraits : BallBounceTraits;
@export var strikeFailedBounceTraits : BallBounceTraits;
@export var strikeVictimBounceTraits : BallBounceTraits;
@export var strikeBlockerBounceTraits : BallBounceTraits;

@export_category("Clash")
@export var maxClashTime : float = 1.0;
@export var clashDeceleration : float = 10;
@export var clashBounceTraits : BallBounceTraits;

@export_category("Grab")
@export var maxNumOfGrabbedBalls : int = 8;
@export var grabAttemptBoost : BallBounceTraits;
@export var grabAttemptDeceleration : float = 5.0;
@export var grabAttemptSuccessSpeed : float = 10.0;
@export var grabAttemptSuccessMinSpeed : float = 10.0;
@export var grabAttemptSuccessMaxSpeed : float = 30.0;
@export var grabStaminaCost : float = .5;
@export var grabCheckDelay : float = .1;
@export var grabCheckDuration : float = .1;
@export var grabAttemptDuration : float = .4;
@export var grabRecoveryTime : float = .25;

@export_group("Damage Calculation")
@export var baseGrabDamage : float = 10;
@export var grabDamageElectricMultScalar : float = 1;

@export_group("Success")
@export var grabVerticalSpeedOverTime : Curve;
@export var grabAimPowerOverTime : Curve;
@export var grabSuccessDeceleration : float = 10.0;
@export var grabAimingTime : float;
@export_range(-1, 0, .01) var grabDirectionMaxY : float = 0;
@export var grabMinTime : float;
@export var grabSuccessBounce : BallBounceTraits;
@export var grabSuccessMaxTimeFailsafe : float = 5.0;

@export_group("Victim")
@export var grabVictimTopDownOffset : float = 3.0;
@export var grabVictimVerticalOffset : float = 3.0;
@export_range(0.0, 1.0, 0.01) var grabVictimBounceAngleMix : float = .5;
@export var grabVictimBounceAnglePower : float = 1.0;
@export var grabVictimBounce : BallBounceTraits;


@export_group("Fail")
@export var grabFailRecoveryTime : float = 1.0;
@export var grabFailDeceleration : float = 6.0;

@export_category("Repsawn")
@export var respawnTime : float = 5.0;
@export var knockedOutTime : float = 2.0;


@export_category("Misc")
@export var fallbackMaxTimeInState : float = 8;
@export var interactionAttemptMaxTime : float = 3;

var zero := 0.0;
var one := 1.0;
