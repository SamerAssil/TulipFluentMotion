{*******************************************************************************
  TulipFluentMotion - Fluent Animation & Motion Library for Delphi FMX

  Unit:      Tulip.FluentMotion.Helper
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.Helper;

interface

uses
  System.SysUtils,
  System.Types,
  System.UITypes,
  FMX.Forms,
  FMX.Controls,
  Tulip.FluentMotion.Types,
  Tulip.FluentMotion.Interfaces,
  Tulip.FluentMotion.Builder;

type
  { Class Helper for TControl: Provides .Motion property and SwiftUI one-liners }
  TFluentMotionControlHelper = class helper for TControl
  public
    { Primary Fluent Builder Entry Point }
    function Motion: IMotionBuilder;
    procedure StopMotion;
    procedure ResetMotion;

    { Instant Micro-interaction Helpers }
    procedure Shake(const AIntensity: Single = 8.0; const ADurationMs: Cardinal = 350);
    procedure Pulse(const AScalePeak: Single = 1.12; const ADurationMs: Cardinal = 280; const AAnchor: TMotionAnchor = TMotionAnchor.Center);
    procedure Bounce(const AHeight: Single = 16.0; const ADurationMs: Cardinal = 320);
    procedure Fade(const ATargetOpacity: Single; const ADurationMs: Cardinal = 200); overload;
    procedure Fade(const AFromOpacity, ATargetOpacity: Single; const ADurationMs: Cardinal = 200); overload;
    procedure FadeIn(const ADurationMs: Cardinal = 200);
    procedure FadeOut(const ADurationMs: Cardinal = 200);

    { SwiftUI-Parity One-Liners }
    procedure ColorTo(const ATargetColor: TAlphaColor; const ADurationMs: Cardinal = 250);
    procedure Tint(const ATintColor: TAlphaColor; const ADurationMs: Cardinal = 250);

    { Transitions & Layout One-Liners }
    procedure SlideIn(const ADirection: TTransitionDirection = TTransitionDirection.FromLeft; const ADurationMs: Cardinal = 300);
    procedure SlideOut(const ADirection: TTransitionDirection = TTransitionDirection.FromRight; const ADurationMs: Cardinal = 300);
    procedure PopIn(const ADurationMs: Cardinal = 350; const AAnchor: TMotionAnchor = TMotionAnchor.Center);
    procedure PopOut(const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.Center);
    procedure Wiggle(const AIntensityDeg: Single = 2.5; const ADurationMs: Cardinal = 350; const AAnchor: TMotionAnchor = TMotionAnchor.Center);
    procedure MoveTo(const ATargetX, ATargetY: Single; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft); overload;
    procedure MoveTo(const ATargetX, ATargetY: Single; const AAnchor: TMotionAnchor); overload;
    procedure MoveTo(const ATargetPoint: TPointF; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft); overload;
    procedure MoveTo(const ATargetPoint: TPointF; const AAnchor: TMotionAnchor); overload;
    procedure SnapTo(const ATargetX, ATargetY: Single; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft); overload;
    procedure SnapTo(const ATargetPoint: TPointF; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft); overload;
    procedure SnapTo(const ATargetControl: TControl; const AAnchor: TMotionAnchor = TMotionAnchor.Center); overload;
    procedure Move(const ADeltaX, ADeltaY: Single; const ADurationMs: Cardinal = 250); overload;
    procedure Move(const ADeltaX, ADeltaY: Single; const AAnchor: TMotionAnchor); overload;
    procedure Move(const ADeltaX, ADeltaY: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor); overload;
    procedure Move(const ADelta: TPointF; const ADurationMs: Cardinal = 250); overload;
    procedure Move(const ADelta: TPointF; const AAnchor: TMotionAnchor); overload;
    procedure Move(const ADelta: TPointF; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor); overload;
    procedure ResizeTo(const ATargetWidth, ATargetHeight: Single; const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.Center);
    procedure ResizeWidth(const ATargetWidth: Single; const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.Center);
    procedure ResizeHeight(const ATargetHeight: Single; const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.Center);
    function GetAnchorPoint(const AAnchor: TMotionAnchor; const AIncludePosition: Boolean = True): TPointF; overload;
    function GetAnchorPoint(const ACustomPoint: TPointF; const AIncludePosition: Boolean = True): TPointF; overload;
    function GetAnchorPointX(const AAnchor: TMotionAnchor; const AIncludePosition: Boolean = True): Single; overload;
    function GetAnchorPointX(const ACustomPoint: TPointF; const AIncludePosition: Boolean = True): Single; overload;
    function GetAnchorPointY(const AAnchor: TMotionAnchor; const AIncludePosition: Boolean = True): Single; overload;
    function GetAnchorPointY(const ACustomPoint: TPointF; const AIncludePosition: Boolean = True): Single; overload;
  end;

implementation

uses
  FMX.Types,
  FMX.Graphics,
  FMX.Objects;

{ TFluentMotionControlHelper }

function TFluentMotionControlHelper.Motion: IMotionBuilder;
begin
  Result := TFluentMotionBuilder.Create(Self);
end;

procedure TFluentMotionControlHelper.StopMotion;
begin
  Motion.Stop;
end;

procedure TFluentMotionControlHelper.ResetMotion;
begin
  Motion.Reset;
end;

procedure TFluentMotionControlHelper.Shake(const AIntensity: Single; const ADurationMs: Cardinal);
begin
  Motion.Shake(AIntensity, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.Pulse(const AScalePeak: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor);
begin
  Motion.Pulse(AScalePeak, ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.Bounce(const AHeight: Single; const ADurationMs: Cardinal);
begin
  Motion.Bounce(AHeight, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.Fade(const ATargetOpacity: Single; const ADurationMs: Cardinal);
begin
  Motion.Fade(ATargetOpacity, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.Fade(const AFromOpacity, ATargetOpacity: Single; const ADurationMs: Cardinal);
begin
  Motion.Fade(AFromOpacity, ATargetOpacity, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.FadeIn(const ADurationMs: Cardinal);
begin
  Motion.FadeIn(ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.FadeOut(const ADurationMs: Cardinal);
begin
  Motion.FadeOut(ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.ColorTo(const ATargetColor: TAlphaColor; const ADurationMs: Cardinal);
begin
  Motion.ColorTo(ATargetColor, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.Tint(const ATintColor: TAlphaColor; const ADurationMs: Cardinal);
begin
  Motion.Tint(ATintColor, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.SlideIn(const ADirection: TTransitionDirection; const ADurationMs: Cardinal);
begin
  Motion.SlideIn(ADirection, 0, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.SlideOut(const ADirection: TTransitionDirection; const ADurationMs: Cardinal);
begin
  Motion.SlideOut(ADirection, 0, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.PopIn(const ADurationMs: Cardinal; const AAnchor: TMotionAnchor);
begin
  Motion.PopIn(ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.PopOut(const ADurationMs: Cardinal; const AAnchor: TMotionAnchor);
begin
  Motion.PopOut(ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.Wiggle(const AIntensityDeg: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor);
begin
  Motion.Wiggle(AIntensityDeg, ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.MoveTo(const ATargetX, ATargetY: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor);
begin
  Motion.MoveTo(ATargetX, ATargetY, ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.MoveTo(const ATargetX, ATargetY: Single; const AAnchor: TMotionAnchor);
begin
  Motion.MoveTo(ATargetX, ATargetY, 250, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.MoveTo(const ATargetPoint: TPointF; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor);
begin
  Motion.MoveTo(ATargetPoint, ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.MoveTo(const ATargetPoint: TPointF; const AAnchor: TMotionAnchor);
begin
  Motion.MoveTo(ATargetPoint, 250, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.SnapTo(const ATargetX, ATargetY: Single; const AAnchor: TMotionAnchor);
var
  LNorm: TPointF;
begin
  LNorm := AAnchor.ToPointF(PointF(0.0, 0.0));
  Position.Point := PointF(
    ATargetX - (Width * LNorm.X),
    ATargetY - (Height * LNorm.Y)
  );
end;

procedure TFluentMotionControlHelper.SnapTo(const ATargetPoint: TPointF; const AAnchor: TMotionAnchor);
begin
  SnapTo(ATargetPoint.X, ATargetPoint.Y, AAnchor);
end;

procedure TFluentMotionControlHelper.SnapTo(const ATargetControl: TControl; const AAnchor: TMotionAnchor);
var
  LNorm, LAbsPt, LLocalPt: TPointF;
begin
  if not Assigned(ATargetControl) then
    Exit;

  LNorm := AAnchor.ToPointF(PointF(0.0, 0.0));
  LAbsPt := ATargetControl.LocalToAbsolute(PointF(ATargetControl.Width * LNorm.X, ATargetControl.Height * LNorm.Y));
  if Parent is TControl then
    LLocalPt := TControl(Parent).AbsoluteToLocal(LAbsPt)
  else
    LLocalPt := LAbsPt;

  SnapTo(LLocalPt.X, LLocalPt.Y, AAnchor);
end;

procedure TFluentMotionControlHelper.Move(const ADeltaX, ADeltaY: Single; const ADurationMs: Cardinal);
begin
  Motion.Move(ADeltaX, ADeltaY, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.Move(const ADeltaX, ADeltaY: Single; const AAnchor: TMotionAnchor);
begin
  Motion.Move(ADeltaX, ADeltaY, 250, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.Move(const ADeltaX, ADeltaY: Single; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor);
begin
  Motion.Move(ADeltaX, ADeltaY, ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.Move(const ADelta: TPointF; const ADurationMs: Cardinal);
begin
  Motion.Move(ADelta, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.Move(const ADelta: TPointF; const AAnchor: TMotionAnchor);
begin
  Motion.Move(ADelta, 250, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.Move(const ADelta: TPointF; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor);
begin
  Motion.Move(ADelta, ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.ResizeTo(const ATargetWidth, ATargetHeight: Single; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor);
begin
  Motion.ResizeTo(ATargetWidth, ATargetHeight, ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.ResizeWidth(const ATargetWidth: Single; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor);
begin
  Motion.ResizeWidth(ATargetWidth, ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.ResizeHeight(const ATargetHeight: Single; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor);
begin
  Motion.ResizeHeight(ATargetHeight, ADurationMs, AAnchor).Start;
end;

function TFluentMotionControlHelper.GetAnchorPoint(const AAnchor: TMotionAnchor; const AIncludePosition: Boolean): TPointF;
var
  LRect: TRectF;
begin
  if AIncludePosition then
    LRect := RectF(Position.X, Position.Y, Position.X + Width, Position.Y + Height)
  else
    LRect := RectF(0.0, 0.0, Width, Height);
  Result := AAnchor.GetPoint(LRect);
end;

function TFluentMotionControlHelper.GetAnchorPoint(const ACustomPoint: TPointF; const AIncludePosition: Boolean): TPointF;
var
  LRect: TRectF;
begin
  if AIncludePosition then
    LRect := RectF(Position.X, Position.Y, Position.X + Width, Position.Y + Height)
  else
    LRect := RectF(0.0, 0.0, Width, Height);
  Result := TMotionAnchor.Custom.GetPoint(LRect, ACustomPoint);
end;

function TFluentMotionControlHelper.GetAnchorPointX(const AAnchor: TMotionAnchor; const AIncludePosition: Boolean): Single;
begin
  Result := GetAnchorPoint(AAnchor, AIncludePosition).X;
end;

function TFluentMotionControlHelper.GetAnchorPointX(const ACustomPoint: TPointF; const AIncludePosition: Boolean): Single;
begin
  Result := GetAnchorPoint(ACustomPoint, AIncludePosition).X;
end;

function TFluentMotionControlHelper.GetAnchorPointY(const AAnchor: TMotionAnchor; const AIncludePosition: Boolean): Single;
begin
  Result := GetAnchorPoint(AAnchor, AIncludePosition).Y;
end;

function TFluentMotionControlHelper.GetAnchorPointY(const ACustomPoint: TPointF; const AIncludePosition: Boolean): Single;
begin
  Result := GetAnchorPoint(ACustomPoint, AIncludePosition).Y;
end;

end.
