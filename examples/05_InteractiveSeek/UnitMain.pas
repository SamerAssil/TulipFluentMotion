unit UnitMain;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Objects, FMX.StdCtrls,
  FMX.Controls.Presentation,
  Tulip.FluentMotion;

type
  TFormMain = class(TForm)
    HeaderPanel: TRectangle; TitleText: TText; ProgressText: TText;
    HeroBox: TRectangle;
    FooterPanel: TRectangle; TrackBar1: TTrackBar;
    procedure FormCreate(Sender: TObject);
    procedure TrackBar1Change(Sender: TObject);
  private
    FMotion: IMotionBuilder;
  end;

var
  FormMain: TFormMain;

implementation

{$R *.fmx}

procedure TFormMain.FormCreate(Sender: TObject);
begin
  FMotion := HeroBox.Motion
    .Move(400, 0, 1000)
    .Rotate(180, 1000)
    .Scale(1.6, 1000)
    .ColorTo($FFEC4899, 1000);
end;

procedure TFormMain.TrackBar1Change(Sender: TObject);
begin
  FMotion.Seek(TrackBar1.Value);
  ProgressText.Text := Format('Progress: %d%%', [Round(TrackBar1.Value * 100)]);
end;

end.
