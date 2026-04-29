-- ускоряет фильтрацию успешно завершенных запусков
create index idx_run_status
on ml_lab.run(status);

-- ускоряет фильтрацию по метрике
create index idx_metric_name
on ml_lab.metric(name);

-- ускоряет агрегацию по значению метрики
create index idx_run_metric_metric_id_value
on ml_lab.run_metric(metric_id, value);