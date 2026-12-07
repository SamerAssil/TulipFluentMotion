program ListBoxMotion;

uses
  System.StartUpCopy,
  FMX.Forms,
  FMX.Skia,
  UnitMain in 'UnitMain.pas' {FormMain};

{$R *.res}

begin
  GlobalUseSkia := True;
  Application.Initialize;
  Application.CreateForm(TFormMain, FormMain);
  Application.Run;
end.
