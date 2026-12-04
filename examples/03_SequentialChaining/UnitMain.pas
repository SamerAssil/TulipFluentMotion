unit UnitMain;

interface

uses
  System.SysUtils, System.Types, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Objects, FMX.StdCtrls,
  FMX.Controls.Presentation,
  Tulip.FluentMotion;

type
  TFormMain = class(TForm)
    HeaderPanel: TRectangle; TitleText: TText; StatusText: TText;
    BtnRun: TButton; BtnReset: TButton;
    CardRect: TRectangle; CardTitle: TText;
    procedure BtnRunClick(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
  end;

var
  FormMain: TFormMain;

implementation

{$R *.fmx}

procedure TFormMain.BtnRunClick(Sender: TObject);
begin
  BtnResetClick(nil);
  StatusText.Text := 'Status: Running sequence...';

  CardRect.Motion
    .ResizeTo(360, 150, 450)
    .ColorTo($FF2563EB, 450)
    .WithEase(TFluentEase.InOutCubic)
    .&Then
    .RotateBy(360, 550)
    .WithSpring(TFluentSpring.Bouncy)
    .&Then
    .Wait(150)
    .&Then
    .Pulse(1.12, 300)
    .&Then
    .ResizeTo(220, 110, 450)
    .ColorTo($FF334155, 450)
    .WithEase(TFluentEase.InOutCubic)
    .OnComplete(procedure
      begin
        StatusText.Text := 'Status: Sequence completed!';
      end)
    .Start;
end;

procedure TFormMain.BtnResetClick(Sender: TObject);
begin
  CardRect.StopMotion;
  CardRect.Fill.Color := $FF334155;
  CardRect.Scale.Point := PointF(1, 1);
  CardRect.SetBounds(250, 210, 220, 110);
  CardRect.RotationAngle := 0;
  StatusText.Text := 'Status: Ready';
end;

end.
