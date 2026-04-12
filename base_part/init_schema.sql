DROP SCHEMA ml_lab CASCADE;
create schema ml_lab;

create table ml_lab.experiment(
    experiment_id   serial
                    primary key,
    name            varchar(200)
                    not null,
    status          varchar(10)
                    not null
                    check(status in ('planned',
                                   'running',
                                   'completed',
                                   'failed',
                                   'cancelled')),
    description     text,
    goal            text,
    created_at      timestamp
                    not null
                    default now()
);

create table ml_lab.dataset(
    dataset_id      serial
                    primary key,
    name            varchar(200)
                    not null,
    version         varchar(10)
                    not null,
    task_type       varchar(20)
                    not null
                    check(task_type in ('classification',
                                      'regression',
                                      'clustering',
                                      'segmentation',
                                      'generation')),
    source          text,
    description     text,
    size            integer,
    feature_count   integer
);

create table ml_lab.model(
    model_id    serial
                primary key,
    name        varchar(200)
                not null,
    version     varchar(10)
                not null,
    task_type   varchar(20)
                not null
                check(task_type in ('classification',
                                      'regression',
                                      'clustering',
                                      'segmentation',
                                      'generation')),
    source      text,
    description text
);

create table ml_lab.run(
    run_id          serial
                    primary key,
    model_id        integer
                    references ml_lab.model(model_id)
                    not null,
    experiment_id   integer
                    references ml_lab.experiment(experiment_id)
                    not null,
    dataset_id      integer
                    references ml_lab.dataset(dataset_id)
                    not null,
    created_at      timestamp
                    not null
                    default now(),
    finished_at     timestamp,
    status          varchar(10)
                    not null
                    check(status in ('planned',
                                   'running',
                                   'completed',
                                   'failed',
                                   'cancelled')),
    split           varchar(10)
                    not null
                    check (split in ('test',
                                   'train',
                                   'validation')),
    cpu_hours       decimal(10,2),
    gpu_hours       decimal(10,2),
    peak_memory_gb  decimal(10,2),
    check (finished_at is null or finished_at >= created_at)
);

create table ml_lab.metric(
    metric_id   serial
                primary key,
    name        varchar(200)
                not null,
    description text
);

create table ml_lab.run_metric(
    run_id      integer
                references ml_lab.run(run_id)
                not null,
    metric_id   integer
                references ml_lab.metric(metric_id)
                not null,
    value       numeric(5, 3),
    primary key (run_id, metric_id)
);

create table ml_lab.hyperparameter(
    hyperparameter_id   serial
                        primary key,
    name                varchar(200)
                        not null,
    description         text
);

create table ml_lab.run_hyperparameter(
    run_id              integer
                        references ml_lab.run(run_id)
                        not null,
    hyperparameter_id   integer
                        references ml_lab.hyperparameter(hyperparameter_id)
                        not null,
    value               varchar(20),
    primary key (run_id, hyperparameter_id)
);

