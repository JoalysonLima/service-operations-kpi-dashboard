let
    Source = PostgreSQL.Database("localhost:5432", "northbridge"),
    Raw = Source{[Schema="public", Item="line"]}[Data],
    Typed = Table.TransformColumnTypes(Raw, {
        {"line_id", type text},
        {"speed", Int64.Type}
    }),
    Result = Table.TransformColumns(Typed, {{"line_id", each Text.Upper(Text.Trim(_)), type text}})
in
    Result
