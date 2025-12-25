program Copyclip;

uses
  Vcl.Forms,
  Unit1 in 'Unit1.pas' {Form1},
  uShopModel in 'uShopModel.pas',
  uShopParser in 'uShopParser.pas',
  uClipboardUtils in 'uClipboardUtils.pas',
  Vcl.Themes,
  Vcl.Styles,
  uValueFormatter in 'uValueFormatter.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  TStyleManager.TrySetStyle('Light');
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
