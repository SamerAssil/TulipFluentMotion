unit UnitMain;

interface

uses
  System.SysUtils,
  System.Types,
  System.UITypes,
  System.Classes,
  FMX.Types,
  FMX.Controls,
  FMX.Forms,
  FMX.Objects,
  FMX.Layouts,
  FMX.ListBox,
  FMX.StdCtrls,
  FMX.Controls.Presentation,
  Tulip.FluentMotion;

type
  TFormMain = class(TForm)
    HeaderPanel: TRectangle;
    TitleText: TText;
    SubtitleText: TText;
    Toolbar: TLayout;
    BtnStaggerIn: TButton;
    BtnStaggerOut: TButton;
    BtnPulse: TButton;
    BtnShake: TButton;
    BtnHighlight: TButton;
    ListBox1: TListBox;
    procedure FormCreate(Sender: TObject);
    procedure BtnStaggerInClick(Sender: TObject);
    procedure BtnStaggerOutClick(Sender: TObject);
    procedure BtnPulseClick(Sender: TObject);
    procedure BtnShakeClick(Sender: TObject);
    procedure BtnHighlightClick(Sender: TObject);
  private
    procedure PopulateList;
    function TargetIndex: Integer;
  end;

var
  FormMain: TFormMain;

implementation

{$R *.fmx}

procedure TFormMain.FormCreate(Sender: TObject);
begin
  PopulateList;
  ListBox1.StaggerIn(TTransitionDirection.FromBottom, 50, 320);
end;

procedure TFormMain.PopulateList;
var
  I: Integer;
  LItem: TListBoxItem;
begin
  ListBox1.BeginUpdate;
  try
    ListBox1.Clear;
    for I := 1 to 10 do
    begin
      LItem := TListBoxItem.Create(ListBox1);
      LItem.Height := 48;
      LItem.Text := Format('Item #%d - TulipFluentMotion CE', [I]);
      LItem.StyledSettings := LItem.StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size];
      LItem.TextSettings.FontColor := $FFF8FAFC;
      LItem.TextSettings.Font.Size := 14;
      ListBox1.AddObject(LItem);
    end;
    ListBox1.ItemIndex := 0;
  finally
    ListBox1.EndUpdate;
  end;
end;

function TFormMain.TargetIndex: Integer;
begin
  if ListBox1.ItemIndex >= 0 then
    Result := ListBox1.ItemIndex
  else
    Result := 0;
end;

procedure TFormMain.BtnStaggerInClick(Sender: TObject);
begin
  ListBox1.StaggerIn(TTransitionDirection.FromBottom, 50, 320);
end;

procedure TFormMain.BtnStaggerOutClick(Sender: TObject);
begin
  ListBox1.StaggerOut(TTransitionDirection.FromRight, 35, 250);
end;

procedure TFormMain.BtnPulseClick(Sender: TObject);
begin
  ListBox1.PulseItem(TargetIndex, 1.06, 260);
end;

procedure TFormMain.BtnShakeClick(Sender: TObject);
begin
  ListBox1.ShakeItem(TargetIndex, 10.0, 350);
end;

procedure TFormMain.BtnHighlightClick(Sender: TObject);
begin
  ListBox1.HighlightItem(TargetIndex, $6038BDF8, 450);
end;

end.
