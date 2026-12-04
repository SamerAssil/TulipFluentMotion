unit UnitMain;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Objects, FMX.StdCtrls,
  FMX.Controls.Presentation,
  Tulip.FluentMotion;

type
  TFormMain = class(TForm)
    HeaderPanel: TRectangle; TitleText: TText; SubtitleText: TText;
    BtnStart: TButton; BtnStop: TButton;
    Dot1: TCircle; Dot2: TCircle; Dot3: TCircle; Dot4: TCircle;
    procedure BtnStartClick(Sender: TObject);
    procedure BtnStopClick(Sender: TObject);
  end;

var
  FormMain: TFormMain;

implementation

{$R *.fmx}

procedure TFormMain.BtnStartClick(Sender: TObject);
var
  Dots: TArray<TCircle>;
  I: Integer;
begin
  BtnStopClick(nil);
  Dots := [Dot1, Dot2, Dot3, Dot4];

  for I := 0 to High(Dots) do
    Dots[I].Motion
      .Delay(I * 120)
      .MoveY(-36, 420)
      .Scale(1.25, 420)
      .WithEase(TFluentEase.InOutSine)
      .&Then
      .MoveY(36, 420)
      .Scale(1.0, 420)
      .WithEase(TFluentEase.InOutSine)
      .Wait((High(Dots) - I) * 120)
      .RepeatForever(False)
      .Start;
end;

procedure TFormMain.BtnStopClick(Sender: TObject);
var
  Dot: TCircle;
begin
  for Dot in [Dot1, Dot2, Dot3, Dot4] do
  begin
    Dot.StopMotion;
    Dot.Position.Y := 210;
    Dot.Scale.X := 1;
    Dot.Scale.Y := 1;
  end;
end;

end.
