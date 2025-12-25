unit uValueFormatter;

interface

uses
  System.SysUtils, System.StrUtils;

function FormatValue(const ValueStr: string): string;

implementation

function OnlyDigits(const S: string): string;
var
  C: Char;
begin
  Result := '';
  for C in S do
    if C in ['0'..'9'] then
      Result := Result + C;
end;

function FormatValue(const ValueStr: string): string;
var
  CleanStr : string;
  Value    : Int64;
  T, M, B  : Int64;
begin
  // Remove . , espaços etc
  CleanStr := OnlyDigits(ValueStr);

  // Se não for número, retorna original
  if (CleanStr = '') or (not TryStrToInt64(CleanStr, Value)) then
    Exit(ValueStr);

  // Quebra em T / M / B
  T := Value div 1000000;
  M := (Value mod 1000000) div 1000;
  B := Value mod 1000;

  // Monta string formatada
  if T > 0 then
    Result := Format('%d T %.3d M %.3d B', [T, M, B])
  else if M > 0 then
    Result := Format('%d M %.3d B', [M, B])
  else
    Result := Format('%.3d B', [B]);
end;

end.

