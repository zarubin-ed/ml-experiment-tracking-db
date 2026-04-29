create function ml_lab.get_experiment_leaderboard(
    p_experiment_id integer,
    p_metric_name varchar,
    p_limit integer default 10
)
returns table (
    rank_position bigint,
    run_id integer,
    model_name varchar,
    model_version varchar,
    dataset_name varchar,
    dataset_version varchar,
    metric_name varchar,
    metric_value numeric,
    started_at timestamp,
    finished_at timestamp
)
language sql
as $$
    select
        rank() over (order by rm.value desc) rank_position,
        r.run_id,
        md.name model_name,
        md.version model_version,
        d.name dataset_name,
        d.version dataset_version,
        m.name metric_name,
        rm.value metric_value,
        r.created_at,
        r.finished_at
    from ml_lab.run r
    join ml_lab.model md on md.model_id = r.model_id
    join ml_lab.dataset d on d.dataset_id = r.dataset_id
    join ml_lab.run_metric rm on rm.run_id = r.run_id
    join ml_lab.metric m on m.metric_id = rm.metric_id
    where r.experiment_id = p_experiment_id
      and r.status = 'completed'
      and m.name = p_metric_name
    order by rm.value desc
    limit p_limit;
$$;