let
    Source = PostgreSQL.Database("localhost:5432", "northbridge"),
    Raw = Source{[Schema="public", Item="product"]}[Data],
    Typed = Table.TransformColumnTypes(Raw, {
        {"sku", type text},
        {"label", type text},
        {"price_p", Int64.Type},
        {"cost_p", Int64.Type}
    }),
    Result = Table.TransformColumns(Typed, {{"sku", each Text.Upper(Text.Trim(_)), type text}})
in
    Result
