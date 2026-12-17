let
    Source = PostgreSQL.Database("localhost:5432", "northbridge"),
    Raw = Source{[Schema="public", Item="channel"]}[Data],
    Result = Table.TransformColumnTypes(Raw, {
        {"channel_id", Int64.Type}, {"channel_name", type text}, {"discount_p", Int64.Type}
    })
in
    Result