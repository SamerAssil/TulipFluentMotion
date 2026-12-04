{*******************************************************************************
  TulipFluentMotion - Fluent Animation & Motion Library for Delphi FMX

  Unit:      Tulip.FluentMotion.Builder
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.Builder;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Math,
  System.Types,
  System.Generics.Collections,
  System.UITypes,
  FMX.Controls,
  Tulip.FluentMotion.Types,
  Tulip.FluentMotion.Interfaces,
  Tulip.FluentMotion.Phase,
  Tulip.FluentMotion.Driver,
  Tulip.FluentMotion.Effect.Base,
  Tulip.FluentMotion.Effect.Scale,
  Tulip.FluentMotion.Effect.Translate,
  Tulip.FluentMotion.Effect.Fade,
  Tulip.FluentMotion.Effect.Rotate,
  Tulip.FluentMotion.Effect.ColorTransition,
  Tulip.FluentMotion.Effect.Shake,
  Tulip.FluentMotion.Effect.Pulse,
  Tulip.FluentMotion.Effect.Wait,
  Tulip.FluentMotion.Effect.Transition,
  Tulip.FluentMotion.Effect.Wiggle,
  Tulip.FluentMotion.Effect.Resize;

type
  { Fluent Motion Builder: Implements SwiftUI-style chaining }
  TFluentMotionBuilder = class(TInterfacedObject, IMotionBuilder)
  private
    FControl: TControl;
    FCurrentPhase: IMotionPhase;
    FPhases: TList<IMotionPhase>;
    FCurrentDurationMs: Cardinal;
    FCurrentDelayMs: Cardinal;
    FCurrentEase: TFluentEase;
    FCurrentSpring: TFluentSpring;
    FUseSpring: Boolean;
    FRepeatCount: Integer;
    FAutoreverse: Boolean;
    FSpeed: Single;
    FCurrentAnchor: TMotionAnchor;
    FCurrentCustomAnchorPoint: TPointF;
    FAnchorExplicitlySet: Boolean;
    FDurationExplicitlySet: Boolean;
    FOnCompleteCallback: TMotionCallback;
    FOnProgressCallback: TMotionProgressCallback;

    procedure EnsureCurrentPhase;
    procedure AddConfiguredEffect(const AEffect: TFluentMotionEffectBase);
    procedure ApplyStepAnchor(const AEffect: TFluentMotionEffectBase; const AAnchor: TMotionAnchor);
    procedure SetPhaseDuration(const ADurationMs: Cardinal);
    function EffectiveDuration(const ADurationMs: Cardinal; const ADefaultMs: Cardinal = 250): Cardinal;
  public
    constructor Create(const AControl: TControl);
    destructor Destroy; override;

    { Timing & Easing }
    function Duration(const ADurationMs: Cardinal): IMotionBuilder;
    function Delay(const ADelayMs: Cardinal): IMotionBuilder;
    function Speed(const ASpeed: Single): IMotionBuilder;
    function WithEase(const AEase: TFluentEase): IMotionBuilder;
    function WithSpring(const ASpring: TFluentSpring): IMotionBuilder;
    function PhaseEase(const AEase: TFluentEase): IMotionBuilder;
    function PhaseSpring(const ASpring: TFluentSpring): IMotionBuilder;
    function WithAngle(const AAngleDeg: Single): IMotionBuilder;
    function RepeatCount(const ACount: Integer): IMotionBuilder;
    function RepeatForever(const AAutoreverse: Boolean = True): IMotionBuilder;
    function Autoreverse(const AEnabled: Boolean = True): IMotionBuilder;
    function Anchor(const AAnchor: TMotionAnchor): IMotionBuilder; overload;
    function Anchor(const ACustomPoint: TPointF): IMotionBuilder; overload;

    { Physical Transformations }
    function Scale(const ATargetScale: Single; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.Center): IMotionBuilder; overload;
    function Scale(const AFromScale, ATargetScale: Single; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.Center): IMotionBuilder; overload;
    function ScaleX(const ATargetScaleX: Single; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.Center): IMotionBuilder;
    function ScaleY(const ATargetScaleY: Single; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.Center): IMotionBuilder;

    function Move(const ADeltaX, ADeltaY: Single; const ADurationMs: Cardinal = 250): IMotionBuilder; overload;
    function Move(const ADeltaX, ADeltaY: Single; const AAnchor: TMotionAnchor): IMotionBuilder; overload;
    function Move(const ADeltaX, ADeltaY: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder; overload;
    function Move(const ADelta: TPointF; const ADurationMs: Cardinal = 250): IMotionBuilder; overload;
    function Move(const ADelta: TPointF; const AAnchor: TMotionAnchor): IMotionBuilder; overload;
    function Move(const ADelta: TPointF; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder; overload;
    function MoveX(const ADeltaX: Single; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft): IMotionBuilder;
    function MoveY(const ADeltaY: Single; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft): IMotionBuilder;
    function MoveTo(const ATargetX, ATargetY: Single; const ADurationMs: Cardinal = 250): IMotionBuilder; overload;
    function MoveTo(const ATargetX, ATargetY: Single; const AAnchor: TMotionAnchor): IMotionBuilder; overload;
    function MoveTo(const ATargetX, ATargetY: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder; overload;
    function MoveTo(const ATargetPoint: TPointF; const ADurationMs: Cardinal = 250): IMotionBuilder; overload;
    function MoveTo(const ATargetPoint: TPointF; const AAnchor: TMotionAnchor): IMotionBuilder; overload;
    function MoveTo(const ATargetPoint: TPointF; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder; overload;
    function SnapTo(const ATargetX, ATargetY: Single; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft): IMotionBuilder; overload;
    function SnapTo(const ATargetPoint: TPointF; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft): IMotionBuilder; overload;
    function SnapTo(const ATargetControl: TControl; const AAnchor: TMotionAnchor = TMotionAnchor.Center): IMotionBuilder; overload;

    function Rotate(const ATargetAngleDeg: Single; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.Center): IMotionBuilder;
    function RotateBy(const ADeltaAngleDeg: Single; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.Center): IMotionBuilder;

    function Fade(const ATargetOpacity: Single; const ADurationMs: Cardinal = 200): IMotionBuilder; overload;
    function Fade(const AFromOpacity, ATargetOpacity: Single; const ADurationMs: Cardinal = 200): IMotionBuilder; overload;
    function FadeIn(const ADurationMs: Cardinal = 200): IMotionBuilder;
    function FadeOut(const ADurationMs: Cardinal = 200): IMotionBuilder;

    { Color Transition & Tint (SwiftUI tint / foregroundStyle) }
    function ColorTo(const ATargetColor: TAlphaColor; const ADurationMs: Cardinal = 250): IMotionBuilder; overload;
    function ColorTo(const AFromColor, ATargetColor: TAlphaColor; const ADurationMs: Cardinal): IMotionBuilder; overload;
    function ColorFromTo(const AFromColor, ATargetColor: TAlphaColor; const ADurationMs: Cardinal = 250): IMotionBuilder;
    function Tint(const ATintColor: TAlphaColor; const ADurationMs: Cardinal = 250): IMotionBuilder;

    { Micro-interactions }
    function Shake(const AIntensity: Single = 8.0; const ADurationMs: Cardinal = 350): IMotionBuilder;
    function Pulse(const AScalePeak: Single = 1.12; const ADurationMs: Cardinal = 280; const AAnchor: TMotionAnchor = TMotionAnchor.Center): IMotionBuilder;
    function Bounce(const AHeight: Single = 16.0; const ADurationMs: Cardinal = 320): IMotionBuilder;
    function Wiggle(const AIntensityDeg: Single = 2.5; const ADurationMs: Cardinal = 350; const AAnchor: TMotionAnchor = TMotionAnchor.Center): IMotionBuilder;

    { Transitions (SwiftUI transitions) }
    function SlideIn(const ADirection: TTransitionDirection = TTransitionDirection.FromLeft; const ADistance: Single = 0; const ADurationMs: Cardinal = 300): IMotionBuilder;
    function SlideOut(const ADirection: TTransitionDirection = TTransitionDirection.FromRight; const ADistance: Single = 0; const ADurationMs: Cardinal = 300): IMotionBuilder;
    function PopIn(const ADurationMs: Cardinal = 350; const AAnchor: TMotionAnchor = TMotionAnchor.Center): IMotionBuilder;
    function PopOut(const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.Center): IMotionBuilder;

    { Layout Resize }
    function ResizeTo(const ATargetWidth, ATargetHeight: Single; const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.Center): IMotionBuilder;
    function ResizeWidth(const ATargetWidth: Single; const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.Center): IMotionBuilder;
    function ResizeHeight(const ATargetHeight: Single; const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.Center): IMotionBuilder;

    { Phasing & Delays }
    function Wait(const AWaitMs: Cardinal): IMotionBuilder;
    function &Then: IMotionBuilder;
    function ThenDo(const ACallback: TMotionCallback): IMotionBuilder;

    { Callbacks }
    function OnProgress(const ACallback: TMotionProgressCallback): IMotionBuilder;
    function OnComplete(const ACallback: TMotionCallback): IMotionBuilder;

    { Lifecycle Execution }
    function Start: IMotionBuilder;
    function Stop: IMotionBuilder;
    function Reset: IMotionBuilder;
    function Pause: IMotionBuilder;
    function Resume: IMotionBuilder;
    function Seek(const AProgress: Single): IMotionBuilder;
  end;

implementation

{ TFluentMotionBuilder }

constructor TFluentMotionBuilder.Create(const AControl: TControl);
begin
  inherited Create;
  FControl := AControl;
  FPhases := TList<IMotionPhase>.Create;
  FCurrentPhase := nil;
  FCurrentDurationMs := 250;
  FCurrentDelayMs := 0;
  FCurrentEase := TFluentEase.OutCubic;
  FCurrentSpring := TFluentSpring.Smooth;
  FUseSpring := False;
  FRepeatCount := 0;
  FAutoreverse := False;
  FSpeed := 1.0;
  FCurrentAnchor := TMotionAnchor.Center;
  FCurrentCustomAnchorPoint := PointF(0.5, 0.5);
  FAnchorExplicitlySet := False;
  FDurationExplicitlySet := False;
end;

destructor TFluentMotionBuilder.Destroy;
begin
  FPhases.Free;
  inherited Destroy;
end;

procedure TFluentMotionBuilder.EnsureCurrentPhase;
begin
  if not Assigned(FCurrentPhase) then
  begin
    FCurrentPhase := TFluentMotionPhase.Create;
    FPhases.Add(FCurrentPhase);
  end;
end;

procedure TFluentMotionBuilder.AddConfiguredEffect(const AEffect: TFluentMotionEffectBase);
begin
  if not Assigned(AEffect) then
    Exit;

  EnsureCurrentPhase;

  if FUseSpring then
    AEffect.SetSpring(FCurrentSpring)
  else
    AEffect.SetEase(FCurrentEase);

  if FCurrentDelayMs > 0 then
    AEffect.SetDelay(FCurrentDelayMs);

  AEffect.SetAnchor(FCurrentAnchor, FCurrentCustomAnchorPoint);
  AEffect.Attach(FControl);
  FCurrentPhase.AddEffect(AEffect);
  // Reset transient per-step delay
  FCurrentDelayMs := 0;
end;

procedure TFluentMotionBuilder.ApplyStepAnchor(const AEffect: TFluentMotionEffectBase; const AAnchor: TMotionAnchor);
var
  EffectiveAnchor: TMotionAnchor;
  EffectiveCustomPoint: TPointF;
begin
  if not Assigned(AEffect) then
    Exit;

  if FAnchorExplicitlySet then
  begin
    EffectiveAnchor := FCurrentAnchor;
    EffectiveCustomPoint := FCurrentCustomAnchorPoint;
  end
  else
  begin
    EffectiveAnchor := AAnchor;
    EffectiveCustomPoint := AAnchor.ToPointF(PointF(0.5, 0.5));
  end;

  AEffect.SetAnchor(EffectiveAnchor, EffectiveCustomPoint);
end;

procedure TFluentMotionBuilder.SetPhaseDuration(const ADurationMs: Cardinal);
var
  I: Integer;
  Eff: IMotionEffect;
begin
  FCurrentDurationMs := ADurationMs;
  FDurationExplicitlySet := True;
  if Assigned(FCurrentPhase) then
  begin
    for I := 0 to FCurrentPhase.GetEffectsCount - 1 do
    begin
      Eff := FCurrentPhase.GetEffect(I);
      if Eff is TFluentMotionEffectBase then
      begin
        // If the prior effect had a default duration, sync it to the new phase duration
        if (Eff.GetDurationMs = 250) or (Eff.GetDurationMs = 200) then
          TFluentMotionEffectBase(Eff).SetDuration(ADurationMs);
      end;
    end;
  end;
end;

function TFluentMotionBuilder.EffectiveDuration(const ADurationMs: Cardinal; const ADefaultMs: Cardinal): Cardinal;
begin
  if ADurationMs <> ADefaultMs then
  begin
    SetPhaseDuration(ADurationMs);
    Result := ADurationMs;
  end
  else if FDurationExplicitlySet then
    Result := FCurrentDurationMs
  else
    Result := ADefaultMs;
end;

function TFluentMotionBuilder.Duration(const ADurationMs: Cardinal): IMotionBuilder;
begin
  SetPhaseDuration(ADurationMs);
  Result := Self;
end;

function TFluentMotionBuilder.Delay(const ADelayMs: Cardinal): IMotionBuilder;
begin
  FCurrentDelayMs := ADelayMs;
  Result := Self;
end;

function TFluentMotionBuilder.Speed(const ASpeed: Single): IMotionBuilder;
begin
  FSpeed := Max(0.0, ASpeed);
  Result := Self;
end;

function TFluentMotionBuilder.WithEase(const AEase: TFluentEase): IMotionBuilder;
var
  Eff: IMotionEffect;
begin
  if Assigned(FCurrentPhase) and (FCurrentPhase.GetEffectsCount > 0) then
  begin
    Eff := FCurrentPhase.GetEffect(FCurrentPhase.GetEffectsCount - 1);
    if Eff is TFluentMotionEffectBase then
      TFluentMotionEffectBase(Eff).SetEase(AEase);
  end
  else
  begin
    FCurrentEase := AEase;
    FUseSpring := False;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.WithSpring(const ASpring: TFluentSpring): IMotionBuilder;
var
  Eff: IMotionEffect;
begin
  if Assigned(FCurrentPhase) and (FCurrentPhase.GetEffectsCount > 0) then
  begin
    Eff := FCurrentPhase.GetEffect(FCurrentPhase.GetEffectsCount - 1);
    if Eff is TFluentMotionEffectBase then
      TFluentMotionEffectBase(Eff).SetSpring(ASpring);
  end
  else
  begin
    FCurrentSpring := ASpring;
    FUseSpring := True;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.PhaseEase(const AEase: TFluentEase): IMotionBuilder;
var
  I: Integer;
  Eff: IMotionEffect;
begin
  FCurrentEase := AEase;
  FUseSpring := False;
  if Assigned(FCurrentPhase) then
  begin
    for I := 0 to FCurrentPhase.GetEffectsCount - 1 do
    begin
      Eff := FCurrentPhase.GetEffect(I);
      if Eff is TFluentMotionEffectBase then
        TFluentMotionEffectBase(Eff).SetEase(AEase);
    end;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.PhaseSpring(const ASpring: TFluentSpring): IMotionBuilder;
var
  I: Integer;
  Eff: IMotionEffect;
begin
  FCurrentSpring := ASpring;
  FUseSpring := True;
  if Assigned(FCurrentPhase) then
  begin
    for I := 0 to FCurrentPhase.GetEffectsCount - 1 do
    begin
      Eff := FCurrentPhase.GetEffect(I);
      if Eff is TFluentMotionEffectBase then
        TFluentMotionEffectBase(Eff).SetSpring(ASpring);
    end;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.WithAngle(const AAngleDeg: Single): IMotionBuilder;
begin
  Result := Self;
end;

function TFluentMotionBuilder.RepeatCount(const ACount: Integer): IMotionBuilder;
begin
  FRepeatCount := ACount;
  Result := Self;
end;

function TFluentMotionBuilder.RepeatForever(const AAutoreverse: Boolean): IMotionBuilder;
begin
  FRepeatCount := -1;
  FAutoreverse := AAutoreverse;
  Result := Self;
end;

function TFluentMotionBuilder.Autoreverse(const AEnabled: Boolean): IMotionBuilder;
begin
  FAutoreverse := AEnabled;
  Result := Self;
end;

function TFluentMotionBuilder.Anchor(const AAnchor: TMotionAnchor): IMotionBuilder;
var
  I: Integer;
  Eff: IMotionEffect;
  AnchorEff: IAnchorableEffect;
begin
  FCurrentAnchor := AAnchor;
  FCurrentCustomAnchorPoint := AAnchor.ToPointF(PointF(0.5, 0.5));
  FAnchorExplicitlySet := True;
  if Assigned(FCurrentPhase) then
  begin
    for I := 0 to FCurrentPhase.GetEffectsCount - 1 do
    begin
      Eff := FCurrentPhase.GetEffect(I);
      if Supports(Eff, IAnchorableEffect, AnchorEff) then
        AnchorEff.SetAnchor(AAnchor, FCurrentCustomAnchorPoint);
    end;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.Anchor(const ACustomPoint: TPointF): IMotionBuilder;
var
  I: Integer;
  Eff: IMotionEffect;
  AnchorEff: IAnchorableEffect;
begin
  FCurrentAnchor := TMotionAnchor.Custom;
  FCurrentCustomAnchorPoint := ACustomPoint;
  FAnchorExplicitlySet := True;
  if Assigned(FCurrentPhase) then
  begin
    for I := 0 to FCurrentPhase.GetEffectsCount - 1 do
    begin
      Eff := FCurrentPhase.GetEffect(I);
      if Supports(Eff, IAnchorableEffect, AnchorEff) then
        AnchorEff.SetAnchor(TMotionAnchor.Custom, ACustomPoint);
    end;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.Scale(const ATargetScale: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentScaleEffect;
begin
  Eff := TFluentScaleEffect.Create(ATargetScale, EffectiveDuration(ADurationMs, 250));
  AddConfiguredEffect(Eff);
  ApplyStepAnchor(Eff, AAnchor);
  Result := Self;
end;

function TFluentMotionBuilder.Scale(const AFromScale, ATargetScale: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentScaleEffect;
begin
  Eff := TFluentScaleEffect.Create(AFromScale, ATargetScale, EffectiveDuration(ADurationMs, 250));
  AddConfiguredEffect(Eff);
  ApplyStepAnchor(Eff, AAnchor);
  Result := Self;
end;

function TFluentMotionBuilder.ScaleX(const ATargetScaleX: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentScaleEffect;
begin
  Eff := TFluentScaleEffect.MakeXY(ATargetScaleX, 1.0, EffectiveDuration(ADurationMs, 250));
  AddConfiguredEffect(Eff);
  ApplyStepAnchor(Eff, AAnchor);
  Result := Self;
end;

function TFluentMotionBuilder.ScaleY(const ATargetScaleY: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentScaleEffect;
begin
  Eff := TFluentScaleEffect.MakeXY(1.0, ATargetScaleY, EffectiveDuration(ADurationMs, 250));
  AddConfiguredEffect(Eff);
  ApplyStepAnchor(Eff, AAnchor);
  Result := Self;
end;

function TFluentMotionBuilder.Move(const ADeltaX, ADeltaY: Single; const ADurationMs: Cardinal): IMotionBuilder;
var
  Eff: TFluentTranslateEffect;
begin
  Eff := TFluentTranslateEffect.CreateRelative(ADeltaX, ADeltaY, EffectiveDuration(ADurationMs, 250));
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.Move(const ADeltaX, ADeltaY: Single; const AAnchor: TMotionAnchor): IMotionBuilder;
begin
  Result := Move(ADeltaX, ADeltaY, EffectiveDuration(250, 250), AAnchor);
end;

function TFluentMotionBuilder.Move(const ADeltaX, ADeltaY: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentTranslateEffect;
  Dur: Cardinal;
begin
  FCurrentAnchor := AAnchor;
  FCurrentCustomAnchorPoint := AAnchor.ToPointF(PointF(0.0, 0.0));
  FAnchorExplicitlySet := True;
  Dur := EffectiveDuration(ADurationMs, 250);
  Eff := TFluentTranslateEffect.CreateRelative(ADeltaX, ADeltaY, Dur);
  Eff.SetAnchor(AAnchor, FCurrentCustomAnchorPoint);
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.Move(const ADelta: TPointF; const ADurationMs: Cardinal): IMotionBuilder;
begin
  Result := Move(ADelta.X, ADelta.Y, ADurationMs);
end;

function TFluentMotionBuilder.Move(const ADelta: TPointF; const AAnchor: TMotionAnchor): IMotionBuilder;
begin
  Result := Move(ADelta.X, ADelta.Y, AAnchor);
end;

function TFluentMotionBuilder.Move(const ADelta: TPointF; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
begin
  Result := Move(ADelta.X, ADelta.Y, ADurationMs, AAnchor);
end;

function TFluentMotionBuilder.MoveX(const ADeltaX: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentTranslateEffect;
begin
  Eff := TFluentTranslateEffect.CreateRelative(ADeltaX, 0, EffectiveDuration(ADurationMs, 250));
  AddConfiguredEffect(Eff);
  ApplyStepAnchor(Eff, AAnchor);
  Result := Self;
end;

function TFluentMotionBuilder.MoveY(const ADeltaY: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentTranslateEffect;
begin
  Eff := TFluentTranslateEffect.CreateRelative(0, ADeltaY, EffectiveDuration(ADurationMs, 250));
  AddConfiguredEffect(Eff);
  ApplyStepAnchor(Eff, AAnchor);
  Result := Self;
end;

function TFluentMotionBuilder.MoveTo(const ATargetX, ATargetY: Single; const ADurationMs: Cardinal): IMotionBuilder;
var
  EffectiveAnchor: TMotionAnchor;
begin
  if FAnchorExplicitlySet then
    EffectiveAnchor := FCurrentAnchor
  else
    EffectiveAnchor := TMotionAnchor.TopLeft;

  Result := MoveTo(ATargetX, ATargetY, EffectiveDuration(ADurationMs, 250), EffectiveAnchor);
end;

function TFluentMotionBuilder.MoveTo(const ATargetX, ATargetY: Single; const AAnchor: TMotionAnchor): IMotionBuilder;
begin
  Result := MoveTo(ATargetX, ATargetY, EffectiveDuration(250, 250), AAnchor);
end;

function TFluentMotionBuilder.MoveTo(const ATargetX, ATargetY: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentTranslateEffect;
  Dur: Cardinal;
begin
  FCurrentAnchor := AAnchor;
  FCurrentCustomAnchorPoint := AAnchor.ToPointF(PointF(0.0, 0.0));
  FAnchorExplicitlySet := True;
  Dur := EffectiveDuration(ADurationMs, 250);
  Eff := TFluentTranslateEffect.MakeAbsolute(ATargetX, ATargetY, Dur, AAnchor);
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.MoveTo(const ATargetPoint: TPointF; const ADurationMs: Cardinal): IMotionBuilder;
begin
  Result := MoveTo(ATargetPoint.X, ATargetPoint.Y, ADurationMs);
end;

function TFluentMotionBuilder.MoveTo(const ATargetPoint: TPointF; const AAnchor: TMotionAnchor): IMotionBuilder;
begin
  Result := MoveTo(ATargetPoint.X, ATargetPoint.Y, AAnchor);
end;

function TFluentMotionBuilder.MoveTo(const ATargetPoint: TPointF; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
begin
  Result := MoveTo(ATargetPoint.X, ATargetPoint.Y, ADurationMs, AAnchor);
end;

function TFluentMotionBuilder.SnapTo(const ATargetX, ATargetY: Single; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  LTarget: TControl;
begin
  LTarget := FControl;
  Result := ThenDo(
    procedure
    var
      LNorm: TPointF;
    begin
      if Assigned(LTarget) then
      begin
        LNorm := AAnchor.ToPointF(PointF(0.0, 0.0));
        LTarget.Position.Point := PointF(
          ATargetX - (LTarget.Width * LNorm.X),
          ATargetY - (LTarget.Height * LNorm.Y)
        );
      end;
    end
  );
end;

function TFluentMotionBuilder.SnapTo(const ATargetPoint: TPointF; const AAnchor: TMotionAnchor): IMotionBuilder;
begin
  Result := SnapTo(ATargetPoint.X, ATargetPoint.Y, AAnchor);
end;

function TFluentMotionBuilder.SnapTo(const ATargetControl: TControl; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  LTarget: TControl;
begin
  LTarget := FControl;
  Result := ThenDo(
    procedure
    var
      LNorm, LAbsPt, LLocalPt: TPointF;
    begin
      if Assigned(LTarget) and Assigned(ATargetControl) then
      begin
        LNorm := AAnchor.ToPointF(PointF(0.0, 0.0));
        LAbsPt := ATargetControl.LocalToAbsolute(PointF(ATargetControl.Width * LNorm.X, ATargetControl.Height * LNorm.Y));
        if LTarget.Parent is TControl then
          LLocalPt := TControl(LTarget.Parent).AbsoluteToLocal(LAbsPt)
        else
          LLocalPt := LAbsPt;

        LTarget.Position.Point := PointF(
          LLocalPt.X - (LTarget.Width * LNorm.X),
          LLocalPt.Y - (LTarget.Height * LNorm.Y)
        );
      end;
    end
  );
end;

function TFluentMotionBuilder.Rotate(const ATargetAngleDeg: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentRotateEffect;
begin
  Eff := TFluentRotateEffect.Create(ATargetAngleDeg, EffectiveDuration(ADurationMs, 250));
  AddConfiguredEffect(Eff);
  ApplyStepAnchor(Eff, AAnchor);
  Result := Self;
end;

function TFluentMotionBuilder.RotateBy(const ADeltaAngleDeg: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentRotateEffect;
begin
  Eff := TFluentRotateEffect.MakeRelative(ADeltaAngleDeg, EffectiveDuration(ADurationMs, 250));
  AddConfiguredEffect(Eff);
  ApplyStepAnchor(Eff, AAnchor);
  Result := Self;
end;

function TFluentMotionBuilder.Fade(const ATargetOpacity: Single; const ADurationMs: Cardinal): IMotionBuilder;
var
  Eff: TFluentFadeEffect;
begin
  Eff := TFluentFadeEffect.Create(ATargetOpacity, EffectiveDuration(ADurationMs, 200));
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.Fade(const AFromOpacity, ATargetOpacity: Single; const ADurationMs: Cardinal): IMotionBuilder;
var
  Eff: TFluentFadeEffect;
begin
  Eff := TFluentFadeEffect.Create(AFromOpacity, ATargetOpacity, EffectiveDuration(ADurationMs, 200));
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.FadeIn(const ADurationMs: Cardinal): IMotionBuilder;
begin
  Result := Fade(1.0, EffectiveDuration(ADurationMs, 200));
end;

function TFluentMotionBuilder.FadeOut(const ADurationMs: Cardinal): IMotionBuilder;
begin
  Result := Fade(0.0, EffectiveDuration(ADurationMs, 200));
end;

function TFluentMotionBuilder.ColorTo(const ATargetColor: TAlphaColor; const ADurationMs: Cardinal): IMotionBuilder;
var
  Eff: TFluentColorTransitionEffect;
begin
  Eff := TFluentColorTransitionEffect.Create(ATargetColor, ADurationMs);
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.ColorTo(const AFromColor, ATargetColor: TAlphaColor; const ADurationMs: Cardinal): IMotionBuilder;
var
  Eff: TFluentColorTransitionEffect;
begin
  Eff := TFluentColorTransitionEffect.Create(AFromColor, ATargetColor, ADurationMs);
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.ColorFromTo(const AFromColor, ATargetColor: TAlphaColor; const ADurationMs: Cardinal): IMotionBuilder;
begin
  Result := ColorTo(AFromColor, ATargetColor, ADurationMs);
end;

function TFluentMotionBuilder.Tint(const ATintColor: TAlphaColor; const ADurationMs: Cardinal): IMotionBuilder;
var
  Eff: TFluentColorTransitionEffect;
begin
  Eff := TFluentColorTransitionEffect.MakeTint(ATintColor, ADurationMs);
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.Shake(const AIntensity: Single; const ADurationMs: Cardinal): IMotionBuilder;
var
  Eff: TFluentShakeEffect;
begin
  Eff := TFluentShakeEffect.Create(AIntensity, ADurationMs);
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.Pulse(const AScalePeak: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentPulseEffect;
begin
  Eff := TFluentPulseEffect.Create(AScalePeak, ADurationMs);
  AddConfiguredEffect(Eff);
  ApplyStepAnchor(Eff, AAnchor);
  Result := Self;
end;

function TFluentMotionBuilder.Bounce(const AHeight: Single; const ADurationMs: Cardinal): IMotionBuilder;
begin
  // Move up then spring down via relative translation
  Result := MoveY(-AHeight, ADurationMs div 2)
    .&Then
    .MoveY(AHeight, ADurationMs div 2)
    .WithEase(TFluentEase.OutBounce);
end;

function TFluentMotionBuilder.Wiggle(const AIntensityDeg: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentWiggleEffect;
begin
  Eff := TFluentWiggleEffect.Create(AIntensityDeg, ADurationMs);
  AddConfiguredEffect(Eff);
  ApplyStepAnchor(Eff, AAnchor);
  Result := Self;
end;

function TFluentMotionBuilder.SlideIn(const ADirection: TTransitionDirection; const ADistance: Single; const ADurationMs: Cardinal): IMotionBuilder;
var
  Eff: TFluentSlideEffect;
begin
  Eff := TFluentSlideEffect.Create(ADirection, True, ADistance, ADurationMs);
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.SlideOut(const ADirection: TTransitionDirection; const ADistance: Single; const ADurationMs: Cardinal): IMotionBuilder;
var
  Eff: TFluentSlideEffect;
begin
  Eff := TFluentSlideEffect.Create(ADirection, False, ADistance, ADurationMs);
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.PopIn(const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentPopEffect;
begin
  Eff := TFluentPopEffect.Create(True, ADurationMs);
  AddConfiguredEffect(Eff);
  ApplyStepAnchor(Eff, AAnchor);
  Result := Self;
end;

function TFluentMotionBuilder.PopOut(const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentPopEffect;
begin
  Eff := TFluentPopEffect.Create(False, ADurationMs);
  AddConfiguredEffect(Eff);
  ApplyStepAnchor(Eff, AAnchor);
  Result := Self;
end;

function TFluentMotionBuilder.ResizeTo(const ATargetWidth, ATargetHeight: Single; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor): IMotionBuilder;
var
  Eff: TFluentResizeEffect;
  EffectiveAnchor: TMotionAnchor;
  Dur: Cardinal;
begin
  if FAnchorExplicitlySet then
    EffectiveAnchor := FCurrentAnchor
  else
    EffectiveAnchor := AAnchor;

  FCurrentAnchor := EffectiveAnchor;
  FCurrentCustomAnchorPoint := EffectiveAnchor.ToPointF(PointF(0.5, 0.5));
  Dur := EffectiveDuration(ADurationMs, 250);
  Eff := TFluentResizeEffect.Create(ATargetWidth, ATargetHeight, Dur, EffectiveAnchor);
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.ResizeWidth(const ATargetWidth: Single; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor): IMotionBuilder;
var
  Eff: TFluentResizeEffect;
  EffectiveAnchor: TMotionAnchor;
  Dur: Cardinal;
begin
  if FAnchorExplicitlySet then
    EffectiveAnchor := FCurrentAnchor
  else
    EffectiveAnchor := AAnchor;

  FCurrentAnchor := EffectiveAnchor;
  FCurrentCustomAnchorPoint := EffectiveAnchor.ToPointF(PointF(0.5, 0.5));
  Dur := EffectiveDuration(ADurationMs, 250);
  Eff := TFluentResizeEffect.MakeWidth(ATargetWidth, Dur, EffectiveAnchor);
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.ResizeHeight(const ATargetHeight: Single; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor): IMotionBuilder;
var
  Eff: TFluentResizeEffect;
  EffectiveAnchor: TMotionAnchor;
  Dur: Cardinal;
begin
  if FAnchorExplicitlySet then
    EffectiveAnchor := FCurrentAnchor
  else
    EffectiveAnchor := AAnchor;

  FCurrentAnchor := EffectiveAnchor;
  FCurrentCustomAnchorPoint := EffectiveAnchor.ToPointF(PointF(0.5, 0.5));
  Dur := EffectiveDuration(ADurationMs, 250);
  Eff := TFluentResizeEffect.MakeHeight(ATargetHeight, Dur, EffectiveAnchor);
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.Wait(const AWaitMs: Cardinal): IMotionBuilder;
var
  Eff: TFluentWaitEffect;
begin
  Eff := TFluentWaitEffect.Create(AWaitMs);
  AddConfiguredEffect(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.&Then: IMotionBuilder;
begin
  // Finalize current phase and start a new phase on next effect call
  FCurrentPhase := nil;
  FDurationExplicitlySet := False;
  FCurrentDurationMs := 250;
  FAnchorExplicitlySet := False;
  Result := Self;
end;

function TFluentMotionBuilder.ThenDo(const ACallback: TMotionCallback): IMotionBuilder;
var
  Eff: TFluentActionEffect;
begin
  if Assigned(FCurrentPhase) and (FCurrentPhase.GetEffectsCount > 0) then
    &Then;

  Eff := TFluentActionEffect.Create(ACallback);
  AddConfiguredEffect(Eff);

  // Advance to a fresh phase so subsequent effects run after the callback
  Result := &Then;
end;

function TFluentMotionBuilder.OnProgress(const ACallback: TMotionProgressCallback): IMotionBuilder;
begin
  FOnProgressCallback := ACallback;
  Result := Self;
end;

function TFluentMotionBuilder.OnComplete(const ACallback: TMotionCallback): IMotionBuilder;
begin
  FOnCompleteCallback := ACallback;
  Result := Self;
end;

function TFluentMotionBuilder.Start: IMotionBuilder;
var
  Driver: TFluentMotionDriver;
  Phase: IMotionPhase;
begin
  if not Assigned(FControl) then
    Exit(Self);

  Driver := TFluentMotionDriver.GetOrCreate(FControl);
  Driver.ClearPhases;

  for Phase in FPhases do
    Driver.AddPhase(Phase);

  Driver.OnComplete := FOnCompleteCallback;
  Driver.OnProgress := FOnProgressCallback;
  Driver.SetRepeatCount(FRepeatCount);
  Driver.SetAutoreverse(FAutoreverse);
  Driver.SetSpeed(FSpeed);

  Driver.Start;
  Result := Self;
end;

function TFluentMotionBuilder.Stop: IMotionBuilder;
var
  Driver: TFluentMotionDriver;
begin
  if Assigned(FControl) then
  begin
    Driver := TFluentMotionDriver.FindDriver(FControl);
    if Assigned(Driver) then
      Driver.Stop;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.Reset: IMotionBuilder;
var
  Driver: TFluentMotionDriver;
begin
  if Assigned(FControl) then
  begin
    Driver := TFluentMotionDriver.FindDriver(FControl);
    if Assigned(Driver) then
      Driver.Reset;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.Pause: IMotionBuilder;
var
  Driver: TFluentMotionDriver;
begin
  if Assigned(FControl) then
  begin
    Driver := TFluentMotionDriver.FindDriver(FControl);
    if Assigned(Driver) then
      Driver.Pause;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.Resume: IMotionBuilder;
var
  Driver: TFluentMotionDriver;
begin
  if Assigned(FControl) then
  begin
    Driver := TFluentMotionDriver.FindDriver(FControl);
    if Assigned(Driver) then
      Driver.Resume;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.Seek(const AProgress: Single): IMotionBuilder;
var
  Driver: TFluentMotionDriver;
  Phase: IMotionPhase;
begin
  if not Assigned(FControl) then
    Exit(Self);

  Driver := TFluentMotionDriver.GetOrCreate(FControl);
  Driver.ClearPhases;
  for Phase in FPhases do
    Driver.AddPhase(Phase);

  Driver.Seek(AProgress);
  Result := Self;
end;

end.
