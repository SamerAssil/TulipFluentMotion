{*******************************************************************************
  TulipFluentMotion - Fluent Animation & Motion Library for Delphi FMX

  Unit:      Tulip.FluentMotion.Engine
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.Engine;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  System.Diagnostics,
  System.SyncObjs,
  FMX.Types,
  FMX.Platform,
  {$IFDEF ANDROID}
  Androidapi.JNIBridge,
  Androidapi.JNI.GraphicsContentViewText,
  {$ENDIF}
  {$IFDEF IOS}
  System.TypInfo,
  Macapi.ObjectiveC,
  Macapi.ObjCRuntime,
  iOSapi.Foundation,
  iOSapi.QuartzCore,
  {$ENDIF}
  Tulip.FluentMotion.Interfaces;

type
  {$IFDEF MSWINDOWS}
  TFluentMotionEngine = class;

  { Lightweight background VSync waiter using DwmFlush (0% CPU when idle) }
  TFluentWinVSyncThread = class(TThread)
  private
    FEngine: TFluentMotionEngine;
    FWakeEvent: TEvent;
    FActive: Integer;
  protected
    procedure Execute; override;
  public
    constructor Create(const AEngine: TFluentMotionEngine);
    destructor Destroy; override;
    procedure SetActive(const AEnabled: Boolean);
    procedure SignalStop;
  end;
  {$ENDIF}

  {$IFDEF ANDROID}
  TFluentMotionEngine = class;

  TFluentChoreographerCallback = class(TJavaLocal, JChoreographer_FrameCallback)
  private
    FEngine: TFluentMotionEngine;
  public
    constructor Create(const AEngine: TFluentMotionEngine);
    procedure doFrame(frameTimeNanos: Int64); cdecl;
  end;
  {$ENDIF}

  {$IFDEF IOS}
  TFluentMotionEngine = class;

  IFluentDisplayLinkTarget = interface(NSObject)
    ['{7B4F6B1E-2C9A-4A5E-9F63-8C41D92B6E10}']
    procedure onDisplayLink(Sender: Pointer); cdecl;
  end;

  TFluentDisplayLinkTarget = class(TOCLocal)
  private
    FEngine: TFluentMotionEngine;
  protected
    function GetObjectiveCClass: PTypeInfo; override;
  public
    constructor Create(const AEngine: TFluentMotionEngine);
    procedure onDisplayLink(Sender: Pointer); cdecl;
  end;
  {$ENDIF}

  { Central Animation Ticker Singleton (VSync Heartbeat Engine) - Hardened for Mobile & Desktop }
  TFluentMotionEngine = class
  private
    class var FInstance: TFluentMotionEngine;
    class var FIsTerminated: Boolean;
  private
    FActiveDrivers: TList<IMotionDriver>;
    FTickSnapshot: TArray<IMotionDriver>;
    FTimer: TTimer;
    FStopwatch: TStopwatch;
    FTimeScale: Single;
    FIsRunning: Boolean;
    FIsDestroying: Boolean;
    FIsPausedByAppLifecycle: Boolean;
    FUseVSync: Boolean;
    FVSyncAvailable: Boolean;
    {$IFDEF MSWINDOWS}
    FVSyncThread: TFluentWinVSyncThread;
    FPendingVSyncTick: Integer;
    procedure DispatchWinVSyncTick;
    procedure HandleWinVSyncFailed;
    {$ENDIF}
    {$IFDEF ANDROID}
    FChoreographerCallback: JChoreographer_FrameCallback;
    FChoreographerPosted: Boolean;
    procedure HandleAndroidFrame;
    {$ENDIF}
    {$IFDEF IOS}
    FDisplayLinkTarget: TFluentDisplayLinkTarget;
    FDisplayLink: CADisplayLink;
    procedure HandleIOSFrame;
    {$ENDIF}
    function GetActiveCount: Integer;
    procedure SetUseVSync(const AValue: Boolean);
    procedure InitVSync;
    procedure ReleaseVSync;
    procedure StartTicker;
    procedure StopTicker;
    procedure TickFromClock;
    procedure OnTimerTick(Sender: TObject);
    procedure CheckTimerState;
    function HandleApplicationEvents(AEvent: TApplicationEvent; AContext: TObject): Boolean;
    procedure SetupLifecycleHooks;
  public
    constructor Create;
    destructor Destroy; override;

    class function Instance: TFluentMotionEngine; static;
    class procedure ReleaseInstance; static;

    procedure RegisterDriver(const ADriver: IMotionDriver);
    procedure UnregisterDriver(const ADriver: IMotionDriver);

    { Headless / Test-driven manual ticking }
    procedure ManualTick(const ADeltaTimeSec: Single);

    procedure PauseAll;
    procedure ResumeAll;

    property TimeScale: Single read FTimeScale write FTimeScale;
    property UseVSync: Boolean read FUseVSync write SetUseVSync;
    property VSyncAvailable: Boolean read FVSyncAvailable;
    property ActiveCount: Integer read GetActiveCount;
    property IsRunning: Boolean read FIsRunning;
  end;

implementation

{$IFDEF MSWINDOWS}
uses
  Winapi.Windows,
  Winapi.Dwmapi;
{$ENDIF}

{$IFDEF MSWINDOWS}
{ TFluentWinVSyncThread }

constructor TFluentWinVSyncThread.Create(const AEngine: TFluentMotionEngine);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FEngine := AEngine;
  FWakeEvent := TEvent.Create(nil, True, False, '');
  FActive := 0;
  Priority := tpHigher;
  Start;
end;

destructor TFluentWinVSyncThread.Destroy;
begin
  SignalStop;
  WaitFor;
  FreeAndNil(FWakeEvent);
  inherited Destroy;
end;

procedure TFluentWinVSyncThread.SetActive(const AEnabled: Boolean);
begin
  if AEnabled then
  begin
    TInterlocked.Exchange(FActive, 1);
    if Assigned(FWakeEvent) then
      FWakeEvent.SetEvent;
  end
  else
  begin
    TInterlocked.Exchange(FActive, 0);
    if Assigned(FWakeEvent) then
      FWakeEvent.ResetEvent;
  end;
end;

procedure TFluentWinVSyncThread.SignalStop;
begin
  TInterlocked.Exchange(FActive, 0);
  Terminate;
  if Assigned(FWakeEvent) then
    FWakeEvent.SetEvent;
end;

procedure TFluentWinVSyncThread.Execute;
var
  HR: HResult;
begin
  while not Terminated do
  begin
    if TInterlocked.CompareExchange(FActive, 0, 0) = 0 then
    begin
      if Assigned(FWakeEvent) then
        FWakeEvent.WaitFor(INFINITE);
      if Terminated then
        Break;
      if TInterlocked.CompareExchange(FActive, 0, 0) = 0 then
        Continue;
    end;

    try
      HR := DwmFlush;
    except
      HR := E_FAIL;
    end;

    if Terminated then
      Break;

    if HR <> S_OK then
    begin
      // DWM unavailable (e.g. disabled composition / RDP) -> fall back to TTimer safely
      TInterlocked.Exchange(FActive, 0);
      if Assigned(FWakeEvent) then
        FWakeEvent.ResetEvent;
      if Assigned(FEngine) and (not FEngine.FIsDestroying) then
        TThread.ForceQueue(nil, FEngine.HandleWinVSyncFailed);
      Continue;
    end;

    if (TInterlocked.CompareExchange(FActive, 0, 0) = 1) and
       Assigned(FEngine) and (not FEngine.FIsDestroying) then
    begin
      // Coalesce ticks: only enqueue if previous VSync tick has been consumed
      if TInterlocked.CompareExchange(FEngine.FPendingVSyncTick, 1, 0) = 0 then
        TThread.ForceQueue(nil, FEngine.DispatchWinVSyncTick);
    end;
  end;
end;
{$ENDIF}

{$IFDEF ANDROID}
{ TFluentChoreographerCallback }

constructor TFluentChoreographerCallback.Create(const AEngine: TFluentMotionEngine);
begin
  inherited Create;
  FEngine := AEngine;
end;

procedure TFluentChoreographerCallback.doFrame(frameTimeNanos: Int64);
begin
  if Assigned(FEngine) then
    FEngine.HandleAndroidFrame;
end;
{$ENDIF}

{$IFDEF IOS}
{ TFluentDisplayLinkTarget }

constructor TFluentDisplayLinkTarget.Create(const AEngine: TFluentMotionEngine);
begin
  inherited Create;
  FEngine := AEngine;
end;

function TFluentDisplayLinkTarget.GetObjectiveCClass: PTypeInfo;
begin
  Result := TypeInfo(IFluentDisplayLinkTarget);
end;

procedure TFluentDisplayLinkTarget.onDisplayLink(Sender: Pointer);
begin
  if Assigned(FEngine) then
    FEngine.HandleIOSFrame;
end;
{$ENDIF}

{ TFluentMotionEngine }

constructor TFluentMotionEngine.Create;
begin
  inherited Create;
  FActiveDrivers := TList<IMotionDriver>.Create;
  FTimeScale := 1.0;
  FIsRunning := False;
  FIsDestroying := False;
  FIsPausedByAppLifecycle := False;
  FUseVSync := True;
  FVSyncAvailable := False;

  FTimer := TTimer.Create(nil);
  FTimer.Interval := 16; // Fallback ~60 FPS target
  FTimer.Enabled := False;
  FTimer.OnTimer := OnTimerTick;

  FStopwatch := TStopwatch.Create;
  InitVSync;
  SetupLifecycleHooks;
end;

destructor TFluentMotionEngine.Destroy;
begin
  FIsDestroying := True;
  FIsRunning := False;
  StopTicker;
  ReleaseVSync;

  if Assigned(FTimer) then
  begin
    FTimer.Enabled := False;
    FreeAndNil(FTimer);
  end;
  FTickSnapshot := nil;
  FreeAndNil(FActiveDrivers);
  inherited Destroy;
end;

procedure TFluentMotionEngine.InitVSync;
{$IFDEF MSWINDOWS}
var
  DwmEnabled: BOOL;
{$ENDIF}
begin
  FVSyncAvailable := False;
  {$IFDEF MSWINDOWS}
  FPendingVSyncTick := 0;
  try
    DwmEnabled := False;
    if (DwmIsCompositionEnabled(DwmEnabled) = S_OK) and DwmEnabled then
    begin
      FVSyncThread := TFluentWinVSyncThread.Create(Self);
      FVSyncAvailable := True;
    end;
  except
    FVSyncAvailable := False;
    FreeAndNil(FVSyncThread);
  end;
  {$ENDIF}
  {$IFDEF ANDROID}
  try
    FChoreographerCallback := TFluentChoreographerCallback.Create(Self);
    FChoreographerPosted := False;
    FVSyncAvailable := True;
  except
    FChoreographerCallback := nil;
    FVSyncAvailable := False;
  end;
  {$ENDIF}
  {$IFDEF IOS}
  try
    FDisplayLinkTarget := TFluentDisplayLinkTarget.Create(Self);
    FDisplayLink := TCADisplayLink.OCClass.displayLinkWithTarget(
      FDisplayLinkTarget.GetObjectID, sel_getUid('onDisplayLink:'));
    if Assigned(FDisplayLink) then
    begin
      FDisplayLink.setPaused(True);
      FDisplayLink.addToRunLoop(
        TNSRunLoop.Wrap(TNSRunLoop.OCClass.mainRunLoop), NSRunLoopCommonModes);
      FVSyncAvailable := True;
    end;
  except
    FVSyncAvailable := False;
  end;
  {$ENDIF}
end;

procedure TFluentMotionEngine.ReleaseVSync;
begin
  {$IFDEF MSWINDOWS}
  if Assigned(FVSyncThread) then
  begin
    FVSyncThread.SignalStop;
    FreeAndNil(FVSyncThread);
  end;
  TThread.RemoveQueuedEvents(nil, DispatchWinVSyncTick);
  TThread.RemoveQueuedEvents(nil, HandleWinVSyncFailed);
  TInterlocked.Exchange(FPendingVSyncTick, 0);
  {$ENDIF}
  {$IFDEF ANDROID}
  if FChoreographerPosted and Assigned(FChoreographerCallback) then
  begin
    try
      TJChoreographer.JavaClass.getInstance.removeFrameCallback(FChoreographerCallback);
    except
    end;
    FChoreographerPosted := False;
  end;
  FChoreographerCallback := nil;
  {$ENDIF}
  {$IFDEF IOS}
  if Assigned(FDisplayLink) then
  begin
    FDisplayLink.setPaused(True);
    FDisplayLink.invalidate;
    FDisplayLink := nil;
  end;
  FreeAndNil(FDisplayLinkTarget);
  {$ENDIF}
  FVSyncAvailable := False;
end;

procedure TFluentMotionEngine.SetUseVSync(const AValue: Boolean);
var
  WasRunning: Boolean;
begin
  if FUseVSync = AValue then
    Exit;

  WasRunning := FIsRunning;
  if WasRunning then
    StopTicker;

  FUseVSync := AValue;

  if WasRunning then
    CheckTimerState;
end;

procedure TFluentMotionEngine.StartTicker;
begin
  if FIsDestroying then
    Exit;

  FStopwatch.Reset;
  FStopwatch.Start;
  FIsRunning := True;

  if FUseVSync and FVSyncAvailable then
  begin
    if Assigned(FTimer) then
      FTimer.Enabled := False;
    {$IFDEF MSWINDOWS}
    TInterlocked.Exchange(FPendingVSyncTick, 0);
    if Assigned(FVSyncThread) then
      FVSyncThread.SetActive(True);
    {$ENDIF}
    {$IFDEF ANDROID}
    if (not FChoreographerPosted) and Assigned(FChoreographerCallback) then
    begin
      FChoreographerPosted := True;
      TJChoreographer.JavaClass.getInstance.postFrameCallback(FChoreographerCallback);
    end;
    {$ENDIF}
    {$IFDEF IOS}
    if Assigned(FDisplayLink) then
      FDisplayLink.setPaused(False);
    {$ENDIF}
  end
  else if Assigned(FTimer) then
    FTimer.Enabled := True;
end;

procedure TFluentMotionEngine.StopTicker;
begin
  FIsRunning := False;
  FStopwatch.Stop;

  if Assigned(FTimer) then
    FTimer.Enabled := False;

  {$IFDEF MSWINDOWS}
  if Assigned(FVSyncThread) then
    FVSyncThread.SetActive(False);
  TInterlocked.Exchange(FPendingVSyncTick, 0);
  {$ENDIF}
  {$IFDEF ANDROID}
  if FChoreographerPosted and Assigned(FChoreographerCallback) then
  begin
    try
      TJChoreographer.JavaClass.getInstance.removeFrameCallback(FChoreographerCallback);
    except
    end;
    FChoreographerPosted := False;
  end;
  {$ENDIF}
  {$IFDEF IOS}
  if Assigned(FDisplayLink) then
    FDisplayLink.setPaused(True);
  {$ENDIF}
end;

{$IFDEF MSWINDOWS}
procedure TFluentMotionEngine.DispatchWinVSyncTick;
begin
  TInterlocked.Exchange(FPendingVSyncTick, 0);
  if FIsDestroying or (not FIsRunning) or FIsPausedByAppLifecycle then
    Exit;
  TickFromClock;
end;

procedure TFluentMotionEngine.HandleWinVSyncFailed;
begin
  if FIsDestroying then
    Exit;
  FVSyncAvailable := False;
  if FIsRunning and (not FIsPausedByAppLifecycle) and Assigned(FTimer) then
    FTimer.Enabled := True;
end;
{$ENDIF}

{$IFDEF ANDROID}
procedure TFluentMotionEngine.HandleAndroidFrame;
begin
  FChoreographerPosted := False;
  if FIsDestroying or (not FIsRunning) or FIsPausedByAppLifecycle then
    Exit;

  TickFromClock;

  if (not FIsDestroying) and FIsRunning and (not FIsPausedByAppLifecycle) and
     FUseVSync and FVSyncAvailable and Assigned(FChoreographerCallback) then
  begin
    FChoreographerPosted := True;
    TJChoreographer.JavaClass.getInstance.postFrameCallback(FChoreographerCallback);
  end;
end;
{$ENDIF}

{$IFDEF IOS}
procedure TFluentMotionEngine.HandleIOSFrame;
begin
  if FIsDestroying or (not FIsRunning) or FIsPausedByAppLifecycle then
    Exit;
  TickFromClock;
end;
{$ENDIF}

procedure TFluentMotionEngine.SetupLifecycleHooks;
var
  AppEventService: IFMXApplicationEventService;
begin
  if TPlatformServices.Current.SupportsPlatformService(IFMXApplicationEventService, AppEventService) then
    AppEventService.SetApplicationEventHandler(HandleApplicationEvents);
end;

function TFluentMotionEngine.HandleApplicationEvents(AEvent: TApplicationEvent; AContext: TObject): Boolean;
begin
  Result := False;
  case AEvent of
    TApplicationEvent.EnteredBackground,
    TApplicationEvent.WillBecomeInactive:
      begin
        // Suspend ticking on mobile to avoid background battery/GPU violations
        if FIsRunning then
        begin
          StopTicker;
          FIsPausedByAppLifecycle := True;
        end;
      end;
    TApplicationEvent.BecameActive,
    TApplicationEvent.WillBecomeForeground:
      begin
        if FIsPausedByAppLifecycle then
        begin
          FIsPausedByAppLifecycle := False;
          CheckTimerState;
        end;
      end;
  end;
end;

class function TFluentMotionEngine.Instance: TFluentMotionEngine;
begin
  if FIsTerminated then
    Exit(nil);

  if FInstance = nil then
    FInstance := TFluentMotionEngine.Create;
  Result := FInstance;
end;

class procedure TFluentMotionEngine.ReleaseInstance;
begin
  FIsTerminated := True;
  FreeAndNil(FInstance);
end;

procedure TFluentMotionEngine.CheckTimerState;
begin
  if FIsDestroying or FIsPausedByAppLifecycle then
    Exit;

  if Assigned(FActiveDrivers) and (FActiveDrivers.Count > 0) then
  begin
    if not FIsRunning then
      StartTicker;
  end
  else
  begin
    if FIsRunning then
      StopTicker;
  end;
end;

function TFluentMotionEngine.GetActiveCount: Integer;
begin
  if Assigned(FActiveDrivers) then
    Result := FActiveDrivers.Count
  else
    Result := 0;
end;

procedure TFluentMotionEngine.RegisterDriver(const ADriver: IMotionDriver);
begin
  if Assigned(ADriver) and Assigned(FActiveDrivers) and (not FActiveDrivers.Contains(ADriver)) then
  begin
    FActiveDrivers.Add(ADriver);
    CheckTimerState;
  end;
end;

procedure TFluentMotionEngine.UnregisterDriver(const ADriver: IMotionDriver);
begin
  if Assigned(ADriver) and Assigned(FActiveDrivers) then
  begin
    FActiveDrivers.Remove(ADriver);
    CheckTimerState;
  end;
end;

procedure TFluentMotionEngine.TickFromClock;
var
  DeltaSec: Double;
begin
  DeltaSec := FStopwatch.Elapsed.TotalSeconds;
  FStopwatch.Reset;
  FStopwatch.Start;

  // Protect against extreme spikes (e.g. cold-start frame, background wakeups, debugger breaks)
  if (DeltaSec > 0.05) or (DeltaSec <= 0.0) then
    DeltaSec := 0.016
  else if DeltaSec > 0.033 then
    DeltaSec := 0.033;

  ManualTick(DeltaSec * FTimeScale);
end;

procedure TFluentMotionEngine.OnTimerTick(Sender: TObject);
begin
  if FIsDestroying or (not FIsRunning) then
    Exit;
  TickFromClock;
end;

procedure TFluentMotionEngine.ManualTick(const ADeltaTimeSec: Single);
var
  Driver: IMotionDriver;
  I, SnapshotCount: Integer;
begin
  if (FActiveDrivers = nil) or (FActiveDrivers.Count = 0) then
    Exit;

  // Zero-allocation reusable snapshot buffer
  SnapshotCount := FActiveDrivers.Count;
  if Length(FTickSnapshot) < SnapshotCount then
    SetLength(FTickSnapshot, SnapshotCount);

  for I := 0 to SnapshotCount - 1 do
    FTickSnapshot[I] := FActiveDrivers[I];

  try
    for I := 0 to SnapshotCount - 1 do
    begin
      Driver := FTickSnapshot[I];
      // Re-verify existence in FActiveDrivers in case a previous driver's tick destroyed peer controls
      if Assigned(Driver) and Assigned(FActiveDrivers) and Driver.IsRunning and FActiveDrivers.Contains(Driver) then
      begin
        try
          Driver.Tick(ADeltaTimeSec);
        except
          // Prevent ticker freeze; isolate failing driver
          on E: Exception do
            UnregisterDriver(Driver);
        end;
      end;
    end;
  finally
    // Clear references so stopped/freed drivers are never retained
    for I := 0 to SnapshotCount - 1 do
      FTickSnapshot[I] := nil;
  end;

  CheckTimerState;
end;

procedure TFluentMotionEngine.PauseAll;
begin
  StopTicker;
end;

procedure TFluentMotionEngine.ResumeAll;
begin
  CheckTimerState;
end;

initialization

finalization
  TFluentMotionEngine.ReleaseInstance;

end.
