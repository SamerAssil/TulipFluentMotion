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
    BtnStart: TButton; BtnReset: TButton;
    TrackEase: TRectangle; LblEase: TText; BoxEase: TRectangle;
    TrackSmooth: TRectangle; LblSmooth: TText; BoxSmooth: TRectangle;
    TrackSnappy: TRectangle; LblSnappy: TText; BoxSnappy: TRectangle;
    TrackBouncy: TRectangle; LblBouncy: TText; BoxBouncy: TRectangle;
    procedure BtnStartClick(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
  end;

var
  FormMain: TFormMain;

implementation

{$R *.fmx}

const
  START_X = 160.0;
  TARGET_X = 660.0;

procedure TFormMain.BtnStartClick(Sender: TObject);
begin
  BtnResetClick(nil);

  BoxEase.Motion.MoveTo(TARGET_X, 11, 700).WithEase(TFluentEase.OutQuad).Start;
  BoxSmooth.Motion.MoveTo(TARGET_X, 11, 900).WithSpring(TFluentSpring.Smooth).Start;
  BoxSnappy.Motion.MoveTo(TARGET_X, 11, 900).WithSpring(TFluentSpring.Snappy).Start;
  BoxBouncy.Motion.MoveTo(TARGET_X, 11, 900).WithSpring(TFluentSpring.Bouncy).Start;
end;

procedure TFormMain.BtnResetClick(Sender: TObject);
var
  Box: TRectangle;
begin
  for Box in [BoxEase, BoxSmooth, BoxSnappy, BoxBouncy] do
  begin
    Box.StopMotion;
    Box.Position.X := START_X;
  end;
end;

end.
