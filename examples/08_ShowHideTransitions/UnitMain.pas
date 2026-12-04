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
    NotificationCard: TRectangle; CardTitle: TText; CardBody: TText;
    FooterPanel: TRectangle;
    BtnFadeIn: TButton; BtnFadeOut: TButton;
    BtnPopIn: TButton; BtnPopOut: TButton;
    BtnSlideIn: TButton; BtnSlideOut: TButton;
    BtnBlue: TButton; BtnGreen: TButton;
    procedure BtnFadeInClick(Sender: TObject);
    procedure BtnFadeOutClick(Sender: TObject);
    procedure BtnPopInClick(Sender: TObject);
    procedure BtnPopOutClick(Sender: TObject);
    procedure BtnSlideInClick(Sender: TObject);
    procedure BtnSlideOutClick(Sender: TObject);
    procedure BtnBlueClick(Sender: TObject);
    procedure BtnGreenClick(Sender: TObject);
  end;

var
  FormMain: TFormMain;

implementation

{$R *.fmx}

procedure TFormMain.BtnFadeInClick(Sender: TObject);
begin
  NotificationCard.FadeIn(300);
end;

procedure TFormMain.BtnFadeOutClick(Sender: TObject);
begin
  NotificationCard.FadeOut(300);
end;

procedure TFormMain.BtnPopInClick(Sender: TObject);
begin
  NotificationCard.PopIn(350);
end;

procedure TFormMain.BtnPopOutClick(Sender: TObject);
begin
  NotificationCard.PopOut(250);
end;

procedure TFormMain.BtnSlideInClick(Sender: TObject);
begin
  NotificationCard.SlideIn(TTransitionDirection.FromLeft, 320);
end;

procedure TFormMain.BtnSlideOutClick(Sender: TObject);
begin
  NotificationCard.SlideOut(TTransitionDirection.FromRight, 320);
end;

procedure TFormMain.BtnBlueClick(Sender: TObject);
begin
  NotificationCard.ColorTo($FF2563EB, 500);
end;

procedure TFormMain.BtnGreenClick(Sender: TObject);
begin
  NotificationCard.ColorTo($FF059669, 500);
end;

end.
