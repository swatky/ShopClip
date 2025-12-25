unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls,
  Vcl.StdCtrls, Vcl.Grids,

  uShopModel, uShopParser, uClipboardUtils, uValueFormatter;

type
  TForm1 = class(TForm)
    PanelRoot: TPanel;
    procedure FormCreate(Sender: TObject);
  private
    PanelTop   : TPanel;
    LblChannel : TLabel;
    BtnPrevCH  : TButton;
    BtnNextCH  : TButton;
    CmbChannel : TComboBox;
    BtnPaste1  : TButton;
    BtnPaste2  : TButton;
    BtnPaste3  : TButton;
    BtnClear   : TButton;
    BtnTop     : TButton;
    Grid       : TStringGrid;
    LblPowered : TLabel;

    AllItems   : TShopItemArray;

    procedure BuildUI;
    procedure SetupGrid;
    procedure OnPasteClick(Sender: TObject);
    procedure OnTopClick(Sender: TObject);
    procedure OnChannelChange(Sender: TObject);
    procedure RefreshGrid;
    procedure AddShopItem(const AItem: TShopItem);
    procedure GridMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure CopyRow(ARow: Integer);
    procedure OnClearClick(Sender: TObject);
    procedure OnPrevCHClick(Sender: TObject);
    procedure OnNextCHClick(Sender: TObject);
    function ItemExists(const Item: TShopItem): Boolean;
    procedure SelectChannel(Index: Integer);
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

const
  COL_CH    = 4;
  COL_OWNER = 1;
  COL_SHOP  = 3;
  COL_ITEM  = 0;
  COL_PRICE = 2;
  COL_COPY  = 5;

{ ----------------------------------------------------------------------------- }
procedure TForm1.FormCreate(Sender: TObject);
begin
  Caption := 'ShopClip - Community Tool';
  Width   := 660;
  Height  := 400;

  PanelRoot.Align := alClient;
  PanelRoot.BevelOuter := bvNone;

  BuildUI;
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.BuildUI;
var
  LeftPos: Integer;
begin
  PanelTop := TPanel.Create(Self);
  PanelTop.Parent := PanelRoot;
  PanelTop.Align := alTop;
  PanelTop.Height := 36;
  PanelTop.BevelOuter := bvNone;

  // Label Channel
  LblChannel := TLabel.Create(Self);
  LblChannel.Parent := PanelTop;
  LblChannel.Caption := 'Channel:';
  LblChannel.Top := 8;
  LblChannel.Left := 4;

  // ComboBox canais
  CmbChannel := TComboBox.Create(Self);
  CmbChannel.Parent := PanelTop;
  CmbChannel.Style := csDropDownList;
  CmbChannel.Top := 4;
  CmbChannel.Left := LblChannel.Left + LblChannel.Width + 4;
  CmbChannel.Width := 80;
  CmbChannel.OnChange := OnChannelChange;
  CmbChannel.Items.Add('All');
  CmbChannel.ItemIndex := 0;

  // Botão Previous CH (à direita da ComboBox)
  BtnPrevCH := TButton.Create(Self);
  BtnPrevCH.Parent := PanelTop;
  BtnPrevCH.Caption := '<';
  BtnPrevCH.Top := 4;
  BtnPrevCH.Left := CmbChannel.Left + CmbChannel.Width + 4;
  BtnPrevCH.Width := 28;
  BtnPrevCH.Height := 28;
  BtnPrevCH.OnClick := OnPrevCHClick;

  // Botão Next CH (à direita do Previous)
  BtnNextCH := TButton.Create(Self);
  BtnNextCH.Parent := PanelTop;
  BtnNextCH.Caption := '>';
  BtnNextCH.Top := 4;
  BtnNextCH.Left := BtnPrevCH.Left + BtnPrevCH.Width + 2;
  BtnNextCH.Width := 28;
  BtnNextCH.Height := 28;
  BtnNextCH.OnClick := OnNextCHClick;

  // Botões Paste 1,2,3 (ao lado direito dos CH buttons)
  LeftPos := BtnNextCH.Left + BtnNextCH.Width + 10;

  BtnPaste1 := TButton.Create(Self);
  BtnPaste1.Parent := PanelTop;
  BtnPaste1.Caption := 'Paste 1';
  BtnPaste1.Top := 4;
  BtnPaste1.Left := LeftPos;
  BtnPaste1.Width := 60;
  BtnPaste1.Height := 28;
  BtnPaste1.OnClick := OnPasteClick;

  BtnPaste2 := TButton.Create(Self);
  BtnPaste2.Parent := PanelTop;
  BtnPaste2.Caption := 'Paste 2';
  BtnPaste2.Top := 4;
  BtnPaste2.Left := LeftPos + 65;
  BtnPaste2.Width := 60;
  BtnPaste2.Height := 28;
  BtnPaste2.OnClick := OnPasteClick;

  BtnPaste3 := TButton.Create(Self);
  BtnPaste3.Parent := PanelTop;
  BtnPaste3.Caption := 'Paste 3';
  BtnPaste3.Top := 4;
  BtnPaste3.Left := LeftPos + 130;
  BtnPaste3.Width := 60;
  BtnPaste3.Height := 28;
  BtnPaste3.OnClick := OnPasteClick;

  // Botão Clear (direita)
  BtnClear := TButton.Create(Self);
  BtnClear.Parent := PanelTop;
  BtnClear.Caption := 'Clear';
  BtnClear.Top := 4;
  BtnClear.Width := 60;
  BtnClear.Height := 28;
  BtnClear.Anchors := [akTop, akRight];
  BtnClear.Left := PanelTop.Width - BtnClear.Width*2 - 50;
  BtnClear.OnClick := OnClearClick;

  // Botão Stay On Top (direita)
  BtnTop := TButton.Create(Self);
  BtnTop.Parent := PanelTop;
  BtnTop.Caption := 'Stay On Top';
  BtnTop.Top := 4;
  BtnTop.Width := 100;
  BtnTop.Height := 28;
  BtnTop.Anchors := [akTop, akRight];
  BtnTop.Left := PanelTop.Width - BtnTop.Width - 4;
  BtnTop.OnClick := OnTopClick;

  // Grid
  Grid := TStringGrid.Create(Self);
  Grid.Parent := PanelRoot;
  Grid.Align := alClient;
  Grid.Top := PanelTop.Height;
  Grid.DefaultRowHeight := 34;
  Grid.FixedRows := 1;
  Grid.Options := Grid.Options - [goRowSelect, goRangeSelect, goEditing, goTabs];
  Grid.OnMouseDown := GridMouseDown;

  SetupGrid;

  // Label Powered by
  LblPowered := TLabel.Create(Self);
  LblPowered.Parent := PanelRoot;
  LblPowered.Caption := 'Powered by Bapple 🍎';
  LblPowered.Alignment := taRightJustify;
  LblPowered.Align := alBottom;
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.SetupGrid;
begin
  Grid.ColCount := 6;
  Grid.RowCount := 1;

  Grid.Cells[COL_CH,    0] := 'CH';
  Grid.Cells[COL_OWNER, 0] := 'Owner';
  Grid.Cells[COL_SHOP,  0] := 'Shop';
  Grid.Cells[COL_ITEM,  0] := 'Item';
  Grid.Cells[COL_PRICE, 0] := 'Price';
  Grid.Cells[COL_COPY,  0] := '';

  Grid.ColWidths[COL_CH]    := 30;
  Grid.ColWidths[COL_OWNER] := 100;
  Grid.ColWidths[COL_SHOP]  := 100;
  Grid.ColWidths[COL_ITEM]  := 180;
  Grid.ColWidths[COL_PRICE] := 120;
  Grid.ColWidths[COL_COPY]  := 70;
end;

{ ----------------------------------------------------------------------------- }
function TForm1.ItemExists(const Item: TShopItem): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(AllItems) do
    if (AllItems[I].Owner = Item.Owner) and
       (AllItems[I].ShopName = Item.ShopName) and
       (AllItems[I].ItemName = Item.ItemName) and
       (AllItems[I].Channel = Item.Channel) then
    begin
      Result := True;
      Exit;
    end;
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.OnPasteClick(Sender: TObject);
var
  RawText: string;
  Items: TShopItemArray;
  I: Integer;
  ChannelStr: string;
begin
  RawText := TClipboardUtils.GetText;
  if Trim(RawText) = '' then Exit;

  Items := ParseShopText(RawText);

  for I := 0 to High(Items) do
    if not ItemExists(Items[I]) then
      AllItems := AllItems + [Items[I]];

  // Preencher ComboBox de canais em ordem crescente
  CmbChannel.Items.Clear;
  CmbChannel.Items.Add('All');
  var Channels := TStringList.Create;
  try
    for I := 0 to High(AllItems) do
    begin
      ChannelStr := AllItems[I].Channel.ToString;
      if Channels.IndexOf(ChannelStr) = -1 then
        Channels.Add(ChannelStr);
    end;
    Channels.Sort;
    for I := 0 to Channels.Count - 1 do
      CmbChannel.Items.Add(Channels[I]);
  finally
    Channels.Free;
  end;
  CmbChannel.ItemIndex := 0;

  RefreshGrid;
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.RefreshGrid;
var
  I: Integer;
  SelectedChannel: string;
begin
  Grid.RowCount := 1;
  SelectedChannel := CmbChannel.Text;

  for I := 0 to High(AllItems) do
    if (SelectedChannel = 'All') or (AllItems[I].Channel.ToString = SelectedChannel) then
      AddShopItem(AllItems[I]);
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.AddShopItem(const AItem: TShopItem);
var
  R: Integer;
begin
  R := Grid.RowCount;
  Grid.RowCount := R + 1;

  Grid.Cells[COL_CH,    R] := AItem.Channel.ToString;
  Grid.Cells[COL_OWNER, R] := AItem.Owner;
  Grid.Cells[COL_SHOP,  R] := AItem.ShopName;
  Grid.Cells[COL_ITEM,  R] := Format('%s x%d', [AItem.ItemName, AItem.Quantity]);
  Grid.Cells[COL_PRICE, R] := FormatValue(AItem.Price.ToString);
  Grid.Cells[COL_COPY,  R] := 'COPY';
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.OnTopClick(Sender: TObject);
begin
  if FormStyle = fsStayOnTop then
    FormStyle := fsNormal
  else
    FormStyle := fsStayOnTop;
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.OnChannelChange(Sender: TObject);
begin
  RefreshGrid;
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.SelectChannel(Index: Integer);
begin
  if (Index >= 0) and (Index < CmbChannel.Items.Count) then
  begin
    CmbChannel.ItemIndex := Index;
    RefreshGrid;
  end;
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.OnPrevCHClick(Sender: TObject);
begin
  SelectChannel(CmbChannel.ItemIndex - 1);
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.OnNextCHClick(Sender: TObject);
begin
  SelectChannel(CmbChannel.ItemIndex + 1);
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.GridMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Col, Row: Integer;
begin
  Grid.MouseToCell(X, Y, Col, Row);
  if (Col = COL_COPY) and (Row > 0) then
    CopyRow(Row);
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.CopyRow(ARow: Integer);
var
  Owner: string;
begin
  Owner := Grid.Cells[COL_OWNER, ARow];
  TClipboardUtils.SetText('/shopfinder2 ' + Owner);
  Grid.Cells[COL_COPY, ARow] := 'COPIED ✅';
  Grid.Invalidate;
end;

{ ----------------------------------------------------------------------------- }
procedure TForm1.OnClearClick(Sender: TObject);
begin
  Grid.RowCount := 1;
  SetLength(AllItems, 0);
  CmbChannel.Items.Clear;
  CmbChannel.Items.Add('All');
  CmbChannel.ItemIndex := 0;
end;

end.

