unit uShopModel;

interface

type
  // Representa uma loja extraída do texto
  TShopItem = record
    ShopName : string;
    Owner    : string;
    Channel  : Integer;
    MapName  : string;
    Price    : Int64;


    ItemName : string;
    Quantity : Integer;
  end;

  // Lista de lojas
  TShopItemArray = TArray<TShopItem>;

implementation

end.

