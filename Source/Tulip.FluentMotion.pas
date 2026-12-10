{*******************************************************************************
  TulipFluentMotion - Fluent Animation & Motion Library for Delphi FMX

  Unit:      Tulip.FluentMotion
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion;

interface

uses
  FMX.Forms,
  FMX.Controls,
  FMX.ListBox,
  Tulip.FluentMotion.Types,
  Tulip.FluentMotion.Interfaces,
  Tulip.FluentMotion.Phase,
  Tulip.FluentMotion.Engine,
  Tulip.FluentMotion.Driver,
  Tulip.FluentMotion.Builder,
  Tulip.FluentMotion.Helper,
  Tulip.FluentMotion.ListBox,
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

const
  TULIP_FLUENT_MOTION_VERSION       = '1.2.0';
  TULIP_FLUENT_MOTION_VERSION_MAJOR = 1;
  TULIP_FLUENT_MOTION_VERSION_MINOR = 2;
  TULIP_FLUENT_MOTION_VERSION_PATCH = 0;
  TULIP_FLUENT_MOTION_EDITION       = 'CE';

type
  { Re-export Core Types for convenient single-unit uses clause }
  TFluentEase = Tulip.FluentMotion.Types.TFluentEase;
  TFluentSpring = Tulip.FluentMotion.Types.TFluentSpring;
  TTransitionDirection = Tulip.FluentMotion.Types.TTransitionDirection;
  TMotionAnchor = Tulip.FluentMotion.Types.TMotionAnchor;
  TResizeAnchor = Tulip.FluentMotion.Types.TResizeAnchor;
  TFluentColorHelper = Tulip.FluentMotion.Types.TFluentColorHelper;

  IMotionEffect = Tulip.FluentMotion.Interfaces.IMotionEffect;
  ITransformEffect = Tulip.FluentMotion.Interfaces.ITransformEffect;
  IAnchorableEffect = Tulip.FluentMotion.Interfaces.IAnchorableEffect;
  ISkiaPaintEffect = Tulip.FluentMotion.Interfaces.ISkiaPaintEffect;
  IMotionPhase = Tulip.FluentMotion.Interfaces.IMotionPhase;
  IMotionDriver = Tulip.FluentMotion.Interfaces.IMotionDriver;
  IMotionBuilder = Tulip.FluentMotion.Interfaces.IMotionBuilder;

  TFluentMotionDriver = Tulip.FluentMotion.Driver.TFluentMotionDriver;
  TFluentMotionControlHelper = class helper(Tulip.FluentMotion.Helper.TFluentMotionControlHelper) for TControl end;
  TFluentMotionListBoxHelper = class helper(Tulip.FluentMotion.ListBox.TFluentMotionListBoxHelper) for TListBox end;
  TFluentMotionEngine = Tulip.FluentMotion.Engine.TFluentMotionEngine;

implementation

end.
