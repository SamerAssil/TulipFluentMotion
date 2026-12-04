unit UnitMain;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Objects,
  Tulip.FluentMotion;

type
  TFormMain = class(TForm)
    HeaderPanel: TRectangle; TitleText: TText; SubtitleText: TText;
    CardShake: TRectangle; LblShake: TText;
    CardPulse: TRectangle; LblPulse: TText;
    CardBounce: TRectangle; LblBounce: TText;
    CardWiggle: TRectangle; LblWiggle: TText;
    CardPopIn: TRectangle; LblPopIn: TText;
    CardSlideIn: TRectangle; LblSlideIn: TText;
    procedure CardShakeClick(Sender: TObject);
    procedure CardPulseClick(Sender: TObject);
    procedure CardBounceClick(Sender: TObject);
    procedure CardWiggleClick(Sender: TObject);
    procedure CardPopInClick(Sender: TObject);
    procedure CardSlideInClick(Sender: TObject);
  end;

var
  FormMain: TFormMain;

implementation

{$R *.fmx}

procedure TFormMain.CardShakeClick(Sender: TObject);
begin
  CardShake.Shake(10.0, 350);
end;

procedure TFormMain.CardPulseClick(Sender: TObject);
begin
  CardPulse.Pulse(1.12, 280);
end;

procedure TFormMain.CardBounceClick(Sender: TObject);
begin
  CardBounce.Bounce(18.0, 350);
end;

procedure TFormMain.CardWiggleClick(Sender: TObject);
begin
  CardWiggle.Wiggle(4.0, 400);
end;

procedure TFormMain.CardPopInClick(Sender: TObject);
begin
  CardPopIn.PopIn(350);
end;

procedure TFormMain.CardSlideInClick(Sender: TObject);
begin
  CardSlideIn.SlideIn(TTransitionDirection.FromRight, 350);
end;

end.
