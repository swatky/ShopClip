unit uShopParser;

interface

uses
  System.SysUtils,
  System.Classes,
  System.StrUtils,
  uShopModel;

function ParseShopText(const AText: string): TShopItemArray;

implementation

function Clean(const S: string): string;
begin
  Result := Trim(StringReplace(S, '|', '', [rfReplaceAll]));
end;

function ParseShopText(const AText: string): TShopItemArray;
var
  Lines : TStringList;
  I     : Integer;
  Cols  : TArray<string>;
  Item  : TShopItem;
  PriceStr, ChStr: string;
begin
  SetLength(Result, 0);

  Lines := TStringList.Create;
  try
    Lines.Text := AText;

    for I := 0 to Lines.Count - 1 do
    begin
      if not StartsText('|', Trim(Lines[I])) then
        Continue;

      // ignora cabeçalho e separador
      if Pos('---', Lines[I]) > 0 then Continue;
      if Pos('Item', Lines[I]) > 0 then Continue;

      Cols := Lines[I].Split(['|']);

      if Length(Cols) < 7 then
        Continue;

      FillChar(Item, SizeOf(Item), 0);

      Item.ItemName := Clean(Cols[1]);

      PriceStr := Clean(Cols[2]);
      PriceStr := StringReplace(PriceStr, ',', '', [rfReplaceAll]);
      Item.Price := StrToInt64Def(PriceStr, 0);

      Item.Quantity := StrToIntDef(Clean(Cols[3]), 0);
      Item.ShopName := Clean(Cols[4]);
      Item.Owner    := Clean(Cols[5]);
      Item.MapName  := Clean(Cols[6]);

      // Extrai CH do mapa: Dats Center (2)
      ChStr := Item.MapName;
      if Pos('(', ChStr) > 0 then
      begin
        ChStr := Copy(ChStr, Pos('(', ChStr) + 1, MaxInt);
        ChStr := StringReplace(ChStr, ')', '', []);
        Item.Channel := StrToIntDef(ChStr, 0);
      end;

      Result := Result + [Item];
    end;

  finally
    Lines.Free;
  end;
end;

end.

