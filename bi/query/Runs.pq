let
    Source = PostgreSQL.Database("localhost:5432", "northbridge"),
    Raw = Source{[Schema="public", Item="runs"]}[Data],
    Typed = Table.TransformColumnTypes(Raw, {
        {"day_id", Int64.Type},
        {"line_id", type text},
        {"channel_id", Int64.Type},
        {"sku", type text},
        {"plan", Int64.Type},
        {"demand", Int64.Type},
        {"downtime", Int64.Type},
        {"gross", Int64.Type},
        {"rejects", Int64.Type},
        {"good", Int64.Type},
        {"sold", Int64.Type},
        {"shortage", Int64.Type},
        {"surplus", Int64.Type},
        {"revenue_p", Int64.Type},
        {"variable_p", Int64.Type},
        {"fixed_p", Int64.Type},
        {"profit_p", Int64.Type},
        {"repair_p", Int64.Type},
        {"quality_p", Int64.Type}
    }),
    Result = Table.TransformColumns(Typed, {{"sku", each Text.Upper(Text.Trim(_)), type text}})
in
    Result
