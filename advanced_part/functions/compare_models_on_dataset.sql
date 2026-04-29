create function ml_lab.compare_models_on_dataset(
    p_first_model_id integer,
    p_second_model_id integer,
    p_dataset_id integer,
    p_metric_name varchar
)
returns table (
    model_id integer,
    model_name varchar,
    model_version varchar,
    dataset_name varchar,
    dataset_version varchar,
    metric_name varchar,
    run_count bigint,
    avg_metric_value numeric,
    best_metric_value numeric,
    worst_metric_value numeric
)
language sql
as $$
    select
        md.model_id,
        md.name model_name,
        md.version model_version,
        d.name dataset_name,
        d.version dataset_version,
        m.name metric_name,
        count(*) run_count,
        avg(rm.value) avg_metric_value,
        max(rm.value) best_metric_value,
        min(rm.value) worst_metric_value
    from ml_lab.run r
    join ml_lab.model md on md.model_id = r.model_id
    join ml_lab.dataset d on d.dataset_id = r.dataset_id
    join ml_lab.run_metric rm on rm.run_id = r.run_id
    join ml_lab.metric m on m.metric_id = rm.metric_id
    where r.status = 'completed'
      and r.dataset_id = p_dataset_id
      and r.model_id in (p_first_model_id, p_second_model_id)
      and m.name = p_metric_name
    group by
        md.model_id,
        md.name,
        md.version,
        d.name,
        d.version,
        m.name
    order by avg(rm.value) desc;
$$;