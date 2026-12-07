{*******************************************************************************
  TulipFluentMotion - Fluent Animation & Motion Library for Delphi FMX

  Unit:      Tulip.FluentMotion.ListBox
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)

  Description:
    Community Edition (CE) TListBox motion helpers:
    - Basic StaggerIn / StaggerOut (Fade + Slide with staggered delay)
    - Item micro-interactions: PulseItem, ShakeItem, HighlightItem
*******************************************************************************}
unit Tulip.FluentMotion.ListBox;

interface

uses
  System.SysUtils,
  System.UITypes,
  FMX.Types,
  FMX.Controls,
  FMX.Objects,
  FMX.Graphics,
  FMX.ListBox,
  Tulip.FluentMotion.Types,
  Tulip.FluentMotion.Interfaces,
  Tulip.FluentMotion.Driver,
  Tulip.FluentMotion.Helper;

type
  { Class Helper for TListBox (inherits TFluentMotionControlHelper so TControl.Motion remains accessible) }
  TFluentMotionListBoxHelper = class helper(TFluentMotionControlHelper) for TListBox
  public
    { Basic Staggered Entrance & Exit }
    procedure StaggerIn(const ADirection: TTransitionDirection = TTransitionDirection.FromBottom;
      const ADelayStepMs: Cardinal = 45; const ADurationMs: Cardinal = 300;
      const AOffset: Single = 0.0);
    procedure StaggerOut(const ADirection: TTransitionDirection = TTransitionDirection.FromBottom;
      const ADelayStepMs: Cardinal = 35; const ADurationMs: Cardinal = 250;
      const AOffset: Single = 0.0; const AOnComplete: TProc = nil);

    { Item Alert & Feedback Shortcuts }
    procedure PulseItem(const AIndex: Integer; const AScalePeak: Single = 1.08;
      const ADurationMs: Cardinal = 260); overload;
    procedure PulseItem(const AItem: TListBoxItem; const AScalePeak: Single = 1.08;
      const ADurationMs: Cardinal = 260); overload;

    procedure ShakeItem(const AIndex: Integer; const AIntensity: Single = 8.0;
      const ADurationMs: Cardinal = 350); overload;
    procedure ShakeItem(const AItem: TListBoxItem; const AIntensity: Single = 8.0;
      const ADurationMs: Cardinal = 350); overload;

    procedure HighlightItem(const AIndex: Integer; const AHighlightColor: TAlphaColor = $40007ACC;
      const ADurationMs: Cardinal = 450); overload;
    procedure HighlightItem(const AItem: TListBoxItem; const AHighlightColor: TAlphaColor = $40007ACC;
      const ADurationMs: Cardinal = 450); overload;
  end;

implementation

type
  TControlAccess = class(TControl);
  TFluentHighlightOverlay = class(TRectangle);

function ScaleSpringToDuration(const ASpring: TFluentSpring; const ADurationMs: Cardinal): TFluentSpring;
var
  LResponseSec: Single;
begin
  LResponseSec := ADurationMs / 1000.0;
  if LResponseSec < 0.05 then
    LResponseSec := 0.05;
  Result := TFluentSpring.Create(LResponseSec, ASpring.DampingFraction, ASpring.Mass);
end;

procedure SlideListBoxItem(const AItem: TListBoxItem; const AIsSlideIn: Boolean;
  const ADirection: TTransitionDirection; const AOffset: Single;
  const ADelayMs, ADurationMs: Cardinal; const AUseSpring: Boolean;
  const ASpring: TFluentSpring; const AEase: TFluentEase;
  const AOnComplete: TProc = nil);
var
  I: Integer;
  LChild: TControl;
  LBuilder: IMotionBuilder;
  LHasChildren: Boolean;
begin
  if AItem = nil then
    Exit;

  AItem.StopMotion;
  if AIsSlideIn then
  begin
    AItem.Visible := True;
    AItem.Opacity := 0.0;
  end;

  { Ensure style root exists so TListBoxItem's visual content can be translated }
  AItem.ApplyStyleLookup;

  LHasChildren := False;
  for I := 0 to AItem.ControlsCount - 1 do
  begin
    LChild := AItem.Controls[I];
    if (LChild <> nil) and not (LChild is TFluentMotionDriver) and not (LChild is TFluentHighlightOverlay) then
    begin
      LHasChildren := True;
      LChild.StopMotion;
      LBuilder := LChild.Motion.Delay(ADelayMs);
      if AIsSlideIn then
        LBuilder.SlideIn(ADirection, AOffset, ADurationMs)
      else
        LBuilder.SlideOut(ADirection, AOffset, ADurationMs);

      if AUseSpring then
        LBuilder.PhaseSpring(ASpring)
      else
        LBuilder.PhaseEase(AEase);

      LBuilder.Start;
    end;
  end;

  { Animate the item's own Opacity (and fire OnComplete) }
  LBuilder := AItem.Motion.Delay(ADelayMs);
  if AIsSlideIn then
    LBuilder.FadeIn(ADurationMs)
  else
  begin
    LBuilder.FadeOut(ADurationMs);
    if not LHasChildren then
      LBuilder.SlideOut(ADirection, AOffset, ADurationMs);
  end;

  if AUseSpring then
    LBuilder.PhaseSpring(ASpring)
  else
    LBuilder.PhaseEase(AEase);

  if Assigned(AOnComplete) then
    LBuilder.OnComplete(AOnComplete);

  LBuilder.Start;
end;

{ TFluentMotionListBoxHelper }

procedure TFluentMotionListBoxHelper.StaggerIn(const ADirection: TTransitionDirection;
  const ADelayStepMs, ADurationMs: Cardinal; const AOffset: Single);
var
  I: Integer;
  LItem: TListBoxItem;
  LEffectiveOffset: Single;
begin
  if Count = 0 then
    Exit;

  LEffectiveOffset := AOffset;
  if LEffectiveOffset <= 0.001 then
  begin
    if ADirection in [TTransitionDirection.FromLeft, TTransitionDirection.FromRight] then
      LEffectiveOffset := 120.0
    else
      LEffectiveOffset := 45.0;
  end;

  { Ensure all items are visible and aligned before capturing target positions }
  for I := 0 to Count - 1 do
  begin
    LItem := ItemByIndex(I);
    if LItem <> nil then
    begin
      LItem.StopMotion;
      LItem.Visible := True;
    end;
  end;

  Realign;

  for I := 0 to Count - 1 do
  begin
    LItem := ItemByIndex(I);
    if LItem = nil then
      Continue;

    SlideListBoxItem(LItem, True, ADirection, LEffectiveOffset,
      Cardinal(I) * ADelayStepMs, ADurationMs, True,
      ScaleSpringToDuration(TFluentSpring.Snappy, ADurationMs), TFluentEase.OutCubic);
  end;
end;

procedure TFluentMotionListBoxHelper.StaggerOut(const ADirection: TTransitionDirection;
  const ADelayStepMs, ADurationMs: Cardinal; const AOffset: Single; const AOnComplete: TProc);
var
  I: Integer;
  LLastValidIndex: Integer;
  LItem: TListBoxItem;
  LEffectiveOffset: Single;
begin
  LEffectiveOffset := AOffset;
  if LEffectiveOffset <= 0.001 then
  begin
    if ADirection in [TTransitionDirection.FromLeft, TTransitionDirection.FromRight] then
      LEffectiveOffset := 120.0
    else
      LEffectiveOffset := 45.0;
  end;

  LLastValidIndex := -1;
  for I := Count - 1 downto 0 do
  begin
    if ItemByIndex(I) <> nil then
    begin
      LLastValidIndex := I;
      Break;
    end;
  end;

  if LLastValidIndex < 0 then
  begin
    if Assigned(AOnComplete) then
      AOnComplete();
    Exit;
  end;

  for I := 0 to LLastValidIndex do
  begin
    LItem := ItemByIndex(I);
    if LItem = nil then
      Continue;

    if (I = LLastValidIndex) and Assigned(AOnComplete) then
      SlideListBoxItem(LItem, False, ADirection, LEffectiveOffset,
        Cardinal(I) * ADelayStepMs, ADurationMs, False, TFluentSpring.Snappy, TFluentEase.InQuad, AOnComplete)
    else
      SlideListBoxItem(LItem, False, ADirection, LEffectiveOffset,
        Cardinal(I) * ADelayStepMs, ADurationMs, False, TFluentSpring.Snappy, TFluentEase.InQuad);
  end;
end;

procedure TFluentMotionListBoxHelper.PulseItem(const AIndex: Integer;
  const AScalePeak: Single; const ADurationMs: Cardinal);
begin
  if (AIndex >= 0) and (AIndex < Count) then
    PulseItem(ItemByIndex(AIndex), AScalePeak, ADurationMs);
end;

procedure TFluentMotionListBoxHelper.PulseItem(const AItem: TListBoxItem;
  const AScalePeak: Single; const ADurationMs: Cardinal);
begin
  if AItem <> nil then
    AItem.Pulse(AScalePeak, ADurationMs, TMotionAnchor.Center);
end;

procedure TFluentMotionListBoxHelper.ShakeItem(const AIndex: Integer;
  const AIntensity: Single; const ADurationMs: Cardinal);
begin
  if (AIndex >= 0) and (AIndex < Count) then
    ShakeItem(ItemByIndex(AIndex), AIntensity, ADurationMs);
end;

procedure TFluentMotionListBoxHelper.ShakeItem(const AItem: TListBoxItem;
  const AIntensity: Single; const ADurationMs: Cardinal);
begin
  if AItem <> nil then
    AItem.Shake(AIntensity, ADurationMs);
end;

procedure TFluentMotionListBoxHelper.HighlightItem(const AIndex: Integer;
  const AHighlightColor: TAlphaColor; const ADurationMs: Cardinal);
begin
  if (AIndex >= 0) and (AIndex < Count) then
    HighlightItem(ItemByIndex(AIndex), AHighlightColor, ADurationMs);
end;

procedure TFluentMotionListBoxHelper.HighlightItem(const AItem: TListBoxItem;
  const AHighlightColor: TAlphaColor; const ADurationMs: Cardinal);
var
  LHalfDuration: Cardinal;
  LOverlay: TFluentHighlightOverlay;
begin
  if AItem = nil then
    Exit;

  LHalfDuration := ADurationMs div 2;
  if LHalfDuration < 16 then
    LHalfDuration := 16;

  LOverlay := TFluentHighlightOverlay.Create(AItem);
  LOverlay.Stored := False;
  LOverlay.HitTest := False;
  LOverlay.Align := TAlignLayout.Contents;
  LOverlay.Stroke.Kind := TBrushKind.None;
  LOverlay.Fill.Kind := TBrushKind.Solid;
  LOverlay.Fill.Color := AHighlightColor;
  LOverlay.Opacity := 0.0;
  LOverlay.Parent := AItem;
  LOverlay.BringToFront;

  LOverlay.Motion
    .Fade(0.0, 1.0, LHalfDuration)
    .WithEase(TFluentEase.OutQuad)
    .&Then
    .Fade(1.0, 0.0, LHalfDuration)
    .WithEase(TFluentEase.InQuad)
    .OnComplete(procedure
      begin
        System.Classes.TThread.Queue(nil, procedure
          begin
            if Assigned(LOverlay) then
              LOverlay.Free;
          end);
      end)
    .Start;
end;

end.
