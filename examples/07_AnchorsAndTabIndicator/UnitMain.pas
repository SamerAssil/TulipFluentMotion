unit UnitMain;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Objects,
  Tulip.FluentMotion;

type
  TFormMain = class(TForm)
    HeaderPanel: TRectangle; TitleText: TText; SubtitleText: TText;
    TabBar: TRectangle; Tab1: TText; Tab2: TText; Tab3: TText; Tab4: TText; Indicator: TRectangle;
    BoxTopLeft: TRectangle; LblTL: TText;
    BoxCenter: TRectangle; LblC: TText;
    BoxBottomRight: TRectangle; LblBR: TText;
    procedure TabClick(Sender: TObject);
    procedure BoxTopLeftClick(Sender: TObject);
    procedure BoxCenterClick(Sender: TObject);
    procedure BoxBottomRightClick(Sender: TObject);
  end;

var
  FormMain: TFormMain;

implementation

{$R *.fmx}

procedure TFormMain.TabClick(Sender: TObject);
var
  Tab: TControl;
begin
  Tab := Sender as TControl;
  Indicator.Motion
    .MoveTo(Tab.GetAnchorPointX(TMotionAnchor.BottomCenter), Indicator.Position.Y, 260, TMotionAnchor.TopCenter)
    .WithSpring(TFluentSpring.Snappy)
    .Start;
end;

procedure TFormMain.BoxTopLeftClick(Sender: TObject);
begin
  BoxTopLeft.Motion.Anchor(TMotionAnchor.TopLeft).Scale(1.3, 280).Autoreverse(True).Start;
end;

procedure TFormMain.BoxCenterClick(Sender: TObject);
begin
  BoxCenter.Motion.Anchor(TMotionAnchor.Center).Scale(1.3, 280).Autoreverse(True).Start;
end;

procedure TFormMain.BoxBottomRightClick(Sender: TObject);
begin
  BoxBottomRight.Motion.Anchor(TMotionAnchor.BottomRight).Scale(1.3, 280).Autoreverse(True).Start;
end;

end.
