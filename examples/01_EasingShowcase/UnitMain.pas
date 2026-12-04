unit UnitMain;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Objects, FMX.StdCtrls,
  FMX.Controls.Presentation,
  Tulip.FluentMotion;

type
  TFormMain = class(TForm)
    HeaderPanel: TRectangle;
    TitleText: TText;
    SubtitleText: TText;
    BtnStart: TButton;
    BtnReset: TButton;
    Track1: TRectangle; Lbl1: TText; Box1: TRectangle;
    Track2: TRectangle; Lbl2: TText; Box2: TRectangle;
    Track3: TRectangle; Lbl3: TText; Box3: TRectangle;
    Track4: TRectangle; Lbl4: TText; Box4: TRectangle;
    Track5: TRectangle; Lbl5: TText; Box5: TRectangle;
    Track6: TRectangle; Lbl6: TText; Box6: TRectangle;
    Track7: TRectangle; Lbl7: TText; Box7: TRectangle;
    Track8: TRectangle; Lbl8: TText; Box8: TRectangle;
    procedure FormCreate(Sender: TObject);
    procedure BtnStartClick(Sender: TObject);
    procedure BtnResetClick(Sender: TObject);
  end;

var
  FormMain: TFormMain;

implementation

{$R *.fmx}

const
  START_X = 148.0;
  TARGET_X = 754.0;
  DURATION_MS = 1400;

procedure TFormMain.FormCreate(Sender: TObject);
begin
  BtnResetClick(nil);
end;

procedure TFormMain.BtnStartClick(Sender: TObject);
const
  Eases: array[0..7] of TFluentEase = (
    TFluentEase.Linear,
    TFluentEase.InQuad,
    TFluentEase.OutQuad,
    TFluentEase.InOutCubic,
    TFluentEase.OutExpo,
    TFluentEase.OutBack,
    TFluentEase.OutElastic,
    TFluentEase.OutBounce
  );
var
  Boxes: TArray<TRectangle>;
  I: Integer;
begin
  BtnResetClick(nil);
  Boxes := [Box1, Box2, Box3, Box4, Box5, Box6, Box7, Box8];

  for I := 0 to High(Boxes) do
    Boxes[I].Motion
      .MoveTo(TARGET_X, Boxes[I].Position.Y, DURATION_MS)
      .WithEase(Eases[I])
      .Start;
end;

procedure TFormMain.BtnResetClick(Sender: TObject);
var
  Boxes: TArray<TRectangle>;
  I: Integer;
begin
  Boxes := [Box1, Box2, Box3, Box4, Box5, Box6, Box7, Box8];
  for I := 0 to High(Boxes) do
  begin
    Boxes[I].StopMotion;
    Boxes[I].Position.X := START_X;
  end;
end;

end.
