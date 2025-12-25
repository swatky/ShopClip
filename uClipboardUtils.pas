unit uClipboardUtils;

interface

uses
  System.SysUtils;

type
  TClipboardUtils = class
  public
    // Retorna o texto do clipboard (ou string vazia)
    class function GetText: string;

    // Copia texto para o clipboard
    class procedure SetText(const AText: string);
  end;

implementation

uses
  Vcl.Clipbrd,
  Winapi.Windows;

{ ---------------------------------------------------------------------------- }
{ LÊ TEXTO DO CLIPBOARD }
{ ---------------------------------------------------------------------------- }
class function TClipboardUtils.GetText: string;
begin
  Result := '';

  if Clipboard.HasFormat(CF_TEXT) then
    Result := Clipboard.AsText;
end;

{ ---------------------------------------------------------------------------- }
{ ESCREVE TEXTO NO CLIPBOARD }
{ ---------------------------------------------------------------------------- }
class procedure TClipboardUtils.SetText(const AText: string);
begin
  Clipboard.AsText := AText;
end;

end.

