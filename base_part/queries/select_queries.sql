-- 1. Найти модели, для которых выполнено не менее трёх запусков,
-- и вывести число запусков и число различных датасетов, на которых они использовались.

select
    m.model_id,
    m.name,
    count(distinct r.run_id) as run_count,
    count(distinct r.dataset_id) as dataset_count
from ml_lab.model m
join ml_lab.run r on m.model_id = r.model_id
group by m.model_id
having count(distinct r.run_id) >= 3
;


-- 2. Вывести завершённые запуски, отсортированные по убыванию значения метрики accuracy,
-- вместе с названием эксперимента, модели и датасета.

select
    r.run_id run,
    rm.value accuracy,
    e.name experiment,
    mod.name model,
    d.name dataset,
    r.status,
    m.name
from ml_lab.run r
left join ml_lab.run_metric rm on rm.run_id = r.run_id
left join ml_lab.metric m on rm.metric_id = m.metric_id
left join ml_lab.dataset d on r.dataset_id = d.dataset_id
left join ml_lab.model mod on r.model_id = mod.model_id
left join ml_lab.experiment e on e.experiment_id = r.experiment_id
where r.status = 'completed'
  and m.name = 'accuracy'
order by accuracy desc
;

-- 3. Найти эксперименты, у которых среднее значение accuracy по завершённым запускам
-- больше среднего значения accuracy по всем завершённым запускам в базе.

select
    e.experiment_id  id,
    e.name  experiment,
    avg(rm.value) avg_acc
from ml_lab.experiment e
left join ml_lab.run r on e.experiment_id = r.experiment_id
left join ml_lab.run_metric rm on rm.run_id = r.run_id
left join ml_lab.metric m on rm.metric_id = m.metric_id
where r.status = 'completed' and m.name = 'accuracy'
group by e.experiment_id
having avg(rm.value) > (
        select
            avg(rm.value)
        from ml_lab.experiment e
        left join ml_lab.run r on e.experiment_id = r.experiment_id
        left join ml_lab.run_metric rm on rm.run_id = r.run_id
        left join ml_lab.metric m on rm.metric_id = m.metric_id
        where r.status = 'completed' and m.name = 'accuracy'
    )
;

-- 4. Для каждой пары «датасет + версия датасета» найти максимальное значение accuracy
-- среди завершённых запусков и вывести те запуски, на которых этот максимум был достигнут.

with best_dataset_accuracy as (
    select
        d.dataset_id,
        max(rm.value) as best_accuracy
    from ml_lab.run r
    join ml_lab.run_metric rm on rm.run_id = r.run_id
    join ml_lab.metric m on rm.metric_id = m.metric_id
    join ml_lab.dataset d on r.dataset_id = d.dataset_id
    where r.status = 'completed'
      and m.name = 'accuracy'
    group by d.dataset_id
)
select
    d.dataset_id  , d.name , d.version, rm.value acc , r.run_id runs_with_max_acc
from best_dataset_accuracy bda
join ml_lab.dataset d on bda.dataset_id = d.dataset_id
join ml_lab.run r on r.dataset_id = d.dataset_id
join ml_lab.run_metric rm on rm.run_id = r.run_id
join ml_lab.metric m on rm.metric_id = m.metric_id
where r.status = 'completed' and m.name = 'accuracy' and rm.value = bda.best_accuracy
;

-- 5. Для каждого запуска вывести его значение f1_score,
-- а также среднее значение f1_score по всем завершённым запускам на том же датасете.

select
    r.run_id,
    rm.value f1,
    avg(rm.value) filter (where r.status = 'completed') over (partition by r.dataset_id ) avg_f1_same_dataset,
    d.name dataset
from ml_lab.run r
join ml_lab.run_metric rm on rm.run_id = r.run_id
join ml_lab.metric m on rm.metric_id = m.metric_id
join ml_lab.dataset d on r.dataset_id = d.dataset_id
where m.name = 'f1_score'
;

-- 6. Для каждого датасета пронумеровать незавершённые запуски по убыванию mse
-- вывести также название модели и эксперимента.

select
    rank() over (partition by d.dataset_id order by rm.value desc) as mse_rank,
    rm.value mse,
    d.name dataset,
    e.name experiment,
    mod.name model
from ml_lab.run r
join ml_lab.run_metric rm on rm.run_id = r.run_id
join ml_lab.metric m on rm.metric_id = m.metric_id
join ml_lab.dataset d on r.dataset_id = d.dataset_id
join ml_lab.model mod on r.model_id = mod.model_id
join ml_lab.experiment e on e.experiment_id = r.experiment_id
where m.name = 'mse' and r.status <> 'completed'
;

-- 7. Для каждого эксперимента вывести завершённые запуски в хронологическом порядке,
-- значение roc_auc предыдущего запуска и разность между текущим и предыдущим значением roc_auc.

select
    e.name as experiment,
    r.run_id run,
    r.created_at created,
    rm.value roc_auc,
    lag(rm.value) over (
        partition by e.experiment_id
        order by r.created_at
    ) as previous_accuracy,
    rm.value - lag(rm.value) over (
        partition by e.experiment_id
        order by r.created_at
    ) as accuracy_diff
from ml_lab.run r
join ml_lab.run_metric rm on rm.run_id = r.run_id
join ml_lab.metric m on rm.metric_id = m.metric_id
join ml_lab.experiment e on e.experiment_id = r.experiment_id
where m.name = 'roc_auc' and r.status = 'completed'
order by created
;

-- 8. Вывести завершённые запуски в порядке времени начала и для каждого запуска
-- посчитать накопительное число завершённых запусков от начала истории до текущей строки.




