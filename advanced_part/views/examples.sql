
-- подробная информация о запуске
create view ml_lab.run_details as
select
    r.run_id,
    r.experiment_id,
    e.name experiment_name,
    r.model_id,
    md.name model_name,
    md.version model_version,
    r.dataset_id,
    d.name dataset_name,
    d.version dataset_version,
    r.split,
    r.status run_status,
    r.created_at,
    r.finished_at,
    r.cpu_hours,
    r.gpu_hours,
    r.peak_memory_gb
from ml_lab.run r
join ml_lab.model md on md.model_id = r.model_id
join ml_lab.dataset d on d.dataset_id = r.dataset_id
join ml_lab.experiment e on e.experiment_id = r.experiment_id;

-- завершенные запуски
create view ml_lab.completed_run as
select *
from ml_lab.run_details
where run_status = 'completed';

-- завершенные запуски с метриками
create view ml_lab.completed_run_metrics as
select
    r.run_id,
    r.experiment_name,
    r.model_name,
    r.model_version,
    r.dataset_name,
    r.dataset_version,
    r.split,
    r.created_at,
    r.finished_at,
    m.metric_id,
    m.name metric_name,
    rm.value metric_value,
    r.model_id
from ml_lab.completed_run r
join ml_lab.run_metric rm on rm.run_id = r.run_id
join ml_lab.metric m on m.metric_id = rm.metric_id;

-- запуски с метриками
create view ml_lab.run_metrics_details as
select
    r.run_id,
    r.experiment_name,
    r.model_name,
    r.model_version,
    r.dataset_name,
    r.dataset_version,
    r.run_status,
    m.metric_id,
    m.name metric_name,
    rm.value metric_value
from ml_lab.run_details r
join ml_lab.run_metric rm on rm.run_id = r.run_id
join ml_lab.metric m on m.metric_id = rm.metric_id;

-- запуски с гиперпараметрами
create view ml_lab.run_hyperparameters_details as
select
    r.run_id,
    r.experiment_name,
    r.model_name,
    r.model_version,
    r.dataset_name,
    r.dataset_version,
    r.run_status,
    h.hyperparameter_id,
    h.name hyperparameter_name,
    rh.value hyperparameter_value
from ml_lab.run_details r
join ml_lab.run_hyperparameter rh on rh.run_id = r.run_id
join ml_lab.hyperparameter h on h.hyperparameter_id = rh.hyperparameter_id;

-- агрегированная статистика по моделям
create view ml_lab.model_metric_summary as
select
    model_id,
    model_name,
    model_version,
    metric_name,
    count(*) run_count,
    avg(metric_value) avg_value,
    min(metric_value) min_value,
    max(metric_value) max_value
from ml_lab.completed_run_metrics
group by model_id, model_name, model_version, metric_name;

-- Использование
-- select *
-- from ml_lab.model_metric_summary
-- where metric_name = 'accuracy';

-- агрегированная статистика по датасетам
create view ml_lab.dataset_metric_summary as
select
    dataset_name,
    dataset_version,
    metric_name,
    count(*) run_count,
    avg(metric_value) avg_value,
    min(metric_value) min_value,
    max(metric_value) max_value
from ml_lab.completed_run_metrics
group by dataset_name, dataset_version, metric_name;

-- сводка по экспериментам
create view ml_lab.experiment_summary as
select
    experiment_name,
    count(*) total_runs,
    count(*) filter (where run_status = 'completed') completed_runs,
    count(*) filter (where run_status = 'failed') failed_runs,
    count(distinct model_id) model_count,
    count(distinct dataset_id) dataset_count,
    min(created_at) first_run_started_at,
    max(finished_at) last_run_finished_at
from ml_lab.run_details
group by experiment_name;





