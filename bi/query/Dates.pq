let
    Source = PostgreSQL.Database("localhost:5432", "northbridge"),
    Raw = Source{[Schema="public", Item="calendar"]}[Data],
    Typed = Table.TransformColumnTypes(Raw, {
        {"day_id", Int64.Type},
        {"yr", Int64.Type}, {"mo", Int64.Type}, {"dom", Int64.Type}, {"dow", Int64.Type},
        {"work_date", type date}
    }),
    Result = Table.AddColumn(Typed, "Month", each Date.ToText([work_date], "yyyy-MM"), type text)
in
    Result
