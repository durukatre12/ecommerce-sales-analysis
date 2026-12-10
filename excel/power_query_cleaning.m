// Primeor E-Commerce Dataset — Power Query cleaning steps 
// Paste into: Power Query > Gelişmiş Düzenleyici (Advanced Editor)
// CHANGE the file path on the "Kaynak" line to where Dataset.csv is on your computer.

let
    // 1) Load CSV as text (no automatic type detection)
    Kaynak = Csv.Document(
        File.Contents("<path to>\Dataset.csv"),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    UstBilgiler = Table.PromoteHeaders(Kaynak),

    // 2) Trim + Clean every text column (leading/trailing spaces, hidden characters)
    Kirpilmis = Table.TransformColumns(
        UstBilgiler,
        List.Transform(Table.ColumnNames(UstBilgiler), each {_, each Text.Clean(Text.Trim(_)), type text})
    ),

    // 3) Empty text ("") -> null, so missing values are real nulls
    BosToNull = Table.ReplaceValue(Kirpilmis, "", null, Replacer.ReplaceValue, Table.ColumnNames(Kirpilmis)),

    // 4) Dates: unify "-" and "/" (both are day/month/year)
    TarihTek = Table.TransformColumns(
        BosToNull,
        {{"order_date", each Text.Replace(_, "-", "/"), type text},
         {"ship_date",  each Text.Replace(_, "-", "/"), type text}}
    ),

    // 5) Sales: remove thousands separator ("1,648" -> "1648")
    SalesVirgul = Table.TransformColumns(TarihTek, {{"sales", each Text.Replace(_, ",", ""), type text}}),

    // 6) Types — dates with en-GB (day first), numbers with en-US (dot = decimal)
    TarihTuru = Table.TransformColumnTypes(SalesVirgul,
        {{"order_date", type date}, {"ship_date", type date}}, "en-GB"),
    SayiTuru = Table.TransformColumnTypes(TarihTuru,
        {{"sales", type number}, {"quantity", Int64.Type}, {"discount", type number},
         {"profit", type number}, {"shipping_cost", type number}, {"year", Int64.Type}}, "en-US"),

    // 7) Remove exact duplicate rows
    Yinelenenler = Table.Distinct(SayiTuru),

    // 8) Shipping duration (validation: should be 0–7)
    ShipDays = Table.AddColumn(Yinelenenler, "ship_days",
        each Duration.Days([ship_date] - [order_date]), Int64.Type),

    // 9) Missing customer_name: recover from other rows of the same order_id, else "Unknown"
    IsimSozlugu = Table.Group(
        Table.SelectRows(ShipDays, each [customer_name] <> null),
        {"order_id"},
        {{"name_fill", each List.Max([customer_name]), type text}}
    ),
    Birlestir = Table.NestedJoin(ShipDays, {"order_id"}, IsimSozlugu, {"order_id"}, "NM", JoinKind.LeftOuter),
    Genislet  = Table.ExpandTableColumn(Birlestir, "NM", {"name_fill"}),
    IsimDolu  = Table.AddColumn(Genislet, "customer_name_clean",
        each if [customer_name] <> null then [customer_name]
             else if [name_fill] <> null then [name_fill]
             else "Unknown", type text),
    EskiSil   = Table.RemoveColumns(IsimDolu, {"customer_name", "name_fill"}),
    YeniAd    = Table.RenameColumns(EskiSil, {{"customer_name_clean", "customer_name"}}),

    // 10) Second duplicate pass: a row whose only difference was the missing name
    //     becomes an exact duplicate after the name is recovered
    Yinelenenler2 = Table.Distinct(YeniAd),

    // 11) Original column order (+ ship_days at the end)
    Sirala = Table.ReorderColumns(Yinelenenler2,
        {"order_id", "order_date", "ship_date", "ship_mode", "customer_name", "segment", "state",
         "country", "market", "region", "product_id", "category", "sub_category", "product_name",
         "sales", "quantity", "discount", "profit", "shipping_cost", "order_priority", "year", "ship_days"})
in
    Sirala

// profit nulls (14 rows) are intentionally KEPT as null.
// sales = 0 (1 row) and shipping_cost = 0 (2 rows) were reviewed and kept as real transactions.
